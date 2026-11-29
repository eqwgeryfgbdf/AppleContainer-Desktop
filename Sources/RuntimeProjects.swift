import Foundation

/// Engine inventory is the source of truth. Discovery never adopts ownership or executes a source file.
struct RuntimeProject: Identifiable, Equatable {
    let id:String
    let name:String
    let source:String
    let ownerID:String?
    var containers:[ContainerItem]
    static func discover(_ data:Data)throws->[RuntimeProject] {
        let rows=try ResourceSafety.rows(data)
        let items=try ContainerItem.parse(data)
        var groups:[String:RuntimeProject]=[:]
        for row in rows {
            guard let c=row["configuration"] as? [String:Any],
                  let id=row["id"] as? String ?? c["id"] as? String,
                  let item=items.first(where:{$0.id==id}) else{throw DeskError.message("resourcesUnavailable")}
            let labels=c["labels"] as? [String:String] ?? [:]
            var keys:[(String,String,String,String?)]=[]
            if let owner=labels["app.containerdesk.project"],!owner.isEmpty {
                keys=[("app:"+owner,labels["app.containerdesk.project.name"] ?? owner,"projectLabelSource",owner)]
            } else if let name=labels["com.docker.compose.project"],!name.isEmpty {
                keys=[("compose:"+name,name,"projectLabelSource",nil)]
            } else {
                let networks=Set(item.networks).subtracting(["default","none","host"]).sorted()
                keys=networks.map{("network:"+$0,$0,"projectNetworkSource",nil)}
                if keys.isEmpty{keys=[("standalone","standaloneContainers","projectStandaloneSource",nil)]}
            }
            for (key,name,source,owner) in keys {
                if groups[key]==nil{groups[key]=RuntimeProject(id:key,name:name,source:source,ownerID:owner,containers:[])}
                groups[key]?.containers.append(item)
            }
        }
        return groups.values.sorted{$0.id<$1.id}
    }
}
