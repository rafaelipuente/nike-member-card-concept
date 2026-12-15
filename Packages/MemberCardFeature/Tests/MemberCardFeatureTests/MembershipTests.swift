import XCTest
@testable import MemberCardFeature

final class MembershipTests: XCTestCase {
    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        MemberCalendar.date(year: year, month: month, day: day)
    }

    func testTierBands() {
        let cases: [(Int, MembershipTier)] = [
            (-1, .bronze),
            (0, .bronze),
            (2, .bronze),
            (3, .silver),
            (4, .silver),
            (5, .silver),
            (6, .gold),
            (9, .gold),
            (10, .holo),
            (11, .holo),
            (40, .holo)
        ]
        for (years, expected) in cases {
            XCTAssertEqual(Membership.tier(forCompletedYears: years), expected, "years \(years)")
        }
    }

    func testCompletedYearsUsesWholeAnniversaries() {
        let since = date(2015, 3, 12)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2017, 3, 12)), 2)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2018, 3, 11)), 2)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2018, 3, 12)), 3)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2020, 3, 12)), 5)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2021, 3, 11)), 5)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2021, 3, 12)), 6)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2024, 3, 12)), 9)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2025, 3, 11)), 9)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2025, 3, 12)), 10)
        XCTAssertEqual(Membership.completedYears(since: since, now: date(2026, 12, 14)), 11)
    }

    func testFutureJoinCountsAsZeroYears() {
        let years = Membership.completedYears(since: date(2026, 12, 15), now: date(2026, 12, 14))
        XCTAssertEqual(years, 0)
        XCTAssertEqual(Membership.tier(forCompletedYears: years), .bronze)
    }
}
