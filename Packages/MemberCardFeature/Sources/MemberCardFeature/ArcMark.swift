import SwiftUI

/// Original placeholder mark: a ring and a shorter inner arc. Not a brand logo.
struct ArcMark: View {
    var tint: Color = .white

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Circle()
                .stroke(lineWidth: 2.2)
            Circle()
                .fill(tint)
                .frame(width: 7, height: 7)
                .offset(x: 2, y: -1)
        }
        .frame(width: 28, height: 28)
        .foregroundStyle(tint)
        .accessibilityLabel("ARC")
    }
}
