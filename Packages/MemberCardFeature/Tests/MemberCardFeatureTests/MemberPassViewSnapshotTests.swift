import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import MemberCardFeature

final class MemberPassViewSnapshotTests: XCTestCase {
    func testMemberPassView() {
        let pass = MemberPassView(
            name: "Alex Rivera",
            memberSinceLine: "Member Since May 2015",
            memberID: MemberProfile.alexRivera.memberID
        )
        .frame(width: 402, height: 874)
        let traits = UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: .dark),
            UITraitCollection(displayScale: 3)
        ])
        assertSnapshot(
            of: pass,
            as: .image(
                perceptualPrecision: 0.98,
                layout: .fixed(width: 402, height: 874),
                traits: traits
            )
        )
    }
}
