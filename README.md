# ARC member card

Unofficial concept. Not affiliated with Nike.

## Purpose

I'm Rafael. I've been a Nike member since 2015. Loyal members should have something to brag about, and a way to show their love for the check. This concept turns the member card into something fun to customize, collect, and share.

I want cards you can actually make yours. Skins you earn: years on the membership, purchases, launch wins, events. Some of those stay rare. When one looks good, you share it.

The app on screen is not Nike's. The mark, the name ARC, and the type are original. System fonts only. The person in the profile is fake: Alex Rivera, a member since 2015. Nothing here talks to a server.

## Run it

You need Xcode 27 and an iPhone 16 Pro simulator (iOS 17 or newer).

1. Open `MemberCard.xcodeproj`.
2. Choose the iPhone 16 Pro simulator.
3. Run the MemberCard scheme.

From the terminal:

```sh
xcodebuild -project MemberCard.xcodeproj -scheme MemberCard -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.5' build
```

If more than one iPhone 16 Pro is installed, add `OS=` so Xcode can tell them apart, or pick the simulator in the Xcode destination menu.

Scroll past Settings for the card-style switch. Baseline is this screen. Redesign is only a placeholder. Tap the member card to open the pass. Drag down, or use Back, to close it.

## Phase 1 status

The profile screen builds and runs. Membership years and tier are covered by unit tests. A snapshot of the baseline card is checked in. The launched profile is [docs/screenshots/phase1.png](docs/screenshots/phase1.png). The member pass is [docs/screenshots/phase3-pass.png](docs/screenshots/phase3-pass.png). See [docs/DEVLOG.md](docs/DEVLOG.md).

## Tests

From `Packages/MemberCardFeature`:

```sh
xcodebuild test -scheme MemberCardFeature -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.5'
```

`OS=18.5` picks one simulator when several iPhone 16 Pro devices are installed. The snapshot was recorded on that simulator. Another iOS version can fail the image compare even when the layout is fine.

## Docs

Every change updates [docs/DEVLOG.md](docs/DEVLOG.md). That includes what changed, why, problems, test results, and what is still untested.

- [ARCHITECTURE.md](ARCHITECTURE.md) — modules, motion, skins, and how later phases animate
- [docs/DECISIONS.md](docs/DECISIONS.md) — why the stack and the boundaries look like this
- [docs/ROADMAP.md](docs/ROADMAP.md) — phases and checkboxes
- [docs/DEVLOG.md](docs/DEVLOG.md) — session notes
