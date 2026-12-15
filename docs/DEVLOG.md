# Dev log

Unofficial concept. Not affiliated with Nike. Newest entries at the top.

## 2026-12-14 — Tilt and the first skins

### Built

Phase 2 motion and the first skin catalog, on one branch, before the locker.

- A shared tilt value from device motion, with drag as the fallback, chased by a spring
- Press squish, a light haptic, and a glare that follows the angle
- Reduce Motion holds the card still
- A skin is data: id, name, rarity, an unlock rule, and a recipe
- The unlock engine reads years, purchases, streak, and launch wins
- A picker with locked and unlocked states, a saved selection, and an unlock sweep
- Five skins: Year Stripes, Cement '88, Mesh '89, Patent '95, and Flame
- Flame's rim is a Metal shader. The snapshot uses a Canvas rim
- Debug steppers under the fold so each rule can be crossed
- Screenshots of each skin and the picker, plus a short tilt clip

### Decisions

The card should feel like a quiet luxury object. One material, one hero moment, system type, and a lot of empty space. No cartoon fire, no extra chrome.

The public repo stays clear of borrowed marks. There is no swoosh, no shoe drawing, no signature print, and no brand or character name on a card. Cement is grain, a court line, and a large '88. Mesh is a grid and the word FLIGHT. Flame is heat along the edge. Palettes and years are generic.

Years are Year Stripes, one stripe per completed year. They are not a bronze-to-holo color chart. Holo foil can be a later skin on this same renderer.

Alex starts with 11 years, so Cement '88 is already open. Mesh needs 4 purchases, Patent '95 needs a launch win, and Flame needs a streak of 3. The steppers change those fake stats.

### Problems

The Metal compiler was not installed. After it was downloaded, the shader built. The first rim was almost invisible on the simulator, and a full-flare render looked cloudy. The rim is narrower now and still readable at rest.

A soft light on the card first read as a gray oval. It is a top wash now.

The first tilt clip was just over the size limit. A shorter take is about 9.6 MB.

### Tests

33 tests, 0 failures, on iPhone 16 Pro / iOS 18.5. That includes the earlier 14, plus unlock rules, stripe count, recipe decoding, five resting skin snapshots, and an image-render check.

The shader does show up in `ImageRenderer`. A Flame card rendered with the shader had a hotter edge than the same card rendered with the Canvas rim. A later share image can include that rim. It will be one frame, not the animation.

Untested: device motion and shake were not tried on a phone. The clip uses a demo driver, not a finger. Reduce Motion was not switched on in the simulator. The haptic was not felt. The unlock sweep was not triggered from the steppers on screen. Frame rate was not measured. Other iOS versions were not compared.

## 2026-12-14 — Phase 3 member pass

### Built

The member pass, ahead of the tilt work.

- Full pass screen: back button, "Member Pass", Alex Rivera, "Member Since May 2015", a large code, original description, two original benefits, and the same tab bar
- The code is generated on device from the fake member id and scaled without smoothing
- Tapping the profile card flips into that screen with a spring. Dragging down or tapping Back flips it away. Reduce Motion crossfades
- While the pass is open, screen brightness goes to maximum and the previous level is restored on the way out
- Alex's join date is 1 May 2015 so the pass line matches the month

### Decisions

The pass is its own screen, not a second face squeezed into the small profile card. The flip is the way in and out. Benefit lines are written for ARC. Nothing was copied from the reference pass, including the code, the name, and the sentences under it.

### Problems

The first snapshot run recorded the image and failed on purpose. The next run matched it. Decoding the generated code in a unit test confirmed the member id round-trips. Brightness was not checked on a device. The simulator often ignores `UIScreen` brightness, which is acceptable for this step.

### Tests

14 tests, 0 failures, on iPhone 16 Pro / iOS 18.5. That includes the earlier 8, plus 3 pass-code tests, 2 "Member Since" view-model tests, and 1 pass snapshot.

Untested: the flip and the reverse drag were not driven in the simulator, Reduce Motion was not switched on, brightness was not measured, and the pass was not opened by a tap for the screenshot. The screenshot used a launch flag that shows the pass immediately. Other iOS versions were not compared. Phase 2 is still unbuilt.

## 2026-12-14 — Phase 1 tests and screenshot

### Built

- Unit tests for completed years, tier bands, and the Alex Rivera view model
- Snapshot test of the baseline card, recorded on the iPhone 16 Pro simulator (iOS 18.5)
- `docs/screenshots/phase1.png` from that simulator after launching the app
- The card keeps a fixed height so the gap sits under it, not inside it
- The mark is a ring with a small dot, so it does not read as a face or a swoosh

### Problems

The first snapshot run failed on purpose: with no image on disk the library records one and asks for a second run. The second run passed.

`SNAPSHOT_TESTING_RECORD=all` did not reach the test process through `xcodebuild`, so a changed layout did not overwrite the old image. Deleting the snapshot and running again recorded the new one.

The card's inner spacer was eating the space meant for the gap above Settings, so the card grew to fill the screen. A fixed card height fixed that. The settings block is padded inside the first screen so the tab bar does not cover the email.

Running tests as `-scheme MemberCardFeature` on the app project fails with "Scheme MemberCardFeature is not currently configured for the test action." The same scheme works from `Packages/MemberCardFeature`.

### Tests

8 tests, 0 failures, on iPhone 16 Pro / iOS 18.5:

- 3 membership tests passed
- 4 view model tests passed
- 1 baseline card snapshot passed

Untested: the redesign placeholder has no snapshot, the full profile screen has no snapshot, other iOS versions were not compared, and the card-style control was not tapped in the simulator (the view model switch is unit tested). Motion, the pass, skins, the locker, and share are not built.

## 2026-12-14 — Phase 1 baseline, first push

### Built

A runnable profile screen so the project can be opened and run before the tests land.

- Xcode app `MemberCard` that embeds the local package `MemberCardFeature`
- Dark profile: messages, Alex Rivera, ARC member card, settings, floating tab bar
- Original arc mark, system sans and system serif
- View model membership math: completed years and bronze / silver / gold / holo
- Debug card-style switch. Redesign is a dashed placeholder, not the later animation work
- Architecture for motion, the pass flip, skins, the locker, and share
- Docs: decisions, roadmap, this log, and a Cursor rule that later changes update the log

### Decisions

See [DECISIONS.md](DECISIONS.md). Short version: follow the SwiftUI / MVVM / package stack, keep Nike marks out of the app, use fake local data, and treat tier foil as skins.

The on-screen brand is ARC. The reference layout was the guide for spacing, type roles, and the pass row. The real name and email in that capture are not in the repo.

Simulator signing is off so the app runs without an Apple development team.

### Problems

The first `xcodebuild` of the iPhone 16 Pro target succeeded with no compile errors. Signing stays off on purpose (ADR 004). Xcode printed a harmless note that App Intents metadata was skipped because the app does not use App Intents.

### Tests

Not run. The test target is not in this commit.

Untested:

- Year and tier boundaries
- View model for Alex Rivera
- Snapshot of the baseline card
- A launched simulator screenshot (`docs/screenshots/phase1.png`)
- The redesign switch was checked only by reading the view code

### Build

Succeeded. `xcodebuild -scheme MemberCard` for the iPhone 16 Pro simulator on iOS 18.5, 14 Dec 2026. The app was not launched for a screenshot in this commit.
