# Satisfaction art manifest

Generated 2026-12-23 from a re-import of every file. Units metres, Y up, characters face +Z, `_l` = negative X.

Total size: 2.17 MB (3 files). Budget: 12 MB for everything.

| File | Size | Triangles | Objects | Texture | Bones | Shape keys | Animations |
|---|---|---|---|---|---|---|---|
| girl.glb | 935 KB | 11432 | girl | 1024x1024 | 19 | angry, furious, happy, evil_smile, disgusted, blink, mouth_open | eye_twitch, idle, point, roll_sleeves, talk, victory |
| girl_hands.glb | 188 KB | 4700 | hand_l, hand_r | 512x512 | 0 | - | - |
| guy.glb | 1000 KB | 11092 | guy | 1024x1024 | 18 | smug, shocked, squashed, dizzy, fake_sorry, pain_funny, scared, proud, asleep, blink, mouth_open, cheeks_puffed | - |

## Characters

**guy.glb**: one continuous skinned mesh (body, hair and face in one object, one material, one 1024 texture with soft shading painted in).
Skeleton joints are exactly the positions in the brief (Godot space, metres):

| Bone | Joint |
|---|---|
| hips | (0, 0.92, 0) |
| chest | (0, 1.28, 0) |
| neck | (0, 1.46, 0) |
| head | (0, 1.69, 0) |
| upper_arm_l / _r | (∓0.24, 1.38, 0) |
| forearm_l / _r | (∓0.37, 1.11, 0) |
| hand_l / _r | (∓0.41, 0.84, 0.02) |
| thigh_l / _r | (∓0.13, 0.89, 0) |
| shin_l / _r | (∓0.15, 0.50, 0.01) |
| foot_l / _r | (∓0.16, 0.08, 0.02) |

Extra bones: hair_front, hair_top (hair only). No other extras.
Weights: each vertex follows at most 3 bones; arms, legs, torso and head are kept apart, so nothing tears or drags in the
8 extreme test poses (arms up, arms forward, T-pose, full elbow bend, deep squat, high kick, twist + bend, neck extreme).

Shape keys are whole expressions (0 = neutral face, 1 = full expression). `blink`, `mouth_open` and `cheeks_puffed`
only change their own part, so they can be mixed on top of any expression. `squashed` and `shocked` also squash/stretch the head.

**girl.glb**: same build. The brief gives no joint list for her, so she uses the same bone names on a smaller frame:
hips (0, 0.87, 0), chest (0, 1.21, 0), neck (0, 1.385, 0), head (0, 1.6, 0), upper_arm (∓0.225, 1.31, 0),
forearm (∓0.34, 1.05, 0), hand (∓0.38, 0.80, 0.02), thigh (∓0.12, 0.84, 0), shin (∓0.14, 0.47, 0.01), foot (∓0.15, 0.08, 0.02).
Extra bones: ponytail_1, ponytail_2, ponytail_3. Animations at 24 fps, feet at Y=0 (victory jumps up and lands);
they also drive her face shape keys (talk moves mouth_open, eye_twitch pulses furious and blink).

**girl_hands.glb**: objects hand_l and hand_r, origin at the palm, fingers toward -Z, palm down, hoodie sleeve to the elbow.
Static meshes (the brief lists no animations for them). One 512 texture.

## Note for the game code
`assets/models/README.md` and the current loader still expect the old guy made of separate parts (head, torso, upper_arm_l ...).
The new guy.glb is one skinned mesh with the skeleton above, as brief v2 asks, so the loader needs a small change to use it
(drive the bones instead of moving separate objects, and set the face with shape keys instead of face_* children).
This art branch does not touch any code.
