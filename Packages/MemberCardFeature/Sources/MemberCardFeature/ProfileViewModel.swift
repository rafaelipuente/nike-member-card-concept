import Foundation
import Observation

public enum CardStyle: String, CaseIterable, Identifiable, Hashable, Sendable {
    case baseline
    case redesign

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .baseline: "Baseline"
        case .redesign: "Redesign"
        }
    }
}

@MainActor
@Observable
public final class ProfileViewModel {
    public var profile: MemberProfile
    public var cardStyle: CardStyle
    public let now: Date
    public let calendar: Calendar

    public init(
        profile: MemberProfile = .alexRivera,
        now: Date = .now,
        calendar: Calendar = MemberCalendar.gregorianUTC,
        cardStyle: CardStyle = .baseline
    ) {
        self.profile = profile
        self.now = now
        self.calendar = calendar
        self.cardStyle = cardStyle
    }

    public var completedYears: Int {
        Membership.completedYears(since: profile.memberSince, now: now, calendar: calendar)
    }

    public var tier: MembershipTier {
        Membership.tier(forCompletedYears: completedYears)
    }

    public var memberSinceYear: Int {
        calendar.component(.year, from: profile.memberSince)
    }

    public var displayName: String {
        "\(profile.firstName) \(profile.lastName)"
    }
}
