import XCTest
@testable import MemberCardFeature

@MainActor
final class UnlockEngineTests: XCTestCase {
    private let empty = MemberStats(years: 0, purchaseCount: 0, purchaseStreak: 0, launchWins: 0)

    func testAlwaysIsUnlockedWithEmptyStats() {
        XCTAssertTrue(UnlockEngine.isUnlocked(.always, stats: empty))
        let ids = UnlockEngine.unlockedIDs(in: SkinCatalog.all, stats: empty)
        XCTAssertEqual(ids, [SkinCatalog.yearStripes])
    }

    func testYearsRuleUnlocksCementAtEight() {
        let below = MemberStats(years: 7, purchaseCount: 0, purchaseStreak: 0, launchWins: 0)
        let at = MemberStats(years: 8, purchaseCount: 0, purchaseStreak: 0, launchWins: 0)
        let cement = SkinCatalog.skin(id: SkinCatalog.cement88)!
        XCTAssertFalse(UnlockEngine.isUnlocked(cement, stats: below))
        XCTAssertTrue(UnlockEngine.isUnlocked(cement, stats: at))
    }

    func testPurchaseRuleUnlocksMeshAtFour() {
        let below = MemberStats(years: 0, purchaseCount: 3, purchaseStreak: 0, launchWins: 0)
        let at = MemberStats(years: 0, purchaseCount: 4, purchaseStreak: 0, launchWins: 0)
        let mesh = SkinCatalog.skin(id: SkinCatalog.mesh89)!
        XCTAssertFalse(UnlockEngine.isUnlocked(mesh, stats: below))
        XCTAssertTrue(UnlockEngine.isUnlocked(mesh, stats: at))
    }

    func testLaunchRuleUnlocksPatentAtOne() {
        let below = MemberStats(years: 0, purchaseCount: 0, purchaseStreak: 0, launchWins: 0)
        let at = MemberStats(years: 0, purchaseCount: 0, purchaseStreak: 0, launchWins: 1)
        let patent = SkinCatalog.skin(id: SkinCatalog.patent95)!
        XCTAssertFalse(UnlockEngine.isUnlocked(patent, stats: below))
        XCTAssertTrue(UnlockEngine.isUnlocked(patent, stats: at))
    }

    func testStreakRuleUnlocksFlameAtThree() {
        let below = MemberStats(years: 0, purchaseCount: 0, purchaseStreak: 2, launchWins: 0)
        let at = MemberStats(years: 0, purchaseCount: 0, purchaseStreak: 3, launchWins: 0)
        let flame = SkinCatalog.skin(id: SkinCatalog.flame)!
        XCTAssertFalse(UnlockEngine.isUnlocked(flame, stats: below))
        XCTAssertTrue(UnlockEngine.isUnlocked(flame, stats: at))
        XCTAssertEqual(flame.rarity, .epic)
    }

    func testRequirementTextStaysGeneric() {
        let text = SkinCatalog.all.map { UnlockEngine.requirement(for: $0.unlock) }.joined(separator: " ")
        XCTAssertFalse(text.localizedCaseInsensitiveContains("Nike"))
        XCTAssertFalse(text.localizedCaseInsensitiveContains("Jordan"))
        XCTAssertTrue(text.contains("A 3-purchase streak"))
        XCTAssertTrue(text.contains("8 years"))
    }

    func testSelectionPersistsForAnUnlockedSkin() {
        let suite = "arc-skins-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let stats = MemberStats(years: 11, purchaseCount: 4, purchaseStreak: 3, launchWins: 1)
        let first = ProfileViewModel(defaults: defaults, stats: stats)
        first.selectSkin(id: SkinCatalog.flame)
        let second = ProfileViewModel(defaults: defaults, stats: stats)
        XCTAssertEqual(second.selectedSkinID, SkinCatalog.flame)
        defaults.removePersistentDomain(forName: suite)
    }
}
