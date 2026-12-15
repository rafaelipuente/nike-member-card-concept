# Architecture

Unofficial concept. Not affiliated with Nike. The baseline profile, the pass, tilt, and the first skins are in the tree. Later phases stay specified here so they fit the same card.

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

`CardStyle.redesign` is the living skin card. The app opens on it. Baseline stays available from the style switch.

## Baseline screen

Dark profile, close to the reference layout:

- Messages row, first name, last name
- Rounded member card: original arc mark, serif "ARC Member" and "Since 2015", pass row with the system QR symbol and an arrow
- A gap, then Settings, email, mobile number
- Floating capsule tab bar. Profile is the selected tab. The other tabs do not navigate.
- Card-style control below the first screen

Colors are sampled from the reference: grouped gray `#1F1F21`, canvas and card `#111111`, a hairline card stroke so the card reads on both. Type is the system sans for chrome and the system serif for the card title. No custom font files.

## Motion

`MotionState` is pitch, roll, press, and a flare amount. Pitch and roll are clamped to about ±0.35 radians.

- Device motion comes from `CMMotionManager`. The first sample is the origin, so holding the phone still does not pin the card at an angle. A hard acceleration sets the flare.
- A drag on the card maps into the same pitch and roll. That is the simulator path, and it also wins while a finger is down.
- A display-link spring chases the target. It is tighter while dragging and softer on release. The card's `rotation3DEffect` reads the spring.
- Press scales the card slightly and fires a light impact. Flame uses the same press, and a shake, to flare.
- Reduce Motion zeros the tilt, freezes the glare, and skips the ambient loops.

The spring stops when it has settled, so an idle card is not rebuilding every frame. Ambient light lives inside the skin, on its own timeline.

## Animation by phase

### Phase 2 — tilt, glare, squish

Built with the first skins. The redesign card tilts from the spring. A soft light follows the angle. Press squish and the light haptic are on that card. Holo foil is a later skin, not a second renderer.

### Phase 3 — flip to the pass

Built ahead of phase 2. Tapping the member card, including the pass row, springs a 3D flip into the full Member Pass screen. The pass shows Alex Rivera, "Member Since May 2015", a QR code, a short original description, and two original benefits. The code is a `CIQRCodeGenerator` image of the fake member id, drawn with nearest-neighbor scaling so the modules stay crisp. Drag down past a threshold, or the Back button, plays the flip in reverse. Reduce Motion crossfades instead. While the pass is visible the screen brightness is set to maximum and the previous value is restored on dismiss. In the simulator that brightness change may do nothing.

### Phase 4 — skins, picker, unlocks

Built. The picker is a bottom sheet. Unlocked skins are materials you can select. Locked skins are blurred and name the missing stat. Choosing one crossfades the card with a short blur and scale. A newly unlocked skin plays a light sweep and a scale, then settles. Reduce Motion skips that sweep. The selection is stored on device.

### Phase 5 — locker

Swipe up on the card. Recent fake purchases fan out like a deck: each tile offset and rotated a little more than the one under it, with a spring. A stat strip shows pairs this year and the streak. Tap a tile and `matchedGeometryEffect` zooms it to a detail page. Tiles are original illustrations drawn in SwiftUI (shapes and flat color). No product photos, no real shoe designs, no logos.

### Phase 6 — share, counter, easter egg, polish

- Share: `ImageRenderer` draws the current card, `ShareLink` presents that image. No upload of our own.
- The "since" year can roll as a digit animation when a skin celebration wants it. The resting card still reads as a year.
- Shake: a hard acceleration can flare Flame today. A later easter egg may add confetti made of original abstract shapes, not shoe silhouettes. A debug control can fire the flare when the sensor is idle.
- Reduce Motion: no tilt, no foil travel, no confetti, no 3D flip, no digit roll. Crossfades and static recipes stay.
- VoiceOver labels already started on the baseline card stay accurate as the card gains a back and a skin name.

## Skins

Skins are data. Years are not a second color system. Membership length is the Year Stripes skin. Bronze, silver, gold, and holo foil are not built. A later Holo Foil skin can use the same renderer.

### Skin

- `id`
- `name`
- `rarity`: common, rare, epic, exclusive
- `unlock`: a rule the engine can evaluate
- `recipe`: palette, pattern, effect, noise scale, sheen

### Unlock rule

A small enum, not a scripting language:

- always
- years at least N
- purchase count at least N
- streak at least N
- launch wins at least N

`UnlockEngine` is a pure function from a rule and `MemberStats` to unlocked or not. The view model asks it. The view does not.

### Member stats

```
years, purchaseCount, purchaseStreak, launchWins
```

Years start from the join date. The other three are fake and editable in the debug panel under the fold, so each rule can be crossed on a simulator.

### First catalog

| Skin | Rarity | Unlocks when | Hero |
| --- | --- | --- | --- |
| Year Stripes | common | always | one soft stripe per completed year |
| Cement '88 | rare | 8 years | concrete grain, a court line, a large '88 |
| Mesh '89 | rare | 4 purchases | a fine mesh, a panel, the word FLIGHT |
| Patent '95 | rare | 1 launch win | gloss, a sheen that follows tilt, an icy edge |
| Flame | epic | a 3-purchase streak | a metal rim of heat; Canvas if the shader is off |

Art is drawn in code. No logos, no shoe shapes, no signature prints, no borrowed character names. Generic materials, palettes, and years are the whole idea. The Flame rim is a Metal stitchable shader on a rounded-rect distance field. Snapshots use the Canvas rim so they do not depend on the GPU. A check with `ImageRenderer` still showed the shader rim, so a later share image can include it.

### Picker

A sheet over the profile. Locked tiles are blurred and say what is missing. The chosen skin is remembered. Crossing a rule plays the unlock once and selects that skin.

## Share

Phase 6. `ImageRenderer` snapshots the card view at screen scale. `ShareLink` hands the image to the system sheet. The prototype still has no account and no backend. Sharing is the system sheet only.

## Testing

- Unit tests on `Membership` and `ProfileViewModel`: year boundaries, each tier edge (2/3, 5/6, 9/10), future join dates, Alex Rivera on 14 Dec 2026 (11 years, holo), and the card-style switch.
- Snapshot test of the baseline card with pointfreeco/swift-snapshot-testing, fixed size, dark traits, scale 3. Recorded on the iPhone 16 Pro simulator and checked in.
- Unlock rules, the year-stripe count, and recipe decoding are unit tests. Snapshots are one resting frame per skin, motion at zero, shader off.
- Tilt, the Flame shader, and the picker are checked in the simulator. There is no pixel test of a moving card.
- The full profile screen and other iOS versions are not snapshotted. Each skin has its own resting snapshot.
- Phase 3 tests the QR payload and pixel size, the "Member Since" line, and a snapshot of the pass. The flip, the drag, Reduce Motion, and the brightness change are not automated.

## Still ahead

The locker, share, and confetti are not built. Tilt, the pass, and the first skins are.
