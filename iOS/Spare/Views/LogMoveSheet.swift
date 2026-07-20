import SwiftUI

/// Lets the user log a new location for an existing item — the core "I moved it, here's where"
/// action of the app.
struct LogMoveSheet: View {
    let itemID: UUID
    @EnvironmentObject private var store: SpareStore
    @Environment(\.dismiss) private var dismiss
    @State private var note = ""
    @State private var selectedZoneID: UUID?
    @State private var showAddZone = false
    @FocusState private var noteFieldFocused: Bool

    private var item: TrackedItem? {
        store.data.items.first { $0.id == itemID }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Where is it now?")
                            .font(SPFont.heading(16))
                            .foregroundStyle(SPColor.ink)

                        ZonePickerGrid(zones: store.data.zones, selectedZoneID: $selectedZoneID) {
                            showAddZone = true
                        }

                        TextField("Optional note", text: $note, axis: .vertical)
                            .focused($noteFieldFocused)
                            .font(SPFont.body(15))
                            .padding()
                            .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .lineLimit(2...4)

                        Button("Update Location") {
                            guard let item, let zoneID = selectedZoneID,
                                  let zone = store.data.zones.first(where: { $0.id == zoneID }) else { return }
                            store.logMove(item: item, to: zone, note: note)
                            dismiss()
                        }
                        .buttonStyle(SPButtonStyle(background: SPColor.teal))
                        .disabled(selectedZoneID == nil)
                    }
                    .padding()
                }
            }
            .dismissesKeyboardOnTap()
            .navigationTitle("Log New Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddZone) {
                AddZoneSheet { newZone in
                    selectedZoneID = newZone.id
                }
            }
            .onAppear {
                selectedZoneID = item?.currentZoneID
            }
        }
    }
}
