import XCTest
@testable import MemberCardFeature

final class MemberPassCodeTests: XCTestCase {
    func testImageEncodesTheMemberIDAtTheRequestedSize() throws {
        let memberID = MemberProfile.alexRivera.memberID
        let side: CGFloat = 312
        let image = try XCTUnwrap(MemberPassCode.image(for: memberID, side: side))
        XCTAssertEqual(image.size.width, side, accuracy: 0.5)
        XCTAssertEqual(image.size.height, side, accuracy: 0.5)
        XCTAssertEqual(MemberPassCode.payload(in: image), memberID)
    }

    func testADifferentIDProducesADifferentPayload() throws {
        let image = try XCTUnwrap(MemberPassCode.image(for: "ARC-OTHER-1", side: 280))
        XCTAssertEqual(MemberPassCode.payload(in: image), "ARC-OTHER-1")
        XCTAssertNotEqual(MemberPassCode.payload(in: image), MemberProfile.alexRivera.memberID)
    }

    func testPassCopyDoesNotUseTheReferenceBrand() {
        let text = ([MemberPassCopy.summary] + MemberPassCopy.benefits.map(\.text)).joined(separator: " ")
        XCTAssertFalse(text.localizedCaseInsensitiveContains("Nike"))
        XCTAssertFalse(text.localizedCaseInsensitiveContains("SNKRS"))
    }
}
