import SwiftUI

struct PassFlipModifier: ViewModifier {
    var angle: Double
    var opacity: Double
    var scale: CGFloat

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .rotation3DEffect(
                .degrees(angle),
                axis: (x: 0, y: 1, z: 0),
                anchor: .center,
                perspective: 0.55
            )
            .opacity(opacity)
    }
}

extension AnyTransition {
    static var passFlip: AnyTransition {
        .modifier(
            active: PassFlipModifier(angle: 88, opacity: 0, scale: 0.94),
            identity: PassFlipModifier(angle: 0, opacity: 1, scale: 1)
        )
    }
}
