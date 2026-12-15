import SwiftUI

struct SkinPicker: View {
    @Bindable var viewModel: ProfileViewModel
    var namespace: Namespace.ID
    var onClose: () -> Void

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.48)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)
            VStack(alignment: .leading, spacing: 16) {
                Capsule()
                    .fill(Color.white.opacity(0.28))
                    .frame(width: 36, height: 4)
                    .frame(maxWidth: .infinity)
                Text("Skins")
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .foregroundStyle(.white)
                Text("Quiet materials. One gesture changes the card.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.secondaryText)
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(SkinCatalog.all) { skin in
                            tile(skin)
                        }
                    }
                    .padding(.bottom, 12)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
            .frame(height: 560)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous)
                    .fill(Theme.grouped)
                    .ignoresSafeArea(edges: .bottom)
            }
            .gesture(dismissDrag)
        }
    }

    private func tile(_ skin: Skin) -> some View {
        let unlocked = UnlockEngine.isUnlocked(skin, stats: viewModel.stats)
        let selected = viewModel.selectedSkinID == skin.id
        return Button {
            guard unlocked else { return }
            withAnimation(.spring(response: 0.46, dampingFraction: 0.84)) {
                viewModel.selectSkin(id: skin.id)
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    SkinBackdrop(
                        skin: skin,
                        motion: .rest,
                        stripeCount: YearStripes.count(completedYears: viewModel.stats.years),
                        animates: false,
                        phase: 0
                    )
                    .blur(radius: unlocked ? 0 : 7)
                    if !unlocked {
                        VStack(spacing: 6) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text(UnlockEngine.requirement(for: skin.unlock))
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(.white)
                        .padding(8)
                    }
                }
                .frame(height: 86)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    if selected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white, lineWidth: 1.5)
                            .matchedGeometryEffect(id: "skin-selection", in: namespace)
                    }
                }
                Text(skin.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Text(skin.rarity.rawValue.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(unlocked ? skin.name : "\(skin.name), locked. \(UnlockEngine.requirement(for: skin.unlock))")
    }

    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: 16)
            .onEnded { value in
                if value.translation.height > 80 {
                    onClose()
                }
            }
    }
}
