# Dev log

Unofficial concept. Not affiliated with Nike. Newest entries at the top.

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
