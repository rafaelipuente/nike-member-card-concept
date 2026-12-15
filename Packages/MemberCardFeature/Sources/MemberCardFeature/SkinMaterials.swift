import SwiftUI

enum SkinNoise {
    static func unit(x: Int, y: Int, seed: Int) -> Double {
        var n = UInt64(bitPattern: Int64(x &* 374761393 &+ y &* 668265263 &+ seed &* 1_440_662_683))
        n = (n ^ (n >> 13)) &* 1_274_126_177
        n = n ^ (n >> 16)
        return Double(n % 10_000) / 10_000
    }
}

struct CardGrain: View, Equatable {
    var tint: Color
    var scale: Double
    var seed: Int
    var coverage: Double

    var body: some View {
        Canvas { context, size in
            let stride = max(3, Int((5.0 / max(scale, 0.4)).rounded()))
            var x = 0
            while x < Int(size.width) {
                var y = 0
                while y < Int(size.height) {
                    let roll = SkinNoise.unit(x: x, y: y, seed: seed)
                    if roll > (1 - coverage) {
                        let shade = 0.04 + roll * 0.12
                        let rect = CGRect(x: CGFloat(x), y: CGFloat(y), width: 1.4, height: 1.4)
                        context.fill(Path(rect), with: .color(tint.opacity(shade)))
                    }
                    y += stride
                }
                x += stride
            }
        }
        .allowsHitTesting(false)
    }
}

struct SkinBackdrop: View {
    var skin: Skin
    var motion: MotionState
    var stripeCount: Int
    var animates: Bool
    var phase: Double

    var body: some View {
        switch skin.recipe.effect {
        case .yearStripes:
            YearStripesBackdrop(recipe: skin.recipe, count: stripeCount, animates: animates, phase: phase)
        case .patent:
            PatentBackdrop(recipe: skin.recipe, motion: motion, animates: animates, phase: phase)
        case .mesh:
            MeshBackdrop(recipe: skin.recipe, motion: motion, phase: phase)
        case .cement:
            CementBackdrop(recipe: skin.recipe, animates: animates, phase: phase)
        case .flame:
            FlameBackdrop(recipe: skin.recipe, animates: animates, flare: motion.flare)
        }
    }
}

private struct YearStripesBackdrop: View {
    var recipe: SkinRecipe
    var count: Int
    var animates: Bool
    var phase: Double
    @State private var reveal: Double

    init(recipe: SkinRecipe, count: Int, animates: Bool, phase: Double) {
        self.recipe = recipe
        self.count = count
        self.animates = animates
        self.phase = phase
        _reveal = State(initialValue: animates ? 0 : 1)
    }

    var body: some View {
        let ink = recipe.color(0, fallback: .black)
        let pearl = recipe.color(1, fallback: .white)
        ZStack {
            ink
            LinearGradient(
                colors: [pearl.opacity(0.08), .clear, pearl.opacity(0.05)],
                startPoint: .top,
                endPoint: .bottom
            )
            Canvas { context, size in
                let stripes = max(count, 0)
                guard stripes > 0 else { return }
                let inset: CGFloat = 20
                let span = size.width - inset * 2
                let gap = span / CGFloat(stripes)
                let travel = animates ? (phase.truncatingRemainder(dividingBy: 5) / 5) : -1
                for index in 0..<stripes {
                    let threshold = Double(index) / Double(max(stripes, 1))
                    let fade = min(1, max(0, (reveal - threshold) * Double(stripes)))
                    guard fade > 0.01 else { continue }
                    let x = inset + gap * (CGFloat(index) + 0.5)
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 18))
                    path.addLine(to: CGPoint(x: x, y: size.height - 18))
                    let depth = 0.16 + 0.28 * (Double(index + 1) / Double(stripes))
                    let near = abs(Double(index) / Double(max(stripes - 1, 1)) - travel) < 0.06 ? 0.1 : 0
                    context.stroke(
                        path,
                        with: .color(pearl.opacity((depth + near) * fade)),
                        lineWidth: 1.15
                    )
                }
            }
        }
        .onAppear {
            guard animates else { return }
            withAnimation(.easeOut(duration: 1.2)) {
                reveal = 1
            }
        }
    }
}

private struct PatentBackdrop: View {
    var recipe: SkinRecipe
    var motion: MotionState
    var animates: Bool
    var phase: Double

    var body: some View {
        let black = recipe.color(0, fallback: .black)
        let white = recipe.color(1, fallback: .white)
        let purple = recipe.color(2, fallback: .purple)
        let drift = animates ? sin(phase * 0.35) * 22 : 16
        let slide = CGFloat(motion.roll) * 150 + drift
        ZStack {
            LinearGradient(
                colors: [black, black.opacity(0.92), purple.opacity(0.55)],
                startPoint: .top,
                endPoint: .bottom
            )
            LinearGradient(
                colors: [white.opacity(0.22 * recipe.sheen), .clear],
                startPoint: .top,
                endPoint: .center
            )
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, white.opacity(0.55 * recipe.sheen), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 14)
                .rotationEffect(.degrees(-18))
                .offset(x: slide)
            VStack {
                Spacer()
                LinearGradient(
                    colors: [white.opacity(0.55), purple.opacity(0.45), white.opacity(0.2)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(height: 14)
                .opacity(0.72)
            }
        }
    }
}

private struct MeshBackdrop: View {
    var recipe: SkinRecipe
    var motion: MotionState
    var phase: Double

    var body: some View {
        let black = recipe.color(0, fallback: .black)
        let red = recipe.color(1, fallback: .red)
        let cement = recipe.color(2, fallback: .gray)
        let spacing = max(5, 8 / recipe.noiseScale)
        let drift = CGSize(width: CGFloat(motion.roll) * 14 + CGFloat(sin(phase * 0.25)) * 2, height: CGFloat(motion.pitch) * 10)
        ZStack {
            black
            VStack(spacing: 0) {
                Color.clear.frame(height: 46)
                red.opacity(0.92).frame(height: 7)
                cement.opacity(0.18)
            }
            mesh(color: cement.opacity(0.55), spacing: spacing, offset: .zero, line: 0.6)
            mesh(color: red.opacity(0.28), spacing: spacing, offset: drift, line: 0.7)
            LinearGradient(
                colors: [.clear, black.opacity(0.25)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private func mesh(color: Color, spacing: Double, offset: CGSize, line: CGFloat) -> some View {
        Canvas { context, size in
            var path = Path()
            let step = CGFloat(spacing)
            var x = offset.width.truncatingRemainder(dividingBy: step) - step
            while x < size.width + step {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y = offset.height.truncatingRemainder(dividingBy: step) - step
            while y < size.height + step {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(color), lineWidth: line)
        }
        .allowsHitTesting(false)
    }
}

private struct CementBackdrop: View {
    var recipe: SkinRecipe
    var animates: Bool
    var phase: Double

    var body: some View {
        let paper = recipe.color(0, fallback: .white)
        let cement = recipe.color(1, fallback: .gray)
        let red = recipe.color(2, fallback: .red)
        let sweep = animates ? sin(phase * 0.28) : -0.35
        ZStack {
            LinearGradient(colors: [paper, cement.opacity(0.85), paper], startPoint: .topLeading, endPoint: .bottomTrailing)
            CardGrain(tint: cement, scale: recipe.noiseScale, seed: 88, coverage: 0.55)
                .equatable()
                .opacity(0.9)
            Ellipse()
                .fill(Color.white.opacity(0.14))
                .frame(width: 240, height: 70)
                .blur(radius: 26)
                .offset(x: CGFloat(sweep) * 120, y: -36)
            Ellipse()
                .fill(red.opacity(0.08))
                .frame(width: 180, height: 46)
                .blur(radius: 22)
                .offset(x: CGFloat(-sweep) * 90, y: 28)
            Text("'88")
                .font(.system(size: 108, weight: .regular, design: .serif))
                .foregroundStyle(red.opacity(0.2))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 8)
                .offset(y: 8)
            Capsule()
                .fill(red.opacity(0.85))
                .frame(width: 96, height: 2)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, 28)
                .padding(.bottom, 58)
        }
    }
}

private struct FlameBackdrop: View {
    var recipe: SkinRecipe
    var animates: Bool
    var flare: Double

    var body: some View {
        let coal = recipe.color(0, fallback: .black)
        let ember = recipe.color(1, fallback: .orange)
        let heat = recipe.color(2, fallback: .red)
        ZStack {
            LinearGradient(colors: [coal, Color.black], startPoint: .top, endPoint: .bottom)
            RadialGradient(
                colors: [heat.opacity(0.28 + flare * 0.2), .clear],
                center: .bottom,
                startRadius: 8,
                endRadius: 180
            )
            if !animates {
                RoundedRectangle(cornerRadius: SkinMetrics.radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [ember.opacity(0.15), heat.opacity(0.85), ember.opacity(0.2), heat.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.4
                    )
                    .blur(radius: 0.6)
                    .padding(1)
                RoundedRectangle(cornerRadius: SkinMetrics.radius, style: .continuous)
                    .strokeBorder(ember.opacity(0.35), lineWidth: 7)
                    .blur(radius: 6)
                    .padding(1)
            }
        }
    }
}

struct SpecularGlare: View {
    var motion: MotionState
    var frozen: Bool
    var amount: Double

    var body: some View {
        GeometryReader { proxy in
            let nx = frozen ? 0.5 : 0.5 + (motion.roll / TiltMath.limit) * 0.35
            let ny = frozen ? 0.0 : max(0, (motion.pitch / TiltMath.limit) * 0.2)
            LinearGradient(
                colors: [
                    Color.white.opacity((frozen ? 0.05 : 0.16) * max(amount, 0.2)),
                    Color.white.opacity(0.02),
                    .clear
                ],
                startPoint: UnitPoint(x: nx, y: ny),
                endPoint: UnitPoint(x: 1 - nx, y: 0.72)
            )
            .frame(width: proxy.size.width, height: proxy.size.height)
            .blendMode(.screen)
            .allowsHitTesting(false)
        }
    }
}
