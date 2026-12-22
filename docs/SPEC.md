You are the sole coder of "Satisfaction" (working title), a 3D slapstick comedy game for phone browsers. Repo: Rai515515/satisfaction-game (public, attached to this session). I'm on my phone with no laptop and I don't code. Do everything in the cloud, make sensible choices without asking, and use plain words.

WORKING RULES
- GitHub is the only permanent storage. Commit and push after every milestone; never leave finished work only in this machine.
- You may push to main in this repo. No force-push, no deleting history, no touching other repos.
- If the repo already contains a game, stop and tell me.
- First save this whole prompt as docs/SPEC.md. Keep HANDOFF.md updated (done, next, known problems) so a new session can continue cold.
- If you run low on usage, push a working state and update HANDOFF.md before stopping.

TECH
- Godot 4.7 stable, GDScript, Compatibility renderer, web export with threads OFF.
- Install Godot and the matching export templates from official releases. If the download is blocked here, do the build and tests in GitHub Actions instead.
- GitHub Actions: every push to main runs tests, exports the web build and deploys to GitHub Pages. Failed tests must block deployment.
- Try to enable Pages (source: GitHub Actions) through the API. If refused, continue, then give me the exact settings link and the one option to select.
- Portrait 9:16, touch first, mouse also works. Target 30+ fps on a mid-range Android phone.

GAME
First-person view through the girl's eyes, her two hands visible. She appears fully in intros and specials. Both are adults. He does something stupid, she makes him regret it in creative ways.

Each scene:
1. Intro, max 6 s, skippable, speech bubbles.
2. Free hitting, 30 s, no attack menu:
   - Tap him: slap the exact body part
   - Swipe across him: strong hit in that direction
   - Hold 0.5 s and release: charged punch
   - Hold and drag him: grab, swing, fling
   - Hold and drag an object: pick up; flick to throw
   Props: slipper, pillow, frying pan, flower pot, watermelon, chair, newspaper, water bucket. Each has its own weight, sound and reaction.
3. Satisfaction bar 0-100. A repeated hit scores 100%, 50%, 25%. Three different hits within 4 s = combo bonus.
4. Bar full: SPECIAL button, giving a big goofy attack.
5. End card: satisfaction %, stars, hits discovered, funny title, Replay, Next, Share.

HIM
Floppy ragdoll on strong hits, wobble on light ones. Up within 2 s, dizzy, with another stupid line. Faces: smug, shocked, squashed, dizzy, fake_sorry. Indestructible cartoon: no blood, wounds, crying, begging or death.

FEEL (most important)
Every hit: 60-100 ms freeze, camera shake, squash and stretch, impact star, random-pitch sound. Strong hits add slow motion. Keep all values in one tuning file. Generate sounds in code.

SCENES (one JSON file each; reusing existing props and specials must need no new code)
1. Says "calm down" - buffalo smashes through the wall
2. Birthday gift is a used charger - giant slipper
3. Eats her saved last slice - fridge falls on him
4. Replies "k" to her long message - giant K drops from the sky
5. Says "you look tired" - giant hand flicks him into space
6. Spoils the final episode - TV swallows him
7. "5 minutes away", still in bed - bed folds and launches him
8. Washes her white dress with red socks - giant washing machine
9. "My mom makes it better" - giant ladle catapult
10. "You're overreacting" - all specials at once

ART
Build a complete, good-looking chunky cartoon version yourself from simple shapes, with bright colours and warm light. It must look finished, not grey-box. Original characters only.
A 3D artist will add .glb files to assets/models/ later. Load each model by name and use your version if the file is missing:
guy, girl, girl_hands, room_living, wall_break, slipper, pillow, frying_pan, flower_pot, watermelon, watermelon_split, chair, newspaper, water_bucket, buffalo, giant_slipper, giant_hand

ALSO INCLUDE
- "Tap to start" screen (browsers block sound before a touch), loading bar, scene select, local save, sound toggle, reduced-shake toggle
- Hit Book: every hit found, plus 12 hidden combos with hints
- Share: end-card image through the phone's share menu, download as fallback

LIMITS
One ragdoll, max 12 loose physics objects. No ads, accounts, tracking, paid services, downloaded assets, sexual content, slurs, or jokes about looks, religion, caste or community.

MILESTONES (push, deploy and check each before the next)
M1 Scene 1 fully playable with good hit feel. Send me the live link, then continue without waiting.
M2 Scene system and scenes 1-5
M3 Scenes 6-10
M4 Hit Book, save, share, settings
M5 Art polish, speed, smaller download, bug fixes; tag the version in HANDOFF.md as v1.0

CHECK BEFORE SAYING DONE
- Automated run plays all 10 scenes start to end with zero errors.
- Broken scene JSON shows a clear message, not a crash. Save survives reload.
- Open the build in Chrome at phone size, take screenshots of every scene, look at them and fix what looks wrong.
- Confirm the live site serves the latest commit. If you can't reach it, check the deployment result through GitHub and say so.
- Everything is on main, with nothing uncommitted.

FINISH WITH
Live link, what works, what doesn't, download size, and what I must test by hand on a real phone (touch, sound, fps).
