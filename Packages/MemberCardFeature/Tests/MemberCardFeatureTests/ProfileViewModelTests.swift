import XCTest
@testable import MemberCardFeature

@MainActor
final class ProfileViewModelTests: XCTestCase {
    private var referenceDay: Date {
        MemberCalendar.date(year: 2026, month: 12, day: 14)
    }

    func testAlexRiveraIsHoloAfterElevenYears() {
        let viewModel = ProfileViewModel(now: referenceDay)
        XCTAssertEqual(viewModel.displayName, "Alex Rivera")
        XCTAssertEqual(viewModel.profile.memberID, "ARC-2015-7K4M")
        XCTAssertEqual(viewModel.memberSinceYear, 2015)
        XCTAssertEqual(viewModel.completedYears, 11)
        XCTAssertEqual(viewModel.tier, .holo)
        XCTAssertEqual(viewModel.cardStyle, .baseline)
    }

    func testCardStyleStartsOnBaselineAndCanSwitch() {
        let viewModel = ProfileViewModel(now: referenceDay)
        XCTAssertEqual(viewModel.cardStyle, .baseline)
        viewModel.cardStyle = .redesign
        XCTAssertEqual(viewModel.cardStyle, .redesign)
    }

    func testMemberSinceLineUsesMonthAndYear() {
        let viewModel = ProfileViewModel(now: referenceDay)
        XCTAssertEqual(viewModel.memberSinceLine, "Member Since May 2015")
    }

    func testMemberSinceLineFollowsTheJoinMonth() {
        var profile = MemberProfile.alexRivera
        profile.memberSince = MemberCalendar.date(year: 2018, month: 11, day: 2)
        let viewModel = ProfileViewModel(profile: profile, now: referenceDay)
        XCTAssertEqual(viewModel.memberSinceLine, "Member Since November 2018")
    }

    func testTwoCompletedYearsStayBronze() {
        var profile = MemberProfile.alexRivera
        profile.memberSince = MemberCalendar.date(year: 2024, month: 6, day: 1)
        let viewModel = ProfileViewModel(profile: profile, now: referenceDay)
        XCTAssertEqual(viewModel.completedYears, 2)
        XCTAssertEqual(viewModel.tier, .bronze)
    }

    func testSilverGoldAndHoloEdges() {
        let edges: [(Date, MembershipTier)] = [
            (MemberCalendar.date(year: 2023, month: 12, day: 14), .silver),
            (MemberCalendar.date(year: 2020, month: 12, day: 14), .gold),
            (MemberCalendar.date(year: 2016, month: 12, day: 14), .holo)
        ]
        for (since, tier) in edges {
            var profile = MemberProfile.alexRivera
            profile.memberSince = since
            let viewModel = ProfileViewModel(profile: profile, now: referenceDay)
            XCTAssertEqual(viewModel.tier, tier, "since \(since)")
        }
    }
}
