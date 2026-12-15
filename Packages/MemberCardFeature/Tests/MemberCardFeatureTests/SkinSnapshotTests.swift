import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import MemberCardFeature

final class SkinSnapshotTests: XCTestCase {
    private let traits = UITraitCollection(traitsFrom: [
        UITraitCollection(userInterfaceStyle: .dark),
        UITraitCollection(displayScale: 3)
    ])

    func testYearStripes() {
        assertSkin(SkinCatalog.yearStripes)
    }

    func testPatent95() {
        assertSkin(SkinCatalog.patent95)
    }

    func testMesh89() {
        assertSkin(SkinCatalog.mesh89)
    }

    func testCement88() {
        assertSkin(SkinCatalog.cement88)
    }

    func testFlame() {
        assertSkin(SkinCatalog.flame)
    }

    private func assertSkin(_ id: String, testName: String = #function) {
        let skin = SkinCatalog.skin(id: id)!
        let card = SkinCard(
            skin: skin,
            sinceYear: 2015,
            stripeCount: 11,
            motion: .rest,
            reducesMotion: true,
            animates: false,
            useShader: false
        )
        .padding(20)
        .frame(width: 390)
        .background(Theme.grouped)
        assertSnapshot(
            of: card,
            as: .image(perceptualPrecision: 0.98, layout: .sizeThatFits, traits: traits),
            testName: testName
        )
    }
}
