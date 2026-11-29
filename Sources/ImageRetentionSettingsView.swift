import SwiftUI

struct ImageRetentionSettingsView:View {
    @EnvironmentObject var s:Store
    var body:some View {
        Section(s.t("imageCleanup")) {
            Toggle(s.t("cleanupEnabled"),isOn:$s.cleanupEnabled)
            Stepper(value:$s.cleanupDays,in:1...365) {LabeledContent(s.t("cleanupDays"),value:String(s.cleanupDays))}
                .disabled(!s.cleanupEnabled || s.busy)
            Text(s.t("cleanupExplanation")).font(.caption).foregroundStyle(.secondary)
            Text(s.t(s.cleanupStatus)).font(.caption).foregroundStyle(s.cleanupStatus == "cleanupReady" ? Color.secondary:Color.orange)
            if let date=s.retentionState.lastScan {LabeledContent(s.t("cleanupLastScan")){Text(date,style:.relative)}}
            Button(s.t("cleanupCheckNow")){Task{await s.periodicImageCleanup(force:true)}}.disabled(!s.cleanupEnabled || !s.canMutate)
            if !s.retentionState.pins.isEmpty {
                DisclosureGroup(s.t("cleanupPinned")) {
                    ForEach(s.retentionState.pins.sorted(),id:\.self){ref in
                        HStack{Text(ref).textSelection(.enabled);Spacer();Button(s.t("cleanupUnpin")){s.toggleImagePin(ref)}.disabled(!s.canMutate)}
                    }
                }
            }
            if !s.retentionState.deleted.isEmpty {
                DisclosureGroup(s.t("cleanupHistory")) {
                    ForEach(s.retentionState.deleted.reversed()){entry in
                        HStack{Text(entry.reference).textSelection(.enabled);Spacer();Text(entry.date,style:.date).foregroundStyle(.secondary)}
                    }
                }
            }
        }
    }
}
