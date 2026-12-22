# Handoff — version v1.0

Live link (needs Pages switched on): https://rai515515.github.io/satis-game/
Spec: docs/SPEC.md. Repo: `Rai515515/satis-game` (the spec says "satisfaction-game"; this is the one that was attached).

## Done
- M1-M5: 10 scenes, all gestures, hit feel, ragdoll, 8 props, 9 specials (scene 10 runs all),
  Hit Book (36 hits, 12 secret combos), local save, share/download, sound and less-shake toggles.
- Download about 5.7 MB (gzip) using a slim engine: tools/web_template.zip.
- Tests: `tests/run.sh` (10 scenes, every hit and combo, broken JSON, save). Failure blocks deploy.
- Checked in headless Chrome at 405x720: all screens, 0 console errors.

## Next
- Owner: Settings > Pages > Source > GitHub Actions, then Actions > "Test, build, deploy" > re-run failed jobs.
- Then check the live site's /version.txt equals the latest commit on main.
- Phone test: touch feel, sound, fps.

## Known problems
- Never run on a real phone: fps and sound are unmeasured (headless Chrome with no graphics chip gave ~11 fps, which says nothing about phones).
- Some specials clip through the props and the girl for a moment.
- Godot upgrade means rebuilding tools/web_template.zip (tools/build_engine.sh, needs emsdk).
- The slim engine has no 3D physics, 2D physics or navigation. Artist .glb files with plain meshes,
  textures and animations are fine; ones relying on collision shapes are not.

## Map
- src/tuning.gd: every feel number. data/scenes/*.json: one scene each. data/combos.json: secrets.
- src/: main (world, screens), game (round + gestures), guy (ragdoll), girl, props, specials,
  fx, sfx (sounds in code), ui, widgets, room, models (+ .glb override), save, share.
- assets/models/README.md: how the artist's .glb files plug in.
- New scene: copy a JSON in data/scenes, change id/order/text/props/special. No code.
