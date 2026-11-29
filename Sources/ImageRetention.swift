import Foundation

struct RetainedImage:Equatable {
    let reference:String
    let identity:String
    let digests:Set<String>
}
struct ImageRetentionState:Codable {
    struct Observation:Codable {let identity:String;let digests:Set<String>;var unusedSince:Date}
    struct Deletion:Codable,Identifiable {var id:String{reference+date.description};let reference:String;let date:Date}
    var version=1
    var observations:[String:Observation]=[:]
    var pins:Set<String>=[]
    var deleted:[Deletion]=[]
    var lastScan:Date?
    static var file:URL {FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/ContainerDesk/image-retention.json")}
    static func read(_ file:URL=Self.file)throws->Self {
        guard FileManager.default.fileExists(atPath:file.path) else{return Self()}
        guard (try file.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? Int.max)<8_388_608 else{throw DeskError.message("cleanupPaused")}
        let state=try JSONDecoder().decode(Self.self,from:Data(contentsOf:file))
        guard state.version==1 else{throw DeskError.message("cleanupPaused")}
        return state
    }
    func save(_ file:URL=Self.file)throws {
        try FileManager.default.createDirectory(at:file.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        try JSONEncoder().encode(self).write(to:file,options:.atomic)
        try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:file.path)
    }
}
struct ImageRetentionInventory {
    let images:[RetainedImage]
    let protected:Set<String>
    static func normalized(_ reference:String)->String {
        var r=reference
        let first=r.split(separator:"/").first.map(String.init) ?? ""
        if !r.contains("/") {r="docker.io/library/"+r}
        else if !first.contains("."),!first.contains(":"),first != "localhost"{r="docker.io/"+r}
        else if r.hasPrefix("index.docker.io/"){r="docker.io/"+r.dropFirst("index.docker.io/".count)}
        if r.hasPrefix("docker.io/"),r.split(separator:"/").count==2 {r="docker.io/library/"+r.dropFirst("docker.io/".count)}
        if !r.contains("@"),!(r.split(separator:"/").last?.contains(":") ?? false){r+=":latest"}
        return r
    }
    init(images data:Data,containers:Data,pins:Set<String>)throws {
        var parsed:[RetainedImage]=[]
        for row in try ResourceSafety.rows(data) {
            guard let c=row["configuration"] as? [String:Any],let name=c["name"] as? String,ResourceRequest.validImage(name),
                  let descriptor=c["descriptor"] as? [String:Any],let digest=descriptor["digest"] as? String,!digest.isEmpty,
                  let variants=row["variants"] as? [[String:Any]] else{throw DeskError.message("cleanupPaused")}
            var digests:Set<String>=[digest]
            for variant in variants {
                guard let value=variant["digest"] as? String,!value.isEmpty else{throw DeskError.message("cleanupPaused")}
                digests.insert(value)
            }
            parsed.append(RetainedImage(reference:name,identity:digests.sorted().joined(separator:",")+"|"+String(describing:c["creationDate"] ?? ""),digests:digests))
        }
        guard Set(parsed.map(\.reference)).count==parsed.count else{throw DeskError.message("cleanupPaused")}
        var refs=Set(pins.map(Self.normalized)),usedDigests=Set<String>()
        for row in try ResourceSafety.rows(containers) {
            guard let c=row["configuration"] as? [String:Any],let image=c["image"] as? [String:Any],
                  let ref=image["reference"] as? String,!ref.isEmpty,
                  let descriptor=image["descriptor"] as? [String:Any],let digest=descriptor["digest"] as? String,!digest.isEmpty,
                  let status=row["status"] as? [String:Any],let state=status["state"] as? String else{throw DeskError.message("cleanupPaused")}
            // Active builders may reference images not represented by container configuration.
            if state != "stopped",(c["id"] as? String == "buildkit" || ref.lowercased().contains("buildkit")){throw DeskError.message("cleanupBuilderActive")}
            refs.insert(Self.normalized(ref));usedDigests.insert(digest)
        }
        // Recovery tags and all aliases/variants of a protected image are retained.
        var protected=Set(parsed.filter{refs.contains(Self.normalized($0.reference)) || $0.reference.contains("/container-desk-backup/")}.map(\.reference))
        var changed=true
        while changed {
            let before=protected
            for image in parsed where protected.contains(image.reference){usedDigests.formUnion(image.digests)}
            for image in parsed where !image.digests.isDisjoint(with:usedDigests){protected.insert(image.reference)}
            changed=before != protected
        }
        self.images=parsed;self.protected=protected
    }
    func observe(_ state:inout ImageRetentionState,now:Date,days:Int)->[RetainedImage] {
        let refs=Set(images.map(\.reference))
        state.observations=state.observations.filter{refs.contains($0.key)}
        // A backward clock change must not turn observations into immediately eligible items.
        if let last=state.lastScan,now<last{state.observations=[:]}
        var candidates:[RetainedImage]=[]
        for image in images {
            if protected.contains(image.reference){state.observations[image.reference]=nil;continue}
            if state.observations[image.reference]?.identity != image.identity {
                state.observations[image.reference] = .init(identity:image.identity,digests:image.digests,unusedSince:now)
            }
            if let observation=state.observations[image.reference],now.timeIntervalSince(observation.unusedSince)>=Double(max(1,days))*86400{candidates.append(image)}
        }
        state.lastScan=now
        return candidates.sorted{$0.reference<$1.reference}
    }
}

/// Fresh inventory + non-force deletion. Errors abort the pass; partial successes remain in the journal.
@MainActor struct ImageRetentionWorkflow {
    let command:([String])async throws->Data
    let protectedReferences:()throws->Set<String>
    let save:(ImageRetentionState)throws->Void
    func inventory(_ state:ImageRetentionState)async throws->ImageRetentionInventory {
        let images=try await command(["image","list","--format","json"])
        let containers=try await command(["list","--all","--format","json"])
        return try ImageRetentionInventory(images:images,containers:containers,pins:state.pins.union(try protectedReferences()))
    }
    func run(state:inout ImageRetentionState,now:Date,days:Int,enabled:()->Bool)async throws {
        let snapshot=try await inventory(state)
        let candidates=snapshot.observe(&state,now:now,days:days)
        try save(state) // No deletion if persistence fails.
        for candidate in candidates {
            try Task.checkCancellation()
            guard enabled() else{return}
            let fresh=try await inventory(state)
            let eligible=fresh.observe(&state,now:now,days:days)
            try save(state)
            guard eligible.contains(candidate),enabled() else{continue}
            _=try await command(["image","delete","--",candidate.reference])
            state.observations[candidate.reference]=nil
            state.deleted.append(.init(reference:candidate.reference,date:now))
            state.deleted=Array(state.deleted.suffix(50))
            try save(state)
        }
    }
}
