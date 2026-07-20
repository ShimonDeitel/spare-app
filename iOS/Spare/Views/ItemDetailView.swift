import SwiftUI

struct ItemDetailView: View {
    let itemID: UUID
    @EnvironmentObject private var store: SpareStore
    @EnvironmentObject private var entitlements: EntitlementsStore
    @State private var showLogMove = false
    @State private var showHistory = false
    @State private var showPaywall = false

    private var item: TrackedItem? {
        store.data.items.first { $0.id == itemID }
    }

    private var recency: ItemRecency? {
        guard let item else { return nil }
        return RecencyEngine.recency(for: item, now: Date())
    }

    var body: some View {
        ZStack {
            SPColor.linen.ignoresSafeArea()

            if let item, let recency {
                ScrollView {
                    VStack(spacing: 20) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(SPColor.teal)
                            .padding(.top, 12)

                        VStack(spacing: 6) {
                            Text(item.name)
                                .font(SPFont.title(24))
                                .foregroundStyle(SPColor.ink)
                            Text("Currently in \(item.currentZoneName)")
                                .font(SPFont.body(15))
                                .foregroundStyle(SPColor.ink.opacity(0.65))
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Last confirmed")
                                Spacer()
                                Text(item.lastUpdated.formatted(date: .abbreviated, time: .shortened))
                                    .foregroundStyle(SPColor.ink.opacity(0.6))
                            }
                            HStack {
                                Text("Status")
                                Spacer()
                                Text(recency.staleness.rawValue)
                                    .foregroundStyle(statusColor(recency.staleness))
                                    .fontWeight(.semibold)
                            }
                            if let note = item.note, !note.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Note")
                                    Text(note)
                                        .foregroundStyle(SPColor.ink.opacity(0.6))
                                }
                            }
                        }
                        .font(SPFont.body(15))
                        .foregroundStyle(SPColor.ink)
                        .padding()
                        .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                        VStack(spacing: 12) {
                            Button {
                                showLogMove = true
                            } label: {
                                Label("Log New Location", systemImage: "arrow.triangle.swap")
                            }
                            .buttonStyle(SPButtonStyle(background: SPColor.clay))

                            Button {
                                store.confirmStillThere(item)
                            } label: {
                                Label("Still There — Confirm", systemImage: "checkmark.circle.fill")
                            }
                            .buttonStyle(SPButtonStyle(background: SPColor.sage))

                            Button {
                                if entitlements.isPro {
                                    showHistory = true
                                } else {
                                    showPaywall = true
                                }
                            } label: {
                                Label("View Full History", systemImage: "clock.arrow.circlepath")
                            }
                            .buttonStyle(SPButtonStyle(background: SPColor.tealDeep))
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(item?.name ?? "Item")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLogMove) { LogMoveSheet(itemID: itemID) }
        .sheet(isPresented: $showHistory) {
            if let item { ItemHistoryView(item: item) }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private func statusColor(_ staleness: StalenessLabel) -> Color {
        switch staleness {
        case .recentlyConfirmed: return SPColor.sage
        case .shouldCheck: return SPColor.sand
        case .longUnconfirmed: return SPColor.clay
        }
    }
}
