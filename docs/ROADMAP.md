# Roadmap

Unofficial concept. Not affiliated with Nike. Build in this order. Do not start a later phase while the earlier one is open.

## Phase 1 — Baseline profile

- [x] Architecture, decisions, roadmap, and dev log
- [x] Thin app plus `MemberCardFeature` package
- [x] Dark profile screen and baseline member card
- [x] Debug switch to a redesign placeholder
- [x] Membership years and tier on the view model
- [ ] XCTest for years and tiers
- [ ] Snapshot test of the baseline card
- [ ] Simulator screenshot at `docs/screenshots/phase1.png`

## Phase 2 — Tilt, foil, squish

- [ ] Core Motion tilt source
- [ ] Drag-gesture tilt for the simulator and as the idle fallback
- [ ] Spring on the tilt angles
- [ ] Holo foil and specular glare from a visual recipe
- [ ] Press squish and a light haptic

## Phase 3 — Pass

- [ ] Tap the pass row to flip the card
- [ ] QR code generated locally from the fake member id
- [ ] Drag down to dismiss

## Phase 4 — Skins

- [ ] Skin model: id, name, rarity, unlock rule, visual recipe
- [ ] Unlock engine from member stats
- [ ] Picker with locked and unlocked states
- [ ] Unlock animation
- [ ] Year tiers are skins (bronze, silver, gold, holo), not a separate color system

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
