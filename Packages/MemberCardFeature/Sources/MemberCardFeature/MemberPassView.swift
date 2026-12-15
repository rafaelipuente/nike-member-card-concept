import SwiftUI

struct MemberPassView: View {
    let name: String
    let memberSinceLine: String
    let memberID: String
    var adjustsBrightness = false
    var onDismiss: () -> Void = {}

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            Theme.canvas.ignoresSafeArea()
            VStack(spacing: 0) {
                navigationBar
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        passCard
                        Text(MemberPassCopy.summary)
                            .font(.system(size: 17))
                            .foregroundStyle(Theme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                        VStack(alignment: .leading, spacing: 22) {
                            ForEach(Array(MemberPassCopy.benefits.enumerated()), id: \.offset) { _, benefit in
                                benefitRow(icon: benefit.icon, text: benefit.text)
                            }
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
                .scrollIndicators(.hidden)
            }
            .offset(y: max(dragOffset, 0))
        }
        .overlay(alignment: .bottom) {
            ProfileTabBar()
                .padding(.bottom, 8)
        }
        .simultaneousGesture(dismissDrag)
        .preferredColorScheme(.dark)
        .onAppear {
            guard adjustsBrightness else { return }
            ScreenBrightness.raiseToMaximum()
        }
        .onDisappear {
            guard adjustsBrightness else { return }
            ScreenBrightness.restore()
        }
    }

    private var navigationBar: some View {
        ZStack {
            Text("Member Pass")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
            HStack {
                Button(action: onDismiss) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private var passCard: some View {
        VStack(spacing: 16) {
            Text(name)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(memberSinceLine)
                .font(.system(size: 17))
                .foregroundStyle(Theme.secondaryText)
            qrCode
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18)
        .padding(.top, 28)
        .padding(.bottom, 26)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.grouped)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name). \(memberSinceLine). Member code.")
    }

    @ViewBuilder
    private var qrCode: some View {
        let side: CGFloat = 232
        if let image = MemberPassCode.image(for: memberID, side: side * 3) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .frame(width: side, height: side)
                .padding(12)
                .background(Color.white)
        }
    }

    private func benefitRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(.white)
                .frame(width: 28, alignment: .center)
            Text(text)
                .font(.system(size: 17))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: 16)
            .onChanged { value in
                if value.translation.height > 0 {
                    dragOffset = value.translation.height
                }
            }
            .onEnded { value in
                if value.translation.height > 120 {
                    dragOffset = 0
                    onDismiss()
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                        dragOffset = 0
                    }
                }
            }
    }
}
