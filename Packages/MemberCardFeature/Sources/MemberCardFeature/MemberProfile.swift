import Foundation

public struct MemberProfile: Equatable, Sendable {
    public var firstName: String
    public var lastName: String
    public var email: String
    public var phone: String
    public var memberSince: Date
    public var memberID: String

    public init(
        firstName: String,
        lastName: String,
        email: String,
        phone: String,
        memberSince: Date,
        memberID: String
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phone = phone
        self.memberSince = memberSince
        self.memberID = memberID
    }

    public static let alexRivera = MemberProfile(
        firstName: "Alex",
        lastName: "Rivera",
        email: "alex.rivera@example.com",
        phone: "(415) 555-0198",
        memberSince: MemberCalendar.date(year: 2015, month: 3, day: 12),
        memberID: "ARC-2015-7K4M"
    )
}
