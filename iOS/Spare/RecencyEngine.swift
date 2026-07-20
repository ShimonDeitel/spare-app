import Foundation

/// A single past location for a tracked item, kept for Pro full-history. Pure data — no UI, no
/// persistence framework beyond Codable — so this type (and the engine below) can be unit tested
/// with plain Swift values.
public struct ZoneVisit: Identifiable, Codable, Equatable {
    public let id: UUID
    public let zoneID: UUID?
    public let zoneName: String
    public let date: Date
    public var note: String?

    public init(id: UUID = UUID(), zoneID: UUID?, zoneName: String, date: Date = Date(), note: String? = nil) {
        self.id = id
        self.zoneID = zoneID
        self.zoneName = zoneName
        self.date = date
        self.note = note
    }
}

/// A single tracked item and where it currently lives.
public struct TrackedItem: Identifiable, Codable, Equatable {
    public let id: UUID
    public var name: String
    public var currentZoneID: UUID?
    public var currentZoneName: String
    public var lastUpdated: Date
    public var note: String?
    public var history: [ZoneVisit]

    public init(
        id: UUID = UUID(),
        name: String,
        currentZoneID: UUID? = nil,
        currentZoneName: String,
        lastUpdated: Date = Date(),
        note: String? = nil,
        history: [ZoneVisit] = []
    ) {
        self.id = id
        self.name = name
        self.currentZoneID = currentZoneID
        self.currentZoneName = currentZoneName
        self.lastUpdated = lastUpdated
        self.note = note
        self.history = history
    }
}

/// How stale an item's last-confirmed location is.
public enum StalenessLabel: String, Codable, Equatable {
    case recentlyConfirmed = "Recently confirmed"
    case shouldCheck = "Should check"
    case longUnconfirmed = "Long unconfirmed"
}

/// One item's computed recency, ready for display or sorting.
public struct ItemRecency: Identifiable, Equatable {
    public var id: UUID { item.id }
    public let item: TrackedItem
    public let daysSinceUpdate: Int
    public let staleness: StalenessLabel
}

/// Standalone, UI-independent recency/staleness logic for Spare's item tracker.
///
/// Rules implemented:
/// 1. `daysSinceUpdate` is the whole number of 24-hour periods elapsed between an item's
///    `lastUpdated` timestamp and `now`, floored (never negative — a future `lastUpdated` clamps
///    to 0 days).
/// 2. Staleness bands, matching the product's plain-English labels:
///    - `< 7` days  -> "Recently confirmed"
///    - `7...30` days -> "Should check"
///    - `> 30` days -> "Long unconfirmed"
/// 3. `sortedByStaleness` orders stalest-first (most days since update first), so the items most
///    likely to have wandered rise to the top. Ties (equal `daysSinceUpdate`) are broken by item
///    name, ascending, for a fully deterministic order.
public enum RecencyEngine {

    /// Whole days elapsed from `date` to `now`. Clamped to a minimum of 0 so a `date` in the
    /// future (clock skew, test fixtures) never produces a negative day count.
    public static func daysSince(_ date: Date, now: Date) -> Int {
        let interval = now.timeIntervalSince(date)
        guard interval > 0 else { return 0 }
        return Int(interval / 86_400)
    }

    public static func staleness(forDays days: Int) -> StalenessLabel {
        switch days {
        case ..<7:
            return .recentlyConfirmed
        case 7...30:
            return .shouldCheck
        default:
            return .longUnconfirmed
        }
    }

    /// Computes recency for a single item against `now`.
    public static func recency(for item: TrackedItem, now: Date) -> ItemRecency {
        let days = daysSince(item.lastUpdated, now: now)
        return ItemRecency(item: item, daysSinceUpdate: days, staleness: staleness(forDays: days))
    }

    /// Computes recency for every item and sorts stalest-first (most days since update first),
    /// breaking ties by item name ascending for deterministic output. Returns an empty array for
    /// an empty input.
    public static func sortedByStaleness(items: [TrackedItem], now: Date) -> [ItemRecency] {
        items
            .map { recency(for: $0, now: now) }
            .sorted { lhs, rhs in
                if lhs.daysSinceUpdate != rhs.daysSinceUpdate {
                    return lhs.daysSinceUpdate > rhs.daysSinceUpdate
                }
                return lhs.item.name.localizedCompare(rhs.item.name) == .orderedAscending
            }
    }
}
