import SwiftUI

@main
struct SpareApp: App {
    @StateObject private var entitlements: EntitlementsStore
    @StateObject private var store: SpareStore

    init() {
        let entitlementsStore = EntitlementsStore()
        _entitlements = StateObject(wrappedValue: entitlementsStore)
        _store = StateObject(wrappedValue: SpareStore(entitlements: entitlementsStore))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(entitlements)
                .preferredColorScheme(.light)
        }
    }
}
