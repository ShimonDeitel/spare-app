import SwiftUI

/// A simple abstract "which room + which spot" picker: a grid of user-named zone tiles (e.g.
/// "Kitchen drawer", "Hallway closet", "Garage shelf"). This is intentionally not a map or
/// floor-plan — just a flat grid of labeled buttons the user names themselves.
struct ZonePickerGrid: View {
    let zones: [Zone]
    @Binding var selectedZoneID: UUID?
    var onAddZone: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Array(zones.enumerated()), id: \.element.id) { index, zone in
                zoneTile(zone, colorIndex: index)
            }

            Button(action: onAddZone) {
                VStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(SPColor.teal)
                    Text("New Zone")
                        .font(SPFont.body(13))
                        .foregroundStyle(SPColor.ink)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 88)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(SPColor.teal.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                )
            }
        }
    }

    private func zoneTile(_ zone: Zone, colorIndex: Int) -> some View {
        let color = SPColor.zonePalette[colorIndex % SPColor.zonePalette.count]
        let isSelected = selectedZoneID == zone.id
        return Button {
            selectedZoneID = zone.id
        } label: {
            VStack(spacing: 8) {
                Image(systemName: zone.symbolName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(isSelected ? .white : color)
                Text(zone.name)
                    .font(SPFont.body(13))
                    .foregroundStyle(isSelected ? .white : SPColor.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, minHeight: 88)
            .padding(8)
            .background(isSelected ? color : color.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}
