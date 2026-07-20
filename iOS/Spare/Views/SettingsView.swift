import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var entitlements: EntitlementsStore
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                List {
                    Section {
                        HStack {
                            Text("Plan")
                            Spacer()
                            Text(entitlements.isPro ? "Pro" : "Free")
                                .foregroundStyle(entitlements.isPro ? SPColor.sage : SPColor.ink.opacity(0.6))
                        }
                        if !entitlements.isPro {
                            Button("Upgrade to Pro") { showPaywall = true }
                                .foregroundStyle(SPColor.clay)
                        } else {
                            Button("Restore Purchases") {
                                Task { await entitlements.restore() }
                            }
                        }
                    }

                    Section("About") {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0")
                                .foregroundStyle(SPColor.ink.opacity(0.6))
                        }
                        Text("Spare keeps all zones, items, and location history stored only on this device using local SwiftData-style JSON storage. There is no CloudKit sync, no account, and nothing is uploaded anywhere.")
                            .font(SPFont.body(13))
                            .foregroundStyle(SPColor.ink.opacity(0.6))
                    }

                    Section {
                        Link("Privacy Policy", destination: URL(string: "https://shimondeitel.github.io/spare-app/privacy.html")!)
                        Link("Terms of Use", destination: URL(string: "https://shimondeitel.github.io/spare-app/terms.html")!)
                    }

                    Section("More Apps") {
                        ForEach(MoreApps.others(than: "Spare - Item Locator")) { app in
                            Link(app.name, destination: app.url)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }
}
