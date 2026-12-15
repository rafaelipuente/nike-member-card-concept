import XCTest
@testable import MemberCardFeature

@MainActor
final class YearStripesTests: XCTestCase {
    func testStripeCountMatchesCompletedYears() {
        XCTAssertEqual(YearStripes.count(completedYears: 0), 0)
        XCTAssertEqual(YearStripes.count(completedYears: 1), 1)
        XCTAssertEqual(YearStripes.count(completedYears: 11), 11)
    }

    func testNegativeYearsDoNotDrawStripes() {
        XCTAssertEqual(YearStripes.count(completedYears: -4), 0)
    }

    func testAlexRiveraDrawsElevenStripes() {
        let model = ProfileViewModel(now: MemberCalendar.date(year: 2026, month: 12, day: 14))
        XCTAssertEqual(YearStripes.count(completedYears: model.completedYears), 11)
        XCTAssertEqual(model.stats.years, 11)
    }
}
