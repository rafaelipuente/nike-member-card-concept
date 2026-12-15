import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

enum MemberPassCode {
    /// A square QR image for `memberID`. Scaling uses nearest-neighbor so the modules stay crisp.
    static func image(for memberID: String, side: CGFloat) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(memberID.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }

        let extent = output.extent.integral
        guard extent.width > 0, side > 0 else { return nil }
        let context = CIContext(options: [.workingColorSpace: NSNull()])
        guard let modules = context.createCGImage(output, from: extent) else { return nil }

        let pixels = Int(side.rounded())
        guard pixels > 0 else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: pixels, height: pixels),
            format: format
        )
        return renderer.image { rendererContext in
            rendererContext.cgContext.interpolationQuality = .none
            rendererContext.cgContext.draw(
                modules,
                in: CGRect(x: 0, y: 0, width: pixels, height: pixels)
            )
        }
    }

    static func payload(in image: UIImage) -> String? {
        guard let source = CIImage(image: image) else { return nil }
        let context = CIContext()
        guard let detector = CIDetector(
            ofType: CIDetectorTypeQRCode,
            context: context,
            options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
        ) else { return nil }
        let codes = detector.features(in: source) as? [CIQRCodeFeature]
        return codes?.first?.messageString
    }
}
