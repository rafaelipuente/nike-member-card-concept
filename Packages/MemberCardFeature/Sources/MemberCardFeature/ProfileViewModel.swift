import Foundation
import Observation

public enum CardStyle: String, CaseIterable, Identifiable, Hashable, Sendable {
    case baseline
    case redesign

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .baseline: "Baseline"
        case .redesign: "Redesign"
        }
    }
}

@MainActor
@Observable
public final class ProfileViewModel {
    public var profile: MemberProfile
    public var cardStyle: CardStyle
    public var isPassPresented: Bool
    public var isPickerPresented: Bool
    public var motion: MotionState
    public var stats: MemberStats
    public var selectedSkinID: String
    public var reduceMotion: Bool
    public var motionDemo: Bool
    public var celebratingSkinID: String?
    public var pressToken: Int
    public let now: Date
    public let calendar: Calendar

    private var sensorPitch = 0.0
    private var sensorRoll = 0.0
    private var originPitch: Double?
    private var originRoll: Double?
    private var targetPitch = 0.0
    private var targetRoll = 0.0
    private var dragging = false
    private var knownUnlocked: Set<String>
    private var pitchSpring = TiltSpring()
    private var rollSpring = TiltSpring()
    private let defaults: UserDefaults
    private let tiltSource = CoreMotionTiltSource()
    private let clock = DisplaySpring()
    private static let skinKey = "arc.selectedSkinID"

    public init(
        profile: MemberProfile = .alexRivera,
        now: Date = .now,
        calendar: Calendar = MemberCalendar.gregorianUTC,
        cardStyle: CardStyle = .baseline,
        isPassPresented: Bool = false,
        defaults: UserDefaults = .standard,
        stats: MemberStats? = nil
    ) {
        self.profile = profile
        self.now = now
        self.calendar = calendar
        self.cardStyle = cardStyle
        self.isPassPresented = isPassPresented
        self.isPickerPresented = false
        self.motion = .rest
        self.reduceMotion = false
        self.motionDemo = false
        self.pressToken = 0
        self.defaults = defaults
        let years = Membership.completedYears(since: profile.memberSince, now: now, calendar: calendar)
        let resolved = stats ?? MemberStats(years: years, purchaseCount: 1, purchaseStreak: 0, launchWins: 0)
        self.stats = resolved
        let unlocked = UnlockEngine.unlockedIDs(in: SkinCatalog.all, stats: resolved)
        self.knownUnlocked = unlocked
        let stored = defaults.string(forKey: Self.skinKey)
        if let stored, unlocked.contains(stored), SkinCatalog.skin(id: stored) != nil {
            self.selectedSkinID = stored
        } else {
            self.selectedSkinID = SkinCatalog.yearStripes
        }
        clock.onTick = { [weak self] dt in
            self?.integrate(dt)
        }
    }

    public var completedYears: Int {
        Membership.completedYears(since: profile.memberSince, now: now, calendar: calendar)
    }

    public var tier: MembershipTier {
        Membership.tier(forCompletedYears: completedYears)
    }

    public var memberSinceYear: Int {
        calendar.component(.year, from: profile.memberSince)
    }

    public var displayName: String {
        "\(profile.firstName) \(profile.lastName)"
    }

    public var memberSinceLine: String {
        MemberSinceFormat.line(from: profile.memberSince, calendar: calendar)
    }

    public var selectedSkin: Skin {
        SkinCatalog.skin(id: selectedSkinID) ?? SkinCatalog.all[0]
    }

    public func selectSkin(id: String) {
        guard let skin = SkinCatalog.skin(id: id), UnlockEngine.isUnlocked(skin, stats: stats) else { return }
        selectedSkinID = id
        defaults.set(id, forKey: Self.skinKey)
    }

    public func replaceStats(_ stats: MemberStats, celebrate: Bool) {
        self.stats = stats
        if celebrate {
            noteUnlocks()
        } else {
            knownUnlocked = UnlockEngine.unlockedIDs(in: SkinCatalog.all, stats: stats)
        }
    }

    public func setYears(_ value: Int) {
        stats.years = max(0, value)
        noteUnlocks()
    }

    public func setPurchaseCount(_ value: Int) {
        stats.purchaseCount = max(0, value)
        noteUnlocks()
    }

    public func setPurchaseStreak(_ value: Int) {
        stats.purchaseStreak = max(0, value)
        noteUnlocks()
    }

    public func setLaunchWins(_ value: Int) {
        stats.launchWins = max(0, value)
        noteUnlocks()
    }

    public func setReduceMotion(_ value: Bool) {
        reduceMotion = value
        if value {
            zeroMotion()
            tiltSource.stop()
        }
    }

    public func startSensors() {
        guard !reduceMotion else { return }
        tiltSource.start { [weak self] pitch, roll in
            self?.ingest(pitch: pitch, roll: roll)
        } onShake: { [weak self] in
            self?.flare()
        }
    }

    public func stopSensors() {
        tiltSource.stop()
        clock.stop()
    }

    public func setPressing(_ pressing: Bool) {
        guard motion.pressing != pressing else { return }
        motion.pressing = pressing
        guard !reduceMotion else { return }
        if pressing {
            pressToken += 1
            motion.flare = 1
        }
        clock.start()
    }

    public func updateDrag(translation: CGSize) {
        dragging = true
        guard !reduceMotion else { return }
        let tilt = TiltMath.drag(translation: translation)
        setTarget(pitch: tilt.pitch, roll: tilt.roll)
    }

    public func endDrag() {
        dragging = false
        guard !reduceMotion else { return }
        setTarget(pitch: sensorPitch, roll: sensorRoll)
    }

    public func flare() {
        guard !reduceMotion else { return }
        motion.flare = 1
        clock.start()
    }

    public func applyDemo(date: Date) {
        guard motionDemo, !reduceMotion else { return }
        clock.stop()
        let t = date.timeIntervalSinceReferenceDate
        motion.roll = sin(t * 0.85) * 0.3
        motion.pitch = sin(t * 0.55) * 0.18
        let pulse = sin(t * 1.2)
        motion.flare = max(0, pulse)
        motion.pressing = pulse > 0.72
    }

    private func ingest(pitch: Double, roll: Double) {
        if originPitch == nil {
            originPitch = pitch
            originRoll = roll
        }
        sensorPitch = TiltMath.clamp(pitch - (originPitch ?? pitch))
        sensorRoll = TiltMath.clamp(roll - (originRoll ?? roll))
        guard !dragging, !reduceMotion, !motionDemo else { return }
        setTarget(pitch: sensorPitch, roll: sensorRoll)
    }

    private func setTarget(pitch: Double, roll: Double) {
        targetPitch = pitch
        targetRoll = roll
        guard !reduceMotion, !motionDemo else { return }
        clock.start()
    }

    private func integrate(_ dt: Double) {
        if reduceMotion || motionDemo {
            clock.stop()
            return
        }
        let response = dragging ? 0.2 : 0.38
        let damping = dragging ? 0.86 : 0.72
        pitchSpring.step(toward: targetPitch, response: response, damping: damping, dt: dt)
        rollSpring.step(toward: targetRoll, response: response, damping: damping, dt: dt)
        motion.pitch = pitchSpring.value
        motion.roll = rollSpring.value
        if !motion.pressing {
            motion.flare = max(0, motion.flare - dt * 1.25)
        }
        let pitchSettled = abs(pitchSpring.value - targetPitch) < 0.002 && abs(pitchSpring.velocity) < 0.012
        let rollSettled = abs(rollSpring.value - targetRoll) < 0.002 && abs(rollSpring.velocity) < 0.012
        if pitchSettled && rollSettled && motion.flare < 0.01 {
            motion.flare = 0
            clock.stop()
        }
    }

    private func zeroMotion() {
        targetPitch = 0
        targetRoll = 0
        pitchSpring = TiltSpring()
        rollSpring = TiltSpring()
        motion = .rest
        clock.stop()
    }

    private func noteUnlocks() {
        let nowUnlocked = UnlockEngine.unlockedIDs(in: SkinCatalog.all, stats: stats)
        let gained = nowUnlocked.subtracting(knownUnlocked)
        knownUnlocked = nowUnlocked
        if let gainedID = SkinCatalog.all.first(where: { gained.contains($0.id) })?.id {
            celebratingSkinID = gainedID
            selectSkin(id: gainedID)
        }
        if !nowUnlocked.contains(selectedSkinID) {
            selectSkin(id: SkinCatalog.yearStripes)
        }
    }
}
