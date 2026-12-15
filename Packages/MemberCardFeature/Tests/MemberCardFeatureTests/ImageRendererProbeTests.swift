import SwiftUI
import UIKit
import XCTest
@testable import MemberCardFeature

@MainActor
final class ImageRendererProbeTests: XCTestCase {
    func testFlameShaderAndCanvasRendererSamples() throws {
        let shader = try XCTUnwrap(render(useShader: true))
        let canvas = try XCTUnwrap(render(useShader: false))
        let shaderSpread = borderSpread(shader)
        let canvasSpread = borderSpread(canvas)
        print("IMAGE_RENDERER shaderSpread=\(shaderSpread) canvasSpread=\(canvasSpread) shaderSize=\(shader.size) canvasSize=\(canvas.size)")
        try shader.pngData()?.write(to: URL(fileURLWithPath: "/tmp/flame-shader.png"))
        try canvas.pngData()?.write(to: URL(fileURLWithPath: "/tmp/flame-canvas.png"))
        XCTAssertGreaterThan(canvasSpread, 4, "The canvas fallback should have a visible rim")
    }

    private func render(useShader: Bool) -> UIImage? {
        let skin = SkinCatalog.skin(id: SkinCatalog.flame)!
        let card = SkinCard(
            skin: skin,
            sinceYear: 2015,
            stripeCount: 11,
            motion: MotionState(pitch: 0.12, roll: -0.18, pressing: true, flare: 1),
            reducesMotion: false,
            animates: false,
            useShader: useShader
        )
        .frame(width: 390, height: 280)
        let renderer = ImageRenderer(content: card)
        renderer.scale = 2
        renderer.proposedSize = ProposedViewSize(width: 390, height: 280)
        return renderer.uiImage
    }

    private func borderSpread(_ image: UIImage) -> Double {
        guard let cg = image.cgImage else { return -1 }
        let width = cg.width
        let height = cg.height
        let bytesPerRow = width * 4
        var data = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let context = CGContext(
            data: &data,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return -1 }
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        var values: [Double] = []
        let inset = max(2, width / 18)
        for y in 0..<height {
            for x in 0..<width {
                let onBorder = x < inset || y < inset || x >= width - inset || y >= height - inset
                guard onBorder else { continue }
                let index = y * bytesPerRow + x * 4
                let red = Double(data[index])
                let green = Double(data[index + 1])
                let blue = Double(data[index + 2])
                values.append((red + green + blue) / 3)
            }
        }
        guard let maxValue = values.max(), let minValue = values.min() else { return 0 }
        return maxValue - minValue
    }
}
