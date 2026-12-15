import SwiftUI

struct CardSurface<Content: View>: View {
    var dashed = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(22)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .frame(height: 208)
            .background {
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .fill(Theme.cardFill)
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .strokeBorder(
                        Theme.cardStroke,
                        style: StrokeStyle(lineWidth: 1, dash: dashed ? [6, 5] : [])
                    )
            }
    }
}

struct BaselineMemberCard: View {
    let sinceYear: Int

    var body: some View {
        CardSurface {
            VStack(alignment: .leading, spacing: 0) {
                ArcMark()
                Text("ARC Member")
                    .font(.system(size: 32, weight: .regular, design: .serif))
                    .foregroundStyle(.white)
                    .padding(.top, 18)
                Text("Since \(String(sinceYear))")
                    .font(.system(size: 17, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.secondaryText)
                    .padding(.top, 4)
                Spacer(minLength: 28)
                HStack(spacing: 10) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 16))
                    Text("View ARC Pass")
                        .font(.system(size: 16))
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundStyle(Theme.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("ARC member since \(String(sinceYear)). View ARC Pass.")
    }
}
