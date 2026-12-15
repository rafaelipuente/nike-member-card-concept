import Foundation

public enum MembershipTier: String, Equatable, Sendable, CaseIterable {
    case bronze
    case silver
    case gold
    case holo

    public var title: String {
        switch self {
        case .bronze: "Bronze"
        case .silver: "Silver"
        case .gold: "Gold"
        case .holo: "Holo"
        }
    }
}

public enum MemberCalendar {
    public static let gregorianUTC: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    public static func date(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.year = year
        components.month = month
        components.day = day
        guard let date = gregorianUTC.date(from: components) else {
            preconditionFailure("Expected a valid calendar date.")
        }
        return date
    }
}

public enum Membership {
    /// Whole years from `since` to `now`. A future join date counts as zero.
    public static func completedYears(
        since: Date,
        now: Date,
        calendar: Calendar = MemberCalendar.gregorianUTC
    ) -> Int {
        let years = calendar.dateComponents([.year], from: since, to: now).year ?? 0
        return max(0, years)
    }

    /// Bronze under 3 years, silver 3–5, gold 6–9, holo 10 and above.
    /// Values under 3, including negatives, are bronze.
    public static func tier(forCompletedYears years: Int) -> MembershipTier {
        switch years {
        case ..<3:
            return .bronze
        case 3...5:
            return .silver
        case 6...9:
            return .gold
        default:
            return .holo
        }
    }
}
