import SwiftUI

struct SkinCard: View {
    var skin: Skin
    var sinceYear: Int
    var stripeCount: Int
    var motion: MotionState = .rest
    var reducesMotion = false
    var animates = false
    var useShader = false
    var celebrates = false
    var onOpenPass: () -> Void = {}
    var onOpenPicker: () -> Void = {}
    var onPress: (Bool) -> Void = { _ in }
    var onDrag: (CGSize) -> Void = { _ in }
    var onDragEnd: () -> Void = {}

    @State private var swap: CGFloat = 0

    var body: some View {
        Group {
            if animates && skin.recipe.effect != .flame {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    card(phase: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                card(phase: 0)
            }
        }
        .onChange(of: skin.id) { _, _ in
            swap = 1
            withAnimation(.easeOut(duration: 0.38)) {
                swap = 0
            }
        }
    }

    private func card(phase: Double) -> some View {
        let ink = SkinInk.resolve(skin.recipe.effect)
        let frozen = reducesMotion || !animates
        return ZStack(alignment: .topLeading) {
            SkinBackdrop(
                skin: skin,
                motion: motion,
                stripeCount: stripeCount,
                animates: animates,
                phase: phase
            )
            if skin.recipe.effect != .cement && skin.recipe.effect != .flame {
                CardGrain(
                    tint: .white,
                    scale: skin.recipe.noiseScale,
                    seed: 7,
                    coverage: 0.28
                )
                .equatable()
                .opacity(0.18)
                .blendMode(.overlay)
                .allowsHitTesting(false)
            }
            SpecularGlare(motion: motion, frozen: frozen, amount: skin.recipe.sheen)
            face(ink: ink)
            if celebrates && !reducesMotion {
                LightSweep()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: SkinMetrics.height)
        .clipShape(RoundedRectangle(cornerRadius: SkinMetrics.radius, style: .continuous))
        .modifier(
            FlameShaderModifier(
                enabled: useShader && skin.recipe.effect == .flame,
                flare: motion.flare,
                animates: animates && !reducesMotion
            )
        )
        .overlay {
            RoundedRectangle(cornerRadius: SkinMetrics.radius, style: .continuous)
                .strokeBorder(ink.primary.opacity(skin.recipe.effect == .cement ? 0.16 : 0.18), lineWidth: 0.8)
        }
        .shadow(
            color: .black.opacity(skin.recipe.effect == .cement ? 0.16 : 0.38),
            radius: 18,
            x: frozen ? 0 : CGFloat(motion.roll) * 12,
            y: 14
        )
        .rotation3DEffect(
            .radians(reducesMotion ? 0 : motion.pitch),
            axis: (x: 1, y: 0, z: 0),
            perspective: 0.55
        )
        .rotation3DEffect(
            .radians(reducesMotion ? 0 : -motion.roll),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.55
        )
        .scaleEffect(scale)
        .blur(radius: swap * 10)
        .scaleEffect(1 - swap * 0.035)
        .contentShape(RoundedRectangle(cornerRadius: SkinMetrics.radius, style: .continuous))
        .onTapGesture(perform: onOpenPass)
        .onLongPressGesture(minimumDuration: 0.12, maximumDistance: 28, pressing: onPress, perform: {})
        .highPriorityGesture(tiltGesture)
        .sensoryFeedback(.impact(weight: .light, intensity: 0.55), trigger: motion.pressing)
        .sensoryFeedback(.success, trigger: celebrates)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("ARC member since \(sinceYear). \(skin.name).")
        .accessibilityHint("Shows the member pass")
        .animation(.spring(response: 0.32, dampingFraction: 0.68), value: motion.pressing)
        .animation(.spring(response: 0.46, dampingFraction: 0.72), value: celebrates)
    }

    private var scale: CGFloat {
        if reducesMotion { return 1 }
        if motion.pressing { return 0.972 }
        if celebrates { return 1.028 }
        return 1
    }

    private var tiltGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                onDrag(value.translation)
            }
            .onEnded { _ in
                onDragEnd()
            }
    }

    private func face(ink: SkinInk) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                ArcMark(tint: ink.mark)
                Spacer(minLength: 8)
                Button(action: onOpenPicker) {
                    Text(skin.name.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .tracking(1.3)
                        .foregroundStyle(ink.primary.opacity(0.86))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(ink.primary.opacity(0.08)))
                        .overlay(Capsule().strokeBorder(ink.primary.opacity(0.18), lineWidth: 0.6))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Skins")
            }
            Spacer(minLength: 8)
            Text("ARC Member")
                .font(.system(size: 30, weight: .regular, design: .serif))
                .foregroundStyle(ink.primary)
            Text("Since \(String(sinceYear))")
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundStyle(ink.secondary)
                .padding(.top, 3)
            if skin.recipe.effect == .mesh {
                Text("FLIGHT")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .tracking(3.2)
                    .foregroundStyle(ink.primary.opacity(0.78))
                    .padding(.top, 12)
            }
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                Image(systemName: "qrcode")
                Text("View ARC Pass")
                Spacer(minLength: 8)
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .medium))
            }
            .font(.system(size: 15))
            .foregroundStyle(ink.secondary)
        }
        .padding(22)
    }
}

private struct SkinInk {
    var primary: Color
    var secondary: Color
    var mark: Color

    static func resolve(_ effect: SkinEffect) -> SkinInk {
        if effect == .cement {
            let ink = Color(red: 0.13, green: 0.12, blue: 0.11)
            return SkinInk(primary: ink, secondary: ink.opacity(0.62), mark: ink)
        }
        return SkinInk(primary: .white, secondary: Theme.secondaryText, mark: .white)
    }
}

private struct LightSweep: View {
    @State private var travel = false

    var body: some View {
        GeometryReader { proxy in
            LinearGradient(
                colors: [.clear, Color.white.opacity(0.55), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: proxy.size.width * 0.32)
            .offset(x: travel ? proxy.size.width : -proxy.size.width * 0.4)
            .blendMode(.screen)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9)) {
                    travel = true
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct FlameShaderModifier: ViewModifier {
    var enabled: Bool
    var flare: Double
    var animates: Bool

    func body(content: Content) -> some View {
        if enabled {
            if animates {
                TimelineView(.animation(minimumInterval: 1.0 / 120.0)) { timeline in
                    shaded(content, time: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                shaded(content, time: 0.35)
            }
        } else {
            content
        }
    }

    private func shaded(_ content: Content, time: Double) -> some View {
        content
            .visualEffect { view, proxy in
                view.layerEffect(
                    ShaderLibrary.bundle(.module).flameBorder(
                        .float2(proxy.size),
                        .float(Float(time)),
                        .float(Float(flare))
                    ),
                    maxSampleOffset: CGSize(width: 16, height: 16)
                )
            }
    }
}
