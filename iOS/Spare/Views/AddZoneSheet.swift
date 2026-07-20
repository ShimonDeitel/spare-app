import SwiftUI

struct AddZoneSheet: View {
    @EnvironmentObject private var store: SpareStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var symbolName = ZoneSymbolSuggestions.all[0]
    @FocusState private var nameFieldFocused: Bool

    /// Called with the newly created zone so the caller (e.g. an item form) can select it.
    var onCreate: (Zone) -> Void

    private let columns = [GridItem(.adaptive(minimum: 52), spacing: 10)]

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                VStack(spacing: 20) {
                    TextField("Zone name, e.g. Kitchen drawer", text: $name)
                        .focused($nameFieldFocused)
                        .font(SPFont.body(17))
                        .padding()
                        .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .submitLabel(.done)
                        .onSubmit { nameFieldFocused = false }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Icon")
                            .font(SPFont.heading(15))
                            .foregroundStyle(SPColor.ink)
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(ZoneSymbolSuggestions.all, id: \.self) { symbol in
                                Button {
                                    symbolName = symbol
                                } label: {
                                    Image(systemName: symbol)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(symbolName == symbol ? .white : SPColor.teal)
                                        .frame(width: 52, height: 52)
                                        .background(
                                            symbolName == symbol ? SPColor.teal : SPColor.teal.opacity(0.12),
                                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        )
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Button("Create Zone") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        let zone = store.addZone(name: trimmed, symbolName: symbolName)
                        onCreate(zone)
                        dismiss()
                    }
                    .buttonStyle(SPButtonStyle(background: SPColor.teal))
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    Spacer()
                }
                .padding()
            }
            .dismissesKeyboardOnTap()
            .navigationTitle("New Zone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
