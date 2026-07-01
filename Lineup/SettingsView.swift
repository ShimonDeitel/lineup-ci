import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @AppStorage("lineup.theme") private var themeRaw = AppTheme.system.rawValue

    @State private var showPaywall = false
    @State private var restoreMessage: String?

    private var version: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return "Lineup \(v)"
    }

    var body: some View {
        NavigationStack {
            Form {
                proSection
                schedulingSection
                templatesSection
                appearanceSection
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
            }
            .tint(Color.lineupAccent)
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    @ViewBuilder
    private var proSection: some View {
        Section {
            if store.isPro {
                HStack {
                    Label("Lineup Pro", systemImage: "sparkles")
                    Spacer()
                    Text("Unlocked").foregroundStyle(.secondary)
                }
            } else {
                Button {
                    Haptics.tap(); showPaywall = true
                } label: {
                    HStack {
                        Label("Upgrade to Pro", systemImage: "sparkles")
                        Spacer()
                        Text(store.displayPrice).foregroundStyle(.secondary)
                    }
                }
                Button("Restore Purchase") {
                    Task {
                        await store.restore()
                        restoreMessage = store.isPro ? "Restored." : "No previous purchase found."
                    }
                }
                if let restoreMessage {
                    Text(restoreMessage).font(.footnote).foregroundStyle(.secondary)
                }
            }
        } footer: {
            if !store.isPro {
                Text("Pro unlocks daily templates and drag-to-reprioritize. One-time purchase.")
            }
        }
    }

    private var schedulingSection: some View {
        Section("Scheduling") {
            Stepper("Buffer between tasks: \(appModel.bufferMinutes) min",
                    value: $appModel.bufferMinutes, in: 0...30, step: 5)
                .onChange(of: appModel.bufferMinutes) { _, _ in appModel.persistDayStart() }
        }
    }

    @ViewBuilder
    private var templatesSection: some View {
        if store.isPro {
            Section("Templates") {
                if appModel.templates.isEmpty {
                    Text("No saved templates yet. Build a schedule, then tap the save icon.")
                        .font(.footnote).foregroundStyle(.secondary)
                } else {
                    ForEach(appModel.templates) { template in
                        Button {
                            appModel.applyTemplate(template)
                            dismiss()
                        } label: {
                            HStack {
                                Text(template.name)
                                Spacer()
                                Text("\(template.tasks.count) tasks").foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        for i in indexSet { appModel.deleteTemplate(appModel.templates[i]) }
                    }
                }
            }
        }
    }

    private var appearanceSection: some View {
        Section("Appearance") {
            Picker("Theme", selection: $themeRaw) {
                ForEach(AppTheme.allCases) { Text($0.label).tag($0.rawValue) }
            }
            .pickerStyle(.segmented)
        }
    }

    private var aboutSection: some View {
        Section {
            Link("Privacy Policy", destination: URL(string: "https://shimondeitel.github.io/lineup-site/privacy.html")!)
            Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
        } footer: {
            Text(version).frame(maxWidth: .infinity, alignment: .center).padding(.top, 4)
        }
    }
}
