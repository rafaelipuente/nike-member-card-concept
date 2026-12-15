import XCTest
@testable import MemberCardFeature

final class SkinRecipeTests: XCTestCase {
    func testRecipeDecodesPalettePatternAndEffect() throws {
        let json = """
        {
          "id": "patent-95",
          "name": "Patent '95",
          "rarity": "rare",
          "unlock": { "kind": "launchWinsAtLeast", "threshold": 1 },
          "recipe": {
            "effect": "patent",
            "palette": ["#070709", "#F5F5F7", "#7A5CFF"],
            "pattern": "gloss",
            "noiseScale": 1,
            "sheen": 0.82
          }
        }
        """
        let skin = try JSONDecoder().decode(Skin.self, from: Data(json.utf8))
        XCTAssertEqual(skin.id, "patent-95")
        XCTAssertEqual(skin.recipe.effect, .patent)
        XCTAssertEqual(skin.recipe.pattern, .gloss)
        XCTAssertEqual(skin.recipe.palette, ["#070709", "#F5F5F7", "#7A5CFF"])
        XCTAssertEqual(skin.recipe.sheen, 0.82, accuracy: 0.001)
        XCTAssertEqual(skin.unlock, .launchWinsAtLeast(1))
    }

    func testCatalogRoundTripsThroughJSON() throws {
        let data = try JSONEncoder().encode(SkinCatalog.all)
        let decoded = try JSONDecoder().decode([Skin].self, from: data)
        XCTAssertEqual(decoded, SkinCatalog.all)
        XCTAssertEqual(decoded.map(\.id), [
            SkinCatalog.yearStripes,
            SkinCatalog.cement88,
            SkinCatalog.mesh89,
            SkinCatalog.patent95,
            SkinCatalog.flame
        ])
    }

    func testCatalogNamesAvoidReferenceBrands() {
        let names = SkinCatalog.all.map(\.name).joined(separator: " ")
        XCTAssertFalse(names.localizedCaseInsensitiveContains("Nike"))
        XCTAssertFalse(names.localizedCaseInsensitiveContains("Jordan"))
        XCTAssertFalse(names.localizedCaseInsensitiveContains("Air Jordan"))
    }
}
