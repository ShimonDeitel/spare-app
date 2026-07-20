import Foundation
import Combine

/// Local-only persistence for Spare: Codable JSON written to the app's Documents directory via
/// FileManager. No network calls, no CloudKit, no iCloud entitlements — everything lives on this
/// device only.
@MainActor
final class SpareStore: ObservableObject {
    @Published private(set) var data: SpareData

    private let fileURL: URL
    private let entitlements: EntitlementsStore

    init(entitlements: EntitlementsStore, fileURL: URL? = nil) {
        self.entitlements = entitlements
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            self.fileURL = documents.appendingPathComponent("spare_data.json")
        }
        self.data = SpareStore.load(from: self.fileURL) ?? SpareData()
        #if DEBUG
        if ProcessInfo.processInfo.environment["SPARE_SEED_SCREENSHOTS"] == "1", data.items.isEmpty {
            seedScreenshotData()
        }
        #endif
    }

    #if DEBUG
    private func seedScreenshotData() {
        let kitchen = Zone(name: "Kitchen drawer", symbolName: "cabinet.fill")
        let hallway = Zone(name: "Hallway closet", symbolName: "door.left.hand.closed")
        let garage = Zone(name: "Garage shelf", symbolName: "wrench.and.screwdriver.fill")
        data.zones = [kitchen, hallway, garage]
        let now = Date()
        data.items = [
            TrackedItem(name: "Spare House Key", currentZoneID: kitchen.id, currentZoneName: kitchen.name,
                        lastUpdated: now.addingTimeInterval(-2 * 86_400), note: "Under the takeout menus"),
            TrackedItem(name: "USB-C Charger", currentZoneID: hallway.id, currentZoneName: hallway.name,
                        lastUpdated: now.addingTimeInterval(-15 * 86_400)),
            TrackedItem(name: "Bike Lock Key", currentZoneID: garage.id, currentZoneName: garage.name,
                        lastUpdated: now.addingTimeInterval(-40 * 86_400)),
        ]
        persist()
    }
    #endif

    // MARK: Loading / saving

    private static func load(from url: URL) -> SpareData? {
        guard let raw = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(SpareData.self, from: raw)
    }

    private func persist() {
        guard let raw = try? JSONEncoder().encode(data) else { return }
        try? raw.write(to: fileURL, options: .atomic)
    }

    // MARK: Limits

    var canAddItem: Bool {
        entitlements.isPro || data.items.count < FreeTierLimits.maxItems
    }

    // MARK: Zones

    @discardableResult
    func addZone(name: String, symbolName: String) -> Zone {
        let zone = Zone(name: name, symbolName: symbolName)
        data.zones.append(zone)
        persist()
        return zone
    }

    func deleteZone(_ zone: Zone) {
        data.zones.removeAll { $0.id == zone.id }
        persist()
    }

    // MARK: Items

    @discardableResult
    func addItem(name: String, zone: Zone, note: String?) -> Bool {
        guard canAddItem else { return false }
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let item = TrackedItem(
            name: name,
            currentZoneID: zone.id,
            currentZoneName: zone.name,
            lastUpdated: Date(),
            note: (trimmedNote?.isEmpty ?? true) ? nil : trimmedNote,
            history: [ZoneVisit(zoneID: zone.id, zoneName: zone.name, note: trimmedNote)]
        )
        data.items.append(item)
        persist()
        return true
    }

    func deleteItem(_ item: TrackedItem) {
        data.items.removeAll { $0.id == item.id }
        persist()
    }

    /// Logs a new location for an existing item: updates its current zone, timestamp and note,
    /// and appends a `ZoneVisit` to its history. History itself is always recorded — the
    /// Pro/free split is about whether the UI *shows* the full history, not whether it exists.
    func logMove(item: TrackedItem, to zone: Zone, note: String?, date: Date = Date()) {
        guard let index = data.items.firstIndex(where: { $0.id == item.id }) else { return }
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedNote = (trimmedNote?.isEmpty ?? true) ? nil : trimmedNote
        data.items[index].currentZoneID = zone.id
        data.items[index].currentZoneName = zone.name
        data.items[index].lastUpdated = date
        data.items[index].note = resolvedNote
        data.items[index].history.append(ZoneVisit(zoneID: zone.id, zoneName: zone.name, date: date, note: resolvedNote))
        persist()
    }

    /// Re-confirms an item's current zone without moving it — resets `lastUpdated` to now so it
    /// drops out of "should check"/"long unconfirmed" without changing where it lives.
    func confirmStillThere(_ item: TrackedItem, date: Date = Date()) {
        guard let index = data.items.firstIndex(where: { $0.id == item.id }) else { return }
        data.items[index].lastUpdated = date
        data.items[index].history.append(
            ZoneVisit(zoneID: item.currentZoneID, zoneName: item.currentZoneName, date: date, note: nil)
        )
        persist()
    }
}
