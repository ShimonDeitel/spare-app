import SwiftUI

struct AddItemSheet: View {
    @EnvironmentObject private var store: SpareStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var note = ""
    @State private var selectedZoneID: UUID?
    @State private var showAddZone = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, note
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedZoneID != nil
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        TextField("Item name, e.g. Spare House Key", text: $name)
                            .focused($focusedField, equals: .name)
                            .font(SPFont.body(17))
                            .padding()
                            .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .submitLabel(.next)
                            .onSubmit { focusedField = .note }

                        Text("Where does it live?")
                            .font(SPFont.heading(16))
                            .foregroundStyle(SPColor.ink)

                        ZonePickerGrid(zones: store.data.zones, selectedZoneID: $selectedZoneID) {
                            showAddZone = true
                        }

                        TextField("Optional note, e.g. behind the takeout menus", text: $note, axis: .vertical)
                            .focused($focusedField, equals: .note)
                            .font(SPFont.body(15))
                            .padding()
                            .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .lineLimit(2...4)

                        Button("Log Item") {
                            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty, let zoneID = selectedZoneID,
                                  let zone = store.data.zones.first(where: { $0.id == zoneID }) else { return }
                            store.addItem(name: trimmed, zone: zone, note: note)
                            dismiss()
                        }
                        .buttonStyle(SPButtonStyle(background: SPColor.clay))
                        .disabled(!canSave)
                    }
                    .padding()
                }
            }
            .dismissesKeyboardOnTap()
            .navigationTitle("Log an Item")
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
        }
    }
}
