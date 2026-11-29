import Foundation

extension Store {
    /// Re-read registered projects and recovery receipts before every deletion. An unreadable
    /// project blocks cleanup: absence of usable configuration is not proof of non-use.
    static func cleanupProtectedReferences()throws->Set<String> {
        let library=ComposeProjectLibrary()
        guard library.error==nil else{throw DeskError.message("cleanupPaused")}
        var refs=Set(try ContainerUpdateHistory.read().map(\.imagePin))
        for record in library.projects {
            let plan=try ComposePlanner(file:URL(fileURLWithPath:record.path),projectID:record.id,volumeGiB:record.volumeGiB).plan()
            refs.formUnion(plan.services.map(\.image))
        }
        return refs
    }
    func toggleImagePin(_ reference:String) {
        guard !busy,!operationRunning else{return}
        do {
            var state=try ImageRetentionState.read()
            if state.pins.contains(reference){state.pins.remove(reference)}else{state.pins.insert(reference)}
            // Reset aliases too, including a quick pin/unpin before the next hourly scan.
            let digests=state.observations[reference]?.digests ?? []
            state.observations=state.observations.filter {ref,observation in
                ref != reference && observation.digests.isDisjoint(with:digests)
            }
            try state.save();retentionState=state;cleanupStatus="cleanupReady"
        }catch{cleanupStatus="cleanupPaused"}
    }
    func periodicImageCleanup(force:Bool=false)async {
        guard cleanupEnabled,canMutate,!refreshing,!imagesLoading,let cli else{return}
        let now=Date()
        guard force || now.timeIntervalSince(cleanupAttempt ?? .distantPast)>=3600 else{return}
        cleanupAttempt=now;busy=true
        defer{busy=false}
        do {
            var state=try ImageRetentionState.read()
            // Incorporate references observed during ordinary five-second refreshes.
            state.observations=state.observations.filter{ref,observation in
                !cleanupObservedReferences.contains(ImageRetentionInventory.normalized(ref)) && observation.digests.isDisjoint(with:cleanupObservedDigests)
            }
            let workflow=ImageRetentionWorkflow(command:{args in
                try await ProcessRunner.checked(cli,args,timeout:120).data
            },protectedReferences:Self.cleanupProtectedReferences,save:{try $0.save()})
            try await workflow.run(state:&state,now:now,days:cleanupDays,enabled:{self.cleanupEnabled})
            cleanupObservedReferences=[];cleanupObservedDigests=[]
            retentionState=state;cleanupStatus="cleanupReady"
            await refreshImages()
        }catch {
            retentionState=(try? ImageRetentionState.read()) ?? retentionState
            cleanupStatus=error.localizedDescription == "cleanupBuilderActive" ? "cleanupBuilderActive":"cleanupPaused"
        }
    }
}
