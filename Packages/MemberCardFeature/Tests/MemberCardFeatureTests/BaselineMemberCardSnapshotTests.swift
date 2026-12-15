import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import MemberCardFeature

final class BaselineMemberCardSnapshotTests: XCTestCase {
    func testBaselineMemberCard() {
        let card = BaselineMemberCard(sinceYear: 2015)
            .padding(20)
            .frame(width: 390)
            .background(Theme.grouped)
        let traits = UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: .dark),
            UITraitCollection(displayScale: 3)
        ])
        assertSnapshot(
            of: card,
            as: .image(
                perceptualPrecision: 0.98,
                layout: .sizeThatFits,
                traits: traits
            )
        )
    }
}
