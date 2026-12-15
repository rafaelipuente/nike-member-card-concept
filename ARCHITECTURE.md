# Architecture

Unofficial concept. Not affiliated with Nike. Phase 1 builds the baseline profile only. Later phases are specified here so the baseline does not paint us into a corner.

## Modules

```
MemberCard.xcodeproj          thin app target
App/MemberCardApp.swift       window, one view model, one screen
Packages/MemberCardFeature    local Swift package (iOS 17+)
```

The app target stays thin. Screens, the view model, membership math, and later motion, skins, the locker, and share all live in `MemberCardFeature`. One package is enough until a boundary is actually heavy. Future folders, not created yet:

- `Motion/` — tilt sources and the spring
- `Skins/` — skin model, recipes, unlock engine, picker
- `Pass/` — flip and the generated code
- `Locker/` — purchase deck and detail
- `Share/` — image render and the system share sheet

Views never compute years, tiers, or unlocks. That stays on the view model or on a pure function the view model calls.

## View and view model

`ProfileViewModel` is an `@Observable` object on the main actor.

- `MemberProfile` — fake member: Alex Rivera, join date, email, phone, member id
- `Membership` — completed years and tier
- `CardStyle` — `.baseline` or `.redesign`
- `ProfileScreen` — reads the view model and switches the card

Years are whole calendar years from the join date to an injected `now`, in a Gregorian UTC calendar so tests do not depend on the machine zone. A future join date is zero years. Tier from those years:

| Years | Tier |
| --- | --- |
| under 3 | bronze |
| 3–5 | silver |
| 6–9 | gold |
| 10 or more | holo |

The baseline card shows "Since 2015", matching the reference layout. The year count and tier are already on the view model. They show in the prototype section under the fold, and they drive skins later. The baseline card does not show them as foil.

`CardStyle.redesign` shows a dashed placeholder of the same size. Tilt, foil, flip, skins, and the locker are not implemented.

## Baseline screen

Dark profile, close to the reference layout:

- Messages row, first name, last name
- Rounded member card: original arc mark, serif "ARC Member" and "Since 2015", pass row with the system QR symbol and an arrow
- A gap, then Settings, email, mobile number
- Floating capsule tab bar. Profile is the selected tab. The other tabs do not navigate.
- Card-style control below the first screen

Colors are sampled from the reference: grouped gray `#1F1F21`, canvas and card `#111111`, a hairline card stroke so the card reads on both. Type is the system sans for chrome and the system serif for the card title. No custom font files.

## Motion plan

One tilt value feeds every effect that cares about angle: foil, glare, and the press response.

```
protocol TiltSource {
    var pitch: Double { get }  // clamped, about ±0.35 rad
    var roll: Double { get }
}
```

- `CoreMotionTiltSource` — `CMMotionManager` device motion, a modest update interval, pitch and roll from attitude. Started with the screen, stopped on disappear.
- `DragTiltSource` — drag translation mapped into the same pitch and roll. This is the simulator path. Core Motion in the simulator does not give a useful attitude, so the drag is the fallback everywhere the sensor is idle, not only in the simulator.

The view model holds the tilt. A spring (`response` about 0.35, damping about 0.7, or an equivalent small spring integrator) eases the angles toward the sensor or back to rest on release. The card's `rotation3DEffect` reads that spring, not the raw sample, so it does not jitter.

Press squish is a separate `scaleEffect` on press, with a short spring and a light impact haptic (`sensoryFeedback` or `UIImpactFeedbackGenerator`). Reduce Motion, added in phase 6, skips tilt, squish, and glare travel.

Phase 1 does not link Core Motion and does not install the protocol. Phase 2 adds both sources behind the protocol so the card view stays the same.

## Animation by phase

### Phase 2 — tilt, foil, squish

The card rotates in 3D from the spring tilt. Foil is a holographic sheen: layered gradients plus a specular highlight whose center follows tilt. Prefer a SwiftUI `colorEffect` shader for the interference bands, with a gradient stack if the shader is a poor fit. The visual inputs are a `VisualRecipe` (below), even while only the holo recipe exists, so phase 4 adds data instead of a second renderer. Press scales the card down slightly and fires a haptic.

### Phase 3 — flip to the pass

Built ahead of phase 2. Tapping the member card, including the pass row, springs a 3D flip into the full Member Pass screen. The pass shows Alex Rivera, "Member Since May 2015", a QR code, a short original description, and two original benefits. The code is a `CIQRCodeGenerator` image of the fake member id, drawn with nearest-neighbor scaling so the modules stay crisp. Drag down past a threshold, or the Back button, plays the flip in reverse. Reduce Motion crossfades instead. While the pass is visible the screen brightness is set to maximum and the previous value is restored on dismiss. In the simulator that brightness change may do nothing.

### Phase 4 — skins, picker, unlocks

See Skins. The picker presents locked and unlocked skins. Selecting an unlocked skin swaps the recipe on the card. A newly unlocked skin plays a short sheen sweep and scale. Reduce Motion fades it in.

### Phase 5 — locker

Swipe up on the card. Recent fake purchases fan out like a deck: each tile offset and rotated a little more than the one under it, with a spring. A stat strip shows pairs this year and the streak. Tap a tile and `matchedGeometryEffect` zooms it to a detail page. Tiles are original illustrations drawn in SwiftUI (shapes and flat color). No product photos, no real shoe designs, no logos.

### Phase 6 — share, counter, easter egg, polish

- Share: `ImageRenderer` draws the current card, `ShareLink` presents that image. No upload of our own.
- The "since" year can roll as a digit animation when a skin celebration wants it. The resting card still reads as a year.
- Shake: Core Motion user acceleration over a threshold drops confetti made of original shoe-outline shapes. The same drag/simulator note applies; a debug button can fire it when the sensor is idle.
- Reduce Motion: no tilt, no foil travel, no confetti, no 3D flip, no digit roll. Crossfades and static recipes stay.
- VoiceOver labels already started on the baseline card stay accurate as the card gains a back and a skin name.

## Skins

Skins replace a separate "tier foil colors" idea. Bronze, silver, gold, and holo are skins whose rule is membership years. Phase 2's foil is the holo recipe running on the tilt renderer. Phase 4 fills in the catalog and the picker.

### Skin

- `id`
- `name`
- `rarity`: common, rare, epic, exclusive
- `unlock`: a rule the engine can evaluate
- `recipe`: how the card is drawn

### Unlock rule

A small enum, not a scripting language:

- always
- years at least N
- purchase count at least N
- streak at least N
- launch wins at least N
- event flag (a fake id, such as a launch weekend)

### Visual recipe

Plain data the renderer already understands after phase 2:

- base gradient stops
- foil tint and intensity
- shader parameters (noise scale, band angle, sheen)
- pattern: none, grid, speck, or arc

No bitmaps of real products. Patterns are drawn.

### Member stats

```
years, purchaseCount, streak, launchWins, eventFlags
```

Phase 1 only has years, from the join date. Later phases add fake orders and fake events locally. The unlock engine is a pure function from stats to the set of unlocked skin ids. The view model asks it. The view does not.

### Picker

A grid on the card flow. Unlocked skins are selectable. Locked skins are dimmed, show a lock, and a short line of what is missing ("10 years", "a launch win"). When stats cross a rule, that skin plays the unlock animation once.

### Example catalog

These are the intended first skins, not built yet:

| Skin | Rarity | Unlocks when |
| --- | --- | --- |
| Plain | common | always (the baseline look) |
| Silver foil | rare | 3 years |
| Gold foil | epic | 6 years |
| Holo | exclusive | 10 years |
| Streak | rare | 4-week streak |
| Rotation | epic | 12 purchases |
| Launch night | exclusive | 1 launch win |

All of that art is original.

## Share

Phase 6. `ImageRenderer` snapshots the card view at screen scale. `ShareLink` hands the image to the system sheet. The prototype still has no account and no backend. Sharing is the system sheet only.

## Testing

- Unit tests on `Membership` and `ProfileViewModel`: year boundaries, each tier edge (2/3, 5/6, 9/10), future join dates, Alex Rivera on 14 Dec 2026 (11 years, holo), and the card-style switch.
- Snapshot test of the baseline card with pointfreeco/swift-snapshot-testing, fixed size, dark traits, scale 3. Recorded on the iPhone 16 Pro simulator and checked in.
- Phase 4 adds unit tests for the unlock engine with injected stats. No clocks, no motion.
- Snapshots stay on resting, motion-free frames. Shader and tilt behavior are checked in the simulator with the drag fallback, not with a pixel-perfect motion test.
- Phase 1 includes the membership and view-model tests, plus the resting baseline-card snapshot. The full profile screen, the redesign placeholder, and other iOS versions are not snapshotted.
- Phase 3 tests the QR payload and pixel size, the "Member Since" line, and a snapshot of the pass. The flip, the drag, Reduce Motion, and the brightness change are not automated.

## Explicitly out of phase 1

Core Motion, shaders, flip, QR image, skins, locker, share, confetti, and Reduce Motion behavior. The debug toggle only swaps in the placeholder card.
