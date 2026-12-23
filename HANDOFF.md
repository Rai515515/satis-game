# Handoff - version v2.1

Live link: https://rai515515.github.io/satis-game/
Specs: docs/SPEC.md, then docs/SPEC_V2.md. Repo: `Rai515515/satis-game`. Art came from branch `art`, now in main.

## Done
- New guy, girl, hands, 10 rooms, 60 props and 9 specials from the art pack.
- 20 scene moves, 10 twists, 118 Hit Book entries, 27 secret combos, a tune per scene.
- `tests/run.sh` plays all scenes with fake fingers: every prop, move, twist, special, combo, broken JSON, save. Failure blocks deploy.
- Played in Chrome at phone size with touch: no errors. Download about 15.5 MB.

## Next
- Owner's phone test: fps, sound and music levels, touch feel, difficulty of the twists.

## Known problems
- Speed on a real phone is unmeasured.
- The shirt stretches when his arms go high.
- Rebuilding tools/web_template.zip is needed for a Godot upgrade (tools/build_engine.sh). It has no physics engine or navigation.

## Map
- src/tuning.gd: feel and score numbers. data/scenes/*.json: one scene each. data/combos.json: secrets.
- src/guy.gd body, poses, faces, things stuck to him. src/girl.gd her and her hands.
- src/prop_table.gd the props and what each does. src/moves.gd scene buttons. src/twists.gd scene rules. src/specials.gd big attacks.
- src/game.gd round, gestures, hits, score. src/main.gd world and screens. src/sfx.gd plays assets/sounds, src/music.gd plays tunes from the m_* notes.
- Sounds are recordings from two CC0 (public domain) packs: Wyzowl SFX Kit and Kenney. tools/build_sounds.py mixes them; change its list to swap a sound.
- New scene: copy a JSON in data/scenes and reuse existing props, moves, twist and special. No code.
