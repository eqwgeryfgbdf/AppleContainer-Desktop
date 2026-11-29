import Foundation

@main struct DiscoveryRetentionTests {
    static var checks=0
    static func expect(_ value:Bool,_ message:String)throws {checks+=1;if !value{throw DeskError.message(message)}}
    static func data(_ value:Any)throws->Data{try JSONSerialization.data(withJSONObject:value,options:.sortedKeys)}
    static func image(_ name:String,_ digest:String="sha256:a",variant:String="sha256:v",created:Int=1)->[String:Any] {
        ["configuration":["name":name,"descriptor":["digest":digest],"creationDate":created],"variants":[["digest":variant]]]
    }
    static func container(_ id:String="service",ref:String="app:v1",digest:String="sha256:a",labels:[String:String]=[:],networks:[String]=["default"],state:String="stopped")->[String:Any] {
        ["configuration":["id":id,"image":["reference":ref,"descriptor":["digest":digest]],"labels":labels,"networks":networks.map{["network":$0]}],"status":["state":state]]
    }
    @MainActor static func main()async throws {
        let now=Date(timeIntervalSince1970:1_000_000),day:Double=86400
        let rows=[container("app",labels:["app.containerdesk.project":"uuid","app.containerdesk.project.name":"App"]),container("web",labels:["com.docker.compose.project":"shop"]),container("db",networks:["shop-net"]),container("cache",networks:["shop-net","other-net"]),container("solo")]
        let projects=try RuntimeProject.discover(data(rows))
        try expect(projects.count==5,"discover app, Compose, two networks and standalone")
        try expect(projects.first{$0.id=="network:shop-net"}?.containers.count==2,"network grouping")
        try expect(projects.first{$0.id=="app:uuid"}?.ownerID=="uuid","imported project dedup identity")
        try expect(try RuntimeProject.discover(data([])).isEmpty,"deleted CLI projects disappear")
        let renamed=try RuntimeProject.discover(data([container("web",labels:["com.docker.compose.project":"new"])]))
        try expect(renamed.first?.id=="compose:new","CLI label changes refresh group")
        let images=try data([image("app:v1"),image("alias:v1"),image("other:v1","sha256:b",variant:"sha256:w")])
        let empty=try data([])
        func inventory(_ containers:Data=Data("[]".utf8),pins:Set<String>=[])throws->ImageRetentionInventory{try ImageRetentionInventory(images:images,containers:containers,pins:pins)}
        var state=ImageRetentionState()
        let inv=try inventory()
        try expect(inv.observe(&state,now:now,days:7).isEmpty,"old images receive full initial grace")
        try expect(inv.observe(&state,now:now.addingTimeInterval(7*day-1),days:7).isEmpty,"not before seven days")
        try expect(inv.observe(&state,now:now.addingTimeInterval(7*day),days:7).count==3,"eligible at seven days")
        let used=try inventory(data([container()]))
        try expect(used.protected==Set(["app:v1","alias:v1"]),"stopped container and digest alias protected")
        try expect(used.observe(&state,now:now.addingTimeInterval(8*day),days:7).count==1,"in-use observations removed")
        try expect(inv.observe(&state,now:now.addingTimeInterval(9*day),days:7).count==1,"reuse resets retention")
        let variantUsed=try inventory(data([container(ref:"unknown@sha256:v",digest:"sha256:v")]))
        try expect(variantUsed.protected.contains("alias:v1"),"platform variant alias protected")
        let pinned=try inventory(pins:["docker.io/library/app:v1"])
        try expect(pinned.protected.contains("alias:v1"),"normalized pinned alias protects all tags")
        let recovery=try ImageRetentionInventory(images:data([image("docker.io/container-desk-backup/a:previous"),image("alias:v1")]),containers:empty,pins:[])
        try expect(recovery.protected.count==2,"rollback alias protected")
        let replacement=try ImageRetentionInventory(images:data([image("app:v1","sha256:new",created:2)]),containers:empty,pins:[])
        try expect(replacement.observe(&state,now:now.addingTimeInterval(30*day),days:7).isEmpty,"tag rebound starts grace")
        try expect(inv.observe(&state,now:now.addingTimeInterval(-day),days:7).isEmpty,"clock rollback resets")
        for malformed in [Data("{}".utf8),try data([["configuration":[:]]])] {
            do{_=try ImageRetentionInventory(images:images,containers:malformed,pins:[]);throw DeskError.message("accepted malformed containers")}catch{try expect(error.localizedDescription != "accepted malformed containers","fail closed malformed containers")}
        }
        do{_=try inventory(data([container("buildkit",ref:"builder",state:"running")]));throw DeskError.message("accepted active builder")}catch{try expect(error.localizedDescription=="cleanupBuilderActive","active builder blocks")}
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent("containerdesk-retention-tests-"+UUID().uuidString)
        defer{try? FileManager.default.removeItem(at:dir)}
        let file=dir.appendingPathComponent("state.json")
        var persisted=ImageRetentionState();persisted.pins=["keep:v1"];try persisted.save(file)
        try expect(try ImageRetentionState.read(file).pins==persisted.pins,"retention survives restart")
        try Data("broken".utf8).write(to:file)
        do{_=try ImageRetentionState.read(file);throw DeskError.message("accepted corrupt state")}catch{try expect(error.localizedDescription != "accepted corrupt state","corrupt state blocks")}
        // Simulated command boundaries: fresh container use, tag replacement and disk failure.
        for mode in ["delete","used","replaced","saveFailure","disabled","malformed","pinnedLate"] {
            var state=ImageRetentionState(),imageReads=0,deletions:[[String]]=[],saves=0,protectionReads=0
            let initial=try data([image("old:v1")])
            let initialInventory=try ImageRetentionInventory(images:initial,containers:empty,pins:[])
            _=initialInventory.observe(&state,now:now,days:7)
            let workflow=ImageRetentionWorkflow(command:{args in
                if args.prefix(2)==["image","list"] {imageReads+=1;return mode=="replaced" && imageReads>1 ? try data([image("old:v1","sha256:new",created:2)]):initial}
                if args.first=="list" {if mode=="malformed"{return Data("{}".utf8)};return mode=="used" && imageReads>1 ? try data([container(ref:"old:v1")]):empty}
                deletions.append(args);return Data()
            },protectedReferences:{protectionReads+=1;return mode=="pinnedLate" && protectionReads>1 ? ["old:v1"]:[]},save:{_ in saves+=1;if mode=="saveFailure"{throw DeskError.message("disk full")}})
            do{try await workflow.run(state:&state,now:now.addingTimeInterval(8*day),days:7,enabled:{mode != "disabled"})}catch{try expect(["saveFailure","malformed"].contains(mode),"unexpected workflow error")}
            try expect(deletions.count==(mode=="delete" ? 1:0),"fresh safety gate: "+mode)
            if mode=="delete" {try expect(deletions==[["image","delete","--","old:v1"]],"precise non-force deletion");try expect(state.deleted.count==1 && saves>=3,"deletion journal saved")}
        }
        if CommandLine.arguments.contains("--live-readonly") {
            let cli=FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".local/bin/container").path
            let containers=try await ProcessRunner.checked(cli,["list","--all","--format","json"]).data
            let images=try await ProcessRunner.checked(cli,["image","list","--format","json"]).data
            let discovered=try RuntimeProject.discover(containers)
            let live=try ImageRetentionInventory(images:images,containers:containers,pins:[])
            var fresh=ImageRetentionState()
            try expect(live.observe(&fresh,now:Date(),days:7).isEmpty,"live first scan never deletes")
            print("LIVE READ-ONLY: \(discovered.count) groups, \(live.images.count) images, \(live.protected.count) protected references; no mutations")
        }
        if CommandLine.arguments.contains("--live-owned") {try await liveOwned()}
        print("PASS: \(checks) discovery/retention assertions")
    }
    @MainActor static func liveOwned()async throws {
        let cli=FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".local/bin/container").path
        func run(_ args:[String])async throws->Data{try await ProcessRunner.checked(cli,args,timeout:120).data}
        let originalContainers=try ContainerItem.parse(await run(["list","--all","--format","json"]))
        let originalImages=try ResourceItem.parseImages(await run(["image","list","--format","json"]))
        let name="cd-retention-"+UUID().uuidString.lowercased(),reference="docker.io/library/"+name+":test"
        let dir=FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
        defer{try? FileManager.default.removeItem(at:dir)}
        let archive=dir.appendingPathComponent("image.tar"),journal=dir.appendingPathComponent("state.json")
        func cleanup()async throws {
            let current=try ContainerItem.parse(await run(["list","--all","--format","json"]))
            if let item=current.first(where:{$0.id==name}) {
                guard !item.running else{throw DeskError.message("Test container unexpectedly running; preserving it")}
                _=try await run(["delete","--",name])
            }
            let images=try await run(["image","list","--format","json"])
            if try ResourceItem.parseImages(images).contains(where:{$0.id==reference}) {
                let containers=try await run(["list","--all","--format","json"])
                try ResourceSafety.validateDeletion(kind:.image,id:reference,inventory:images,containers:containers)
                _=try await run(["image","delete","--",reference])
            }
        }
        do {
            let fixture=URL(fileURLWithPath:#filePath).deletingLastPathComponent().appendingPathComponent("Fixtures/retention-oci.py")
            _=try await ProcessRunner.checked("/usr/bin/python3",[fixture.path,archive.path,reference])
            _=try await run(["image","load","--input",archive.path])
            _=try await run(["create","--name",name,"--cpus","1","--memory","256M","--label","com.docker.compose.project="+name,"--",reference,"/bin/true"])
            let rows=try await run(["list","--all","--format","json"])
            let projects=try RuntimeProject.discover(rows)
            try expect(projects.contains{$0.id=="compose:"+name && $0.containers.map(\.id)==[name]},"real CLI project discovery")
            let used=try ImageRetentionInventory(images:await run(["image","list","--format","json"]),containers:rows,pins:[])
            try expect(used.protected.contains(reference),"real stopped container protects fixture")
            _=try await run(["delete","--",name])
            let workflow=ImageRetentionWorkflow(command:{args in
                // This live harness cannot delete anything except its exact random fixture tag.
                guard args==["image","list","--format","json"] || args==["list","--all","--format","json"] || args==["image","delete","--",reference] else{throw DeskError.message("Live mutation outside fixture scope")}
                return try await run(args)
            },protectedReferences:{Set(originalImages.map(\.id))},save:{try $0.save(journal)})
            var state=ImageRetentionState();let now=Date()
            try await workflow.run(state:&state,now:now,days:7,enabled:{true})
            try expect(state.deleted.isEmpty,"real first pass retains image")
            try await workflow.run(state:&state,now:now.addingTimeInterval(7*86400),days:7,enabled:{true})
            try expect(state.deleted.map(\.reference)==[reference],"real seven-day cleanup deletes only fixture")
            try await cleanup()
            let after=try ContainerItem.parse(await run(["list","--all","--format","json"]))
            let afterImages=try ResourceItem.parseImages(await run(["image","list","--format","json"]))
            try expect(after==originalContainers,"original containers and configuration preserved")
            try expect(Set(afterImages.map(\.id))==Set(originalImages.map(\.id)),"original image references preserved")
            print("LIVE OWNED: CLI-created project detected; stopped reference protected; isolated clock advanced 7 days; fixture deleted; original containers/images unchanged")
        }catch{try await cleanup();throw error}
    }

}
