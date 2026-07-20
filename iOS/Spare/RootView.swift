import SwiftUI

struct RootView: View {
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ItemListView()
                .navigationTitle("Spare")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(SPColor.teal)
                        }
                        .accessibilityLabel("Settings")
                    }
                }
        }
        .tint(SPColor.teal)
        .sheet(isPresented: $showSettings) { SettingsView() }
    }
}
