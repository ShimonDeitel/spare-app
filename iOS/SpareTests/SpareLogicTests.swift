import XCTest
@testable import Spare

/// Deterministic core-logic tests for the recency/staleness engine: no UI, no persistence, no
/// network — every expected value below was hand-verified against the implementation:
/// `daysSinceUpdate = Int(now.timeIntervalSince(lastUpdated) / 86_400)`, clamped to a minimum of
/// 0, with bands `<7` -> recentlyConfirmed, `7...30` -> shouldCheck, everything else -> longUnconfirmed.
final class SpareLogicTests: XCTestCase {

    /// Fixed reference instant so every test is fully reproducible.
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func item(_ name: String, daysAgo: Double) -> TrackedItem {
        TrackedItem(
            name: name,
            currentZoneID: nil,
            currentZoneName: "Test Zone",
            lastUpdated: now.addingTimeInterval(-daysAgo * 86_400)
        )
    }

    // MARK: daysSince

    func testDaysSinceIsZeroWhenLastUpdatedIsNow() {
        XCTAssertEqual(RecencyEngine.daysSince(now, now: now), 0)
    }

    func testDaysSinceClampsToZeroForFutureDates() {
        // Clock skew / test fixtures could produce a lastUpdated after "now" — must never go
        // negative.
        let future = now.addingTimeInterval(3600)
        XCTAssertEqual(RecencyEngine.daysSince(future, now: now), 0)
    }

    func testDaysSinceTruncatesPartialDaysDown() {
        // 6 days and 1 hour elapsed -> still 6 whole days.
        let date = now.addingTimeInterval(-(6 * 86_400 + 3_600))
        XCTAssertEqual(RecencyEngine.daysSince(date, now: now), 6)
    }

    func testDaysSinceVeryOldDate() {
        let date = now.addingTimeInterval(-400 * 86_400)
        XCTAssertEqual(RecencyEngine.daysSince(date, now: now), 400)
    }

    // MARK: staleness bands — exact boundaries

    func testStalenessJustUnderSevenDaysIsRecentlyConfirmed() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 6), .recentlyConfirmed)
    }

    func testStalenessExactlySevenDaysIsShouldCheck() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 7), .shouldCheck)
    }

    func testStalenessExactlyThirtyDaysIsShouldCheck() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 30), .shouldCheck)
    }

    func testStalenessThirtyOneDaysIsLongUnconfirmed() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 31), .longUnconfirmed)
    }

    func testStalenessZeroDaysIsRecentlyConfirmed() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 0), .recentlyConfirmed)
    }

    func testStalenessVeryOldIsLongUnconfirmed() {
        XCTAssertEqual(RecencyEngine.staleness(forDays: 400), .longUnconfirmed)
    }

    // MARK: recency(for:now:) end-to-end, using real Date arithmetic at the boundaries

    func testRecencyAtExactlySevenDaysAgoIsShouldCheck() {
        let staleItem = item("Charger", daysAgo: 7)
        let result = RecencyEngine.recency(for: staleItem, now: now)
        XCTAssertEqual(result.daysSinceUpdate, 7)
        XCTAssertEqual(result.staleness, .shouldCheck)
    }

    func testRecencyAtExactlyThirtyDaysAgoIsShouldCheck() {
        let staleItem = item("Remote", daysAgo: 30)
        let result = RecencyEngine.recency(for: staleItem, now: now)
        XCTAssertEqual(result.daysSinceUpdate, 30)
        XCTAssertEqual(result.staleness, .shouldCheck)
    }

    func testRecencyAtThirtyOneDaysAgoIsLongUnconfirmed() {
        let staleItem = item("Cable", daysAgo: 31)
        let result = RecencyEngine.recency(for: staleItem, now: now)
        XCTAssertEqual(result.daysSinceUpdate, 31)
        XCTAssertEqual(result.staleness, .longUnconfirmed)
    }

    func testRecencyUpdatedRightNowIsRecentlyConfirmed() {
        let freshItem = item("Keys", daysAgo: 0)
        let result = RecencyEngine.recency(for: freshItem, now: now)
        XCTAssertEqual(result.daysSinceUpdate, 0)
        XCTAssertEqual(result.staleness, .recentlyConfirmed)
    }

    // MARK: sortedByStaleness

    func testSortedByStalenessReturnsEmptyArrayForEmptyInput() {
        XCTAssertEqual(RecencyEngine.sortedByStaleness(items: [], now: now), [])
    }

    func testSortedByStalenessOrdersStalestFirst() {
        let items = [
            item("Fresh", daysAgo: 1),
            item("Ancient", daysAgo: 90),
            item("Middling", daysAgo: 15),
        ]
        let sorted = RecencyEngine.sortedByStaleness(items: items, now: now)
        XCTAssertEqual(sorted.map { $0.item.name }, ["Ancient", "Middling", "Fresh"])
        XCTAssertEqual(sorted.map { $0.staleness }, [.longUnconfirmed, .shouldCheck, .recentlyConfirmed])
    }

    func testSortedByStalenessBreaksTiesByNameAscending() {
        // All three items updated exactly the same number of days ago (same daysSinceUpdate,
        // same staleness band) — order must fall back to name, ascending.
        let items = [
            item("Zebra Key", daysAgo: 10),
            item("Apple Charger", daysAgo: 10),
            item("Mango Remote", daysAgo: 10),
        ]
        let sorted = RecencyEngine.sortedByStaleness(items: items, now: now)
        XCTAssertEqual(sorted.map { $0.item.name }, ["Apple Charger", "Mango Remote", "Zebra Key"])
    }

    func testSortedByStalenessWithSingleItem() {
        let items = [item("Only Item", daysAgo: 3)]
        let sorted = RecencyEngine.sortedByStaleness(items: items, now: now)
        XCTAssertEqual(sorted.count, 1)
        XCTAssertEqual(sorted[0].item.name, "Only Item")
        XCTAssertEqual(sorted[0].staleness, .recentlyConfirmed)
    }
}
