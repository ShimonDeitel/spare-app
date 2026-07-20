import SwiftUI

/// Pro-only full location-history for a single item.
struct ItemHistoryView: View {
    let item: TrackedItem
    @Environment(\.dismiss) private var dismiss

    private var sortedHistory: [ZoneVisit] {
        item.history.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                List {
                    Section("Location history") {
                        if sortedHistory.isEmpty {
                            Text("No history yet.")
                                .foregroundStyle(SPColor.ink.opacity(0.6))
                        } else {
                            ForEach(sortedHistory) { visit in
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(visit.zoneName)
                                            .foregroundStyle(SPColor.ink)
                                            .fontWeight(.semibold)
                                        Spacer()
                                        Text(visit.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(SPFont.body(12))
                                            .foregroundStyle(SPColor.ink.opacity(0.55))
                                    }
                                    if let note = visit.note, !note.isEmpty {
                                        Text(note)
                                            .font(SPFont.body(13))
                                            .foregroundStyle(SPColor.ink.opacity(0.6))
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("\(item.name) History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
