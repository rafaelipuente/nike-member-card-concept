import SwiftUI

public enum SkinRarity: String, Codable, Equatable, Sendable, CaseIterable {
    case common
    case rare
    case epic
    case exclusive
}

public enum SkinEffect: String, Codable, Equatable, Sendable {
    case yearStripes
    case patent
    case mesh
    case cement
    case flame
}

public enum SkinPattern: String, Codable, Equatable, Sendable {
    case none
    case stripes
    case gloss
    case mesh
    case grain
    case ember
}

public struct UnlockRule: Equatable, Codable, Sendable {
    public enum Kind: String, Codable, Equatable, Sendable {
        case always
        case yearsAtLeast
        case purchaseCountAtLeast
        case streakAtLeast
        case launchWinsAtLeast
    }

    public var kind: Kind
    public var threshold: Int

    public static let always = UnlockRule(kind: .always, threshold: 0)

    public static func yearsAtLeast(_ value: Int) -> UnlockRule {
        UnlockRule(kind: .yearsAtLeast, threshold: value)
    }

    public static func purchaseCountAtLeast(_ value: Int) -> UnlockRule {
        UnlockRule(kind: .purchaseCountAtLeast, threshold: value)
    }

    public static func streakAtLeast(_ value: Int) -> UnlockRule {
        UnlockRule(kind: .streakAtLeast, threshold: value)
    }

    public static func launchWinsAtLeast(_ value: Int) -> UnlockRule {
        UnlockRule(kind: .launchWinsAtLeast, threshold: value)
    }
}

public struct SkinRecipe: Equatable, Codable, Sendable {
    public var effect: SkinEffect
    public var palette: [String]
    public var pattern: SkinPattern
    public var noiseScale: Double
    public var sheen: Double
}

public struct Skin: Identifiable, Equatable, Codable, Sendable {
    public var id: String
    public var name: String
    public var rarity: SkinRarity
    public var unlock: UnlockRule
    public var recipe: SkinRecipe
}

public struct MemberStats: Equatable, Sendable {
    public var years: Int
    public var purchaseCount: Int
    public var purchaseStreak: Int
    public var launchWins: Int

    public init(years: Int, purchaseCount: Int, purchaseStreak: Int, launchWins: Int) {
        self.years = years
        self.purchaseCount = purchaseCount
        self.purchaseStreak = purchaseStreak
        self.launchWins = launchWins
    }
}

public enum YearStripes {
    public static func count(completedYears: Int) -> Int {
        max(0, completedYears)
    }
}

public enum UnlockEngine {
    public static func isUnlocked(_ rule: UnlockRule, stats: MemberStats) -> Bool {
        switch rule.kind {
        case .always:
            true
        case .yearsAtLeast:
            stats.years >= rule.threshold
        case .purchaseCountAtLeast:
            stats.purchaseCount >= rule.threshold
        case .streakAtLeast:
            stats.purchaseStreak >= rule.threshold
        case .launchWinsAtLeast:
            stats.launchWins >= rule.threshold
        }
    }

    public static func isUnlocked(_ skin: Skin, stats: MemberStats) -> Bool {
        isUnlocked(skin.unlock, stats: stats)
    }

    public static func unlockedIDs(in skins: [Skin], stats: MemberStats) -> Set<String> {
        Set(skins.filter { isUnlocked($0, stats: stats) }.map(\.id))
    }

    public static func requirement(for rule: UnlockRule) -> String {
        switch rule.kind {
        case .always:
            "Always included"
        case .yearsAtLeast:
            "\(rule.threshold) years"
        case .purchaseCountAtLeast:
            "\(rule.threshold) purchases"
        case .streakAtLeast:
            "A \(rule.threshold)-purchase streak"
        case .launchWinsAtLeast:
            rule.threshold == 1 ? "1 launch win" : "\(rule.threshold) launch wins"
        }
    }
}

public enum SkinCatalog {
    public static let yearStripes = "year-stripes"
    public static let patent95 = "patent-95"
    public static let mesh89 = "mesh-89"
    public static let cement88 = "cement-88"
    public static let flame = "flame"

    public static let all: [Skin] = [
        Skin(
            id: yearStripes,
            name: "Year Stripes",
            rarity: .common,
            unlock: .always,
            recipe: SkinRecipe(
                effect: .yearStripes,
                palette: ["#121214", "#E6E6EA", "#8E8E93"],
                pattern: .stripes,
                noiseScale: 1,
                sheen: 0.35
            )
        ),
        Skin(
            id: cement88,
            name: "Cement '88",
            rarity: .rare,
            unlock: .yearsAtLeast(8),
            recipe: SkinRecipe(
                effect: .cement,
                palette: ["#F4F1EA", "#B7B2A9", "#D7261E"],
                pattern: .grain,
                noiseScale: 1.6,
                sheen: 0.22
            )
        ),
        Skin(
            id: mesh89,
            name: "Mesh '89",
            rarity: .rare,
            unlock: .purchaseCountAtLeast(4),
            recipe: SkinRecipe(
                effect: .mesh,
                palette: ["#101114", "#D5121B", "#8C877F"],
                pattern: .mesh,
                noiseScale: 1.35,
                sheen: 0.3
            )
        ),
        Skin(
            id: patent95,
            name: "Patent '95",
            rarity: .rare,
            unlock: .launchWinsAtLeast(1),
            recipe: SkinRecipe(
                effect: .patent,
                palette: ["#070709", "#F5F5F7", "#7A5CFF"],
                pattern: .gloss,
                noiseScale: 1,
                sheen: 0.82
            )
        ),
        Skin(
            id: flame,
            name: "Flame",
            rarity: .epic,
            unlock: .streakAtLeast(3),
            recipe: SkinRecipe(
                effect: .flame,
                palette: ["#140C09", "#FFB15A", "#E24A1B"],
                pattern: .ember,
                noiseScale: 1.1,
                sheen: 0.48
            )
        )
    ]

    public static func skin(id: String) -> Skin? {
        all.first { $0.id == id }
    }
}

enum SkinMetrics {
    static let height: CGFloat = 232
    static let radius: CGFloat = 22
}

extension Color {
    init?(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") {
            text.removeFirst()
        }
        guard text.count == 6, let value = UInt64(text, radix: 16) else { return nil }
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

extension SkinRecipe {
    func color(_ index: Int, fallback: Color) -> Color {
        guard palette.indices.contains(index), let color = Color(hex: palette[index]) else {
            return fallback
        }
        return color
    }
}
