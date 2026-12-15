# Decisions

Unofficial concept. Not affiliated with Nike.

## ADR 001 — SwiftUI, MVVM, and a local package

Status: accepted

The prototype uses Swift and SwiftUI, an observable view model, and a feature package the app target consumes. Tests will be XCTest plus pointfreeco/swift-snapshot-testing. Core Motion is the device-tilt source in a later phase.

That matches the stack described in Nike iOS job postings: SwiftUI, MVVM, modular Swift packages, Core Motion, and snapshot tests. UIKit is reserved for a system API that has no SwiftUI path. Phase 1 does not need it. The pass QR in phase 3 can be a Core Image image inside SwiftUI.

iOS 17 is the minimum so the view model can use `@Observable`.

## ADR 002 — No Nike assets

Status: accepted

The reference profile is a layout and hierarchy guide: dark screen, name rows, a rounded member card, a pass row, settings, a floating tab bar. The mark is an original arc. The on-screen name is ARC. Type is the system sans and the system serif. There is no swoosh, no Nike font file, and no product photography.

The README speaks in the owner's voice about why the concept exists. That story is not a claim that this app is Nike's.

## ADR 003 — Fake local data

Status: accepted

The member is Alex Rivera, a member since 12 March 2015, id `ARC-2015-7K4M`, email `alex.rivera@example.com`, phone `(415) 555-0198`. There is no network, no backend, and no sign-in. Real names, emails, and photos from the reference capture are not in the project.

## ADR 004 — Simulator builds do not sign

Status: accepted

The app is a local prototype. The target sets signing off so it runs in the simulator without an Apple team. This is not an App Store setup.

## ADR 005 — Skins own the foil

Status: accepted

Bronze, silver, gold, and holo are skins unlocked by years. They are not a second theming system next to a skin picker. Phase 2 builds one foil renderer that reads a visual recipe. Phase 4 adds the catalog, the unlock rules, and the picker on that same renderer.

## ADR 006 — Core Motion, with drag when the sensor is idle

Status: accepted

Device attitude drives tilt on a phone. The simulator does not produce a useful attitude, and a drag is also a good desktop demo. Both paths write the same pitch and roll. The card springs toward that value. Phase 1 does not implement this yet.

## ADR 007 — Phase order

Status: accepted

1. Baseline profile and membership math.
2. Tilt, foil, and press squish.
3. Flip to a QR pass.
4. Skins, picker, and unlocks.
5. Locker of fake purchases.
6. Share, rolling year, shake confetti, Reduce Motion, polish.

The card should feel physical before it flips. Skins need the foil renderer from phase 2. The locker is another gesture on the same card. Share exports the card after those layers exist.
