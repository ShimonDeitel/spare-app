import Foundation

/// A user-named location, e.g. "Kitchen drawer", "Hallway closet", "Garage shelf". Zones are a
/// simple abstract room+spot picker — not real mapping or GPS.
public struct Zone: Identifiable, Codable, Equatable {
    public let id: UUID
    public var name: String
    public var symbolName: String
    public let createdDate: Date

    public init(
        id: UUID = UUID(),
        name: String,
        symbolName: String = "square.grid.2x2.fill",
        createdDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.symbolName = symbolName
        self.createdDate = createdDate
    }
}

/// Top-level persisted document.
public struct SpareData: Codable, Equatable {
    public var zones: [Zone]
    public var items: [TrackedItem]

    public init(zones: [Zone] = [], items: [TrackedItem] = []) {
        self.zones = zones
        self.items = items
    }
}

public enum FreeTierLimits {
    public static let maxItems = 5
}

/// Suggested SF Symbols for naming a new zone. Purely a UI convenience list — any symbol name may
/// be stored on a `Zone`.
public enum ZoneSymbolSuggestions {
    public static let all: [String] = [
        "square.grid.2x2.fill",
        "cabinet.fill",
        "door.left.hand.closed",
        "car.fill",
        "bed.double.fill",
        "sofa.fill",
        "washer.fill",
        "fork.knife",
        "briefcase.fill",
        "backpack.fill",
        "wrench.and.screwdriver.fill",
        "leaf.fill",
    ]
}
