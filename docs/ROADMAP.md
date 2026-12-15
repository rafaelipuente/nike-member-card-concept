# Roadmap

Unofficial concept. Not affiliated with Nike. Phase 3 was built before phase 2. Tilt, the pass, and the first skins are in the tree.

## Phase 1 — Baseline profile

- [x] Architecture, decisions, roadmap, and dev log
- [x] Thin app plus `MemberCardFeature` package
- [x] Dark profile screen and baseline member card
- [x] Debug switch to a redesign placeholder
- [x] Membership years and tier on the view model
- [x] XCTest for years and tiers
- [x] Snapshot test of the baseline card
- [x] Simulator screenshot at `docs/screenshots/phase1.png`

## Phase 2 — Tilt, glare, squish

- [x] Core Motion tilt source
- [x] Drag-gesture tilt for the simulator and as the idle fallback
- [x] Spring on the tilt angles
- [x] Specular glare that follows tilt
- [x] Press squish and a light haptic
- [x] Reduce Motion freezes tilt, glare, and ambient loops

Holo foil is a later skin, not this phase.

## Phase 3 — Pass

- [x] Tap the card or the pass row to flip into the full pass
- [x] QR code generated locally from the fake member id
- [x] Drag down or Back dismisses, with the reverse motion
- [x] Reduce Motion uses a crossfade
- [x] Screen brightness rises while the pass is open
- [x] Tests and `docs/screenshots/phase3-pass.png`

## Phase 4 — Skins

- [x] Skin model: id, name, rarity, unlock rule, visual recipe
- [x] Unlock engine from member stats
- [x] Picker with locked and unlocked states
- [x] Unlock animation
- [x] Years are Year Stripes, not a separate foil color system
- [x] First skins: Year Stripes, Cement '88, Mesh '89, Patent '95, Flame
- [x] Screenshots and a short Flame tilt clip

### Later skins

Not built. Same engine, original art only.

- Cosmic Court — an original space-basketball theme with an original alien mascot
- A sport series: basketball, running, soccer, tennis
- OG Retro
- Holo Foil
- Air Bubbles
- Scratch-Off
- Launch W
- City Edition

## Phase 5 — Locker

- [ ] Swipe up to fan recent fake purchases
- [ ] Stat strip: pairs this year, streak
- [ ] Tap a tile for a matched-geometry detail
- [ ] Original illustrated sneaker tiles

## Phase 6 — Share and polish

- [ ] Render the card with `ImageRenderer` and present `ShareLink`
- [ ] Rolling year counter
- [ ] Shake for original shoe-outline confetti
- [ ] Reduce Motion path for tilt, flip, foil, confetti, and unlocks
- [ ] Visual polish

Skin art, marks, and sneaker tiles stay original. No swoosh, no product photos, no brand fonts, no real personal data.
