import SwiftUI

struct ItemListView: View {
    @EnvironmentObject private var store: SpareStore
    @EnvironmentObject private var entitlements: EntitlementsStore
    @State private var showAddItem = false
    @State private var showPaywall = false
    @State private var smartSort = false

    private var displayedRecencies: [ItemRecency] {
        let now = Date()
        if smartSort && entitlements.isPro {
            return RecencyEngine.sortedByStaleness(items: store.data.items, now: now)
        }
        return store.data.items
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
            .map { RecencyEngine.recency(for: $0, now: now) }
    }

    var body: some View {
        ZStack {
            SPColor.linen.ignoresSafeArea()

            if store.data.items.isEmpty {
                emptyState
            } else {
                List {
                    if AdsManager.adsEnabled(isPro: entitlements.isPro) {
                        HouseBannerView()
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(SPColor.linen)
                            .listRowSeparator(.hidden)
                    }

                    if entitlements.isPro {
                        Toggle(isOn: $smartSort) {
                            Label("Recently moved first", systemImage: "arrow.up.arrow.down")
                                .font(SPFont.body(14))
                        }
                        .tint(SPColor.teal)
                        .listRowBackground(SPColor.linen)
                    }

                    ForEach(displayedRecencies) { recency in
                        NavigationLink {
                            ItemDetailView(itemID: recency.item.id)
                        } label: {
                            itemRow(recency)
                        }
                        .listRowBackground(SPColor.linen)
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            store.deleteItem(displayedRecencies[index].item)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                if store.canAddItem {
                    showAddItem = true
                } else {
                    showPaywall = true
                }
            } label: {
                Label("Log an Item", systemImage: "plus.circle.fill")
            }
            .buttonStyle(SPButtonStyle(background: SPColor.clay))
            .padding()
        }
        .sheet(isPresented: $showAddItem) { AddItemSheet() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private func itemRow(_ recency: ItemRecency) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(SPColor.teal, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(recency.item.name)
                    .font(SPFont.heading(18))
                    .foregroundStyle(SPColor.ink)
                Text(recency.item.currentZoneName)
                    .font(SPFont.body(13))
                    .foregroundStyle(SPColor.ink.opacity(0.6))
            }
            Spacer()
            stalenessBadge(recency.staleness)
        }
        .padding(.vertical, 6)
    }

    private func stalenessBadge(_ staleness: StalenessLabel) -> some View {
        let color: Color = {
            switch staleness {
            case .recentlyConfirmed: return SPColor.sage
            case .shouldCheck: return SPColor.sand
            case .longUnconfirmed: return SPColor.clay
            }
        }()
        return Text(staleness.rawValue)
            .font(SPFont.body(11))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15), in: Capsule())
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 64))
                .foregroundStyle(SPColor.teal)
            Text("Nothing logged yet")
                .font(SPFont.title(22))
                .foregroundStyle(SPColor.ink)
            Text("Log where your spare keys, chargers, cables, and remotes actually live, so you always know where to look.")
                .font(SPFont.body(15))
                .foregroundStyle(SPColor.ink.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.bottom, 60)
    }
}
