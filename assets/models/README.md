# Models

Drop `<name>.glb` here and the game uses it instead of the built-in shapes. No code change.

Names: guy, girl, girl_hands, room_living, wall_break, slipper, pillow, frying_pan, flower_pot,
watermelon, watermelon_split, chair, newspaper, water_bucket, buffalo, giant_slipper, giant_hand

Units are metres, Y is up, characters face +Z.

- Props: centred on their own middle.
- room_living: floor at Y=0, leave the back wall open between X -1 and +1 at Z -1.6.
- wall_break: a 2 x 2.2 wall piece, origin at bottom centre.
- giant_hand: fingers toward -X, wrist toward +X. giant_slipper: centred, toe toward -Z.
- buffalo: feet at Y=0, head toward +Z.
- guy: separate objects named head, neck, torso, hips, upper_arm_l, upper_arm_r, forearm_l,
  forearm_r, hand_l, hand_r, thigh_l, thigh_r, shin_l, shin_r, foot_l, foot_r.
  Limbs: origin in the middle, long side along Y. Missing names use the built-in part.
  The built-in face is hidden if "head" is supplied, unless it has face_smug, face_shocked,
  face_squashed, face_dizzy, face_fake_sorry children.
- girl: one object, feet at Y=0.
- girl_hands: objects named hand_l and hand_r, origin at the palm, fingers toward -Z.
