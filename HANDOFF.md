# Handoff

Live link (after Pages is on): https://rai515515.github.io/satis-game/
Spec: docs/SPEC.md. Repo is `Rai515515/satis-game`.

## Done
- M1-M3: all 10 scenes, gestures, hit feel, ragdoll, props, 9 specials (scene 10 runs all).
- M4: Hit Book with 12 secret combos, local save, share/download, sound and less-shake toggles.
- Tests: `tests/run.sh` (also run by GitHub Actions; a failure blocks deploy).

## Next
- M5 polish, smaller download.

## Known problems
- GitHub Pages must be switched on by the owner: Settings > Pages > Source > GitHub Actions.

## Map
- src/tuning.gd: every feel number. data/scenes/*.json: one scene each. data/combos.json: secrets.
- src/: main (world, screens), game (round + gestures), guy (ragdoll), girl, props, specials,
  fx, sfx (sounds in code), ui, widgets, room, models (+ .glb override), save, share.
- assets/models/README.md: how the artist's .glb files plug in.
- New scene: copy a JSON in data/scenes, change id/order/text/props/special. No code.
