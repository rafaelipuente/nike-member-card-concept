import SwiftUI

/// Original placeholder mark: a ring and a shorter inner arc. Not a brand logo.
struct ArcMark: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 2.2)
            Circle()
                .trim(from: 0.12, to: 0.58)
                .stroke(style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .rotationEffect(.degrees(-20))
                .padding(6)
        }
        .frame(width: 28, height: 28)
        .foregroundStyle(.white)
        .accessibilityLabel("ARC")
    }
}
