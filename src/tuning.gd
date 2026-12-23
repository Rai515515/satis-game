# Every "feel" number lives here. Change values, nothing else.
extends RefCounted

# Freeze (seconds) on a hit: light hits get MIN, strong hits get MAX
const FREEZE_MIN := 0.06
const FREEZE_MAX := 0.10
# Slow motion on strong hits
const SLOWMO_SCALE := 0.3
const SLOWMO_TIME := 0.35
const STRONG_HIT := 0.65          # strength (0..1) that counts as strong
# Camera shake
const SHAKE_LIGHT := 0.30
const SHAKE_STRONG := 0.75
const SHAKE_MAX_OFFSET := 0.11    # metres
const SHAKE_DECAY := 2.6          # per second
const REDUCED_SHAKE := 0.15       # multiplier when "less shake" is on
# Squash and stretch
const SQUASH_LIGHT := 0.22
const SQUASH_STRONG := 0.45
# Sound pitch randomness
const PITCH_MIN := 0.95
const PITCH_MAX := 1.06
# Loudness of everything (0 = full, -6 = half)
const SOUND_DB := -3.0
const MUSIC_DB := -15.0

# Gestures
const SWIPE_PIXELS := 40.0        # finger travel (at 720 wide) that makes a swipe
const GRAB_HOLD := 0.22           # hold this long, then drag = grab
const CHARGE_HOLD := 0.5          # hold this long, release = charged punch

# Ragdoll
const GRAVITY := 9.8
const DOWN_TIME := 0.9            # floppy time after a strong hit
const RECOVER_TIME := 0.8         # getting up (DOWN + RECOVER stays under 2 s)
const STAND_SPRING := 300.0       # how fast he snaps into a pose
const STAND_DAMP := 25.0          # lower = more jelly
const BODY_TONE := 70.0           # how much he keeps his shape while flying

# Scene rules
const INTRO_MAX := 4.0
const FIGHT_TIME := 30.0
const COMBO_WINDOW := 4.0
const COMBO_BONUS := 8.0
const REPEAT_SCALE := [1.0, 0.5, 0.25]
const POINTS := {"slap": 7.0, "swipe": 10.0, "punch": 12.0, "fling": 12.0, "throw": 11.0}
const STARS_AT := [30.0, 65.0, 100.0]
const MAX_LOOSE := 12
const BLOCK_AFTER := 3             # same slap this many times in a row: he blocks it
const FURIOUS_TIME := 5.0         # x2 points after he says something even worse
const EVENT_AT := 15.0            # seconds into the round when he does
const MOVE_COOLDOWN := 8.0        # scene buttons recharge
const MOVE_POINTS := 14.0
