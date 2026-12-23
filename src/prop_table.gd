# The 60 throwable things.
# label, word on hit, strength 0..1, weight, sound, colour of the bits, what it does to him
# Effects: ring, wear, splash, cloud, shatter, confetti, stick, hot, scare, stink, bounce, pop, "" (just hits)
extends RefCounted

const KINDS := {
	# 1 yoga
	"yoga_mat": ["Yoga mat", "FWUMP!", 0.6, 0.9, "pillow", "8d6bff", ""],
	"singing_bowl": ["Singing bowl", "OMMMG!", 0.75, 1.1, "gong", "ffd23f", "ring"],
	"foam_roller": ["Foam roller", "BONK!", 0.6, 0.6, "thud", "22b5a5", "bounce"],
	"stress_ball": ["Stress ball", "SQUISH!", 0.35, 0.3, "bounce", "ffcc33", "bounce"],
	"incense_holder": ["Incense", "COUGH!", 0.4, 0.4, "wood", "e8e8ee", "cloud"],
	"cushion": ["Cushion", "POOF!", 0.35, 0.5, "pillow", "f29b7a", ""],
	# 2 party
	"cake": ["Birthday cake", "SPLAT!", 0.7, 1.0, "splat", "fff0f4", "cream"],
	"party_popper": ["Party popper", "BANG!", 0.5, 0.3, "burst", "ffd23f", "confetti"],
	"gift_box": ["Gift box", "RETURNED!", 0.75, 1.1, "wood", "3f8cff", "confetti"],
	"balloon": ["Balloon", "POP!", 0.2, 0.15, "balloon", "ff4f79", "pop"],
	"pinata_stick": ["Pinata stick", "WHACK!", 0.8, 0.8, "thwack", "ff7aa8", ""],
	"party_hat": ["Party hat", "SURPRISE!", 0.3, 0.2, "paper", "22b5a5", "wear"],
	# 3 kitchen
	"pizza_box": ["Pizza box", "DELIVERED!", 0.55, 0.7, "paper", "ffc94d", ""],
	"rolling_pin": ["Rolling pin", "KLONK!", 0.8, 1.1, "wood", "c98a55", "ring"],
	"ketchup_bottle": ["Ketchup", "SPLURT!", 0.45, 0.5, "squirt", "e0302f", "splash"],
	"dough": ["Dough", "SPLOP!", 0.6, 0.9, "splat", "f3e3c3", "stick"],
	"baguette": ["Baguette", "CRUNCH!", 0.7, 0.6, "crunch", "d29a52", "shatter"],
	"toaster": ["Toaster", "DING!", 0.9, 1.7, "clang", "8fd0d0", ""],
	# 4 chat
	"keyboard": ["Keyboard", "QWERTY!", 0.75, 0.9, "keys", "f2f2f7", "shatter"],
	"emoji_ball": ["Emoji", "LOL!", 0.5, 0.6, "bounce", "ffcc33", "bounce"],
	"giant_phone": ["Giant phone", "CALL ENDED!", 0.9, 1.6, "ring", "3b3450", ""],
	"typing_dots": ["Typing dots", "...", 0.35, 0.4, "bubble", "f2f2f7", "bounce"],
	"blue_tick": ["Blue ticks", "SEEN!", 0.65, 0.6, "ding", "3f9cff", ""],
	"voice_note": ["Voice note", "2:47 LONG!", 0.55, 0.6, "talk", "9fe8b0", "scare"],
	# 5 salon
	"hair_dryer": ["Hair dryer", "WHOOSH!", 0.6, 0.8, "plastic", "ff5fa0", "scare"],
	"lipstick": ["Lipstick", "MWAH!", 0.35, 0.3, "plastic", "d8184f", "splash"],
	"powder_puff": ["Powder puff", "PFFFT!", 0.4, 0.4, "poof", "ffe3ea", "cloud"],
	"face_mask": ["Face mask", "SPLODGE!", 0.5, 0.6, "splat", "7fc96a", "stick"],
	"hairbrush": ["Hairbrush", "THWACK!", 0.7, 0.5, "wood", "b79cff", ""],
	"shampoo": ["Shampoo", "SQUIRT!", 0.5, 0.6, "squirt", "8fe0e0", "splash"],
	# 6 cinema
	"popcorn": ["Popcorn", "CRUNCH!", 0.45, 0.4, "crunch", "fff0b8", "wear"],
	"soda_cup": ["Soda", "FIZZ!", 0.5, 0.6, "splash", "8a4b2c", "splash"],
	"glasses_3d": ["3D glasses", "IN 3D!", 0.35, 0.2, "plastic", "e8484c", "wear"],
	"remote": ["Remote", "CLICK!", 0.5, 0.3, "plastic", "3b3450", ""],
	"film_reel": ["Film reel", "ROLL IT!", 0.8, 1.2, "clang", "b9c0cc", "ring"],
	"clapperboard": ["Clapperboard", "TAKE TWO!", 0.7, 0.7, "wood", "fffaf0", ""],
	# 7 bedroom
	"alarm_clock": ["Alarm clock", "BRRRING!", 0.7, 0.7, "alarm", "ff6b4a", "ring"],
	"blanket": ["Blanket", "FLUMP!", 0.45, 0.7, "pillow", "ff8a3d", ""],
	"pillow": ["Pillow", "POOF!", 0.35, 0.5, "pillow", "fffaf0", ""],
	"water_jug": ["Water jug", "SPLOOSH!", 0.7, 1.1, "splash", "7fd4ff", "splash"],
	"smelly_sock": ["Smelly sock", "PEEEW!", 0.3, 0.2, "slap", "a6d84a", "stink"],
	"megaphone": ["Megaphone", "WAKE UP!", 0.7, 0.8, "horn", "e8484c", "scare"],
	# 8 laundry
	"wet_towel": ["Wet towel", "THWIP!", 0.7, 0.8, "slap", "7fd4ff", "splash"],
	"clothes_peg": ["Clothes peg", "SNAP!", 0.35, 0.15, "snap", "ffcc33", "stick"],
	"detergent": ["Detergent", "BUBBLES!", 0.65, 0.9, "squirt", "bfe8ff", "cloud"],
	"laundry_basket": ["Laundry basket", "SLAM DUNK!", 0.6, 0.9, "plastic", "fffaf0", "wear"],
	"hanger": ["Hanger", "TWANG!", 0.5, 0.3, "clang", "b9c0cc", ""],
	"dye_bucket": ["Dye bucket", "SPLASH!", 0.75, 1.2, "splash", "b04fd8", "splash"],
	# 9 indian kitchen
	"belan": ["Belan", "THADAAK!", 0.85, 0.9, "wood", "d29a52", "ring"],
	"kadhai_lid": ["Kadhai lid", "TANNN!", 0.75, 1.0, "pot", "c9d3e3", "ring"],
	"roti": ["Hot roti", "FLAP!", 0.4, 0.3, "slap", "f0cf94", "stick"],
	"masala_box": ["Masala box", "ACHOO!", 0.6, 0.8, "poof", "f29b38", "sneeze"],
	"pressure_cooker": ["Pressure cooker", "SEETI!", 0.95, 1.9, "pot", "c9d3e3", "ring"],
	"chilli": ["Chilli", "SPICY!", 0.35, 0.15, "slap", "e0302f", "hot"],
	# 10 finale
	"pan_armour": ["His own armour", "KARMA!", 0.95, 1.6, "pot", "8b8f99", "ring"],
	"slipper": ["Slipper", "THWAP!", 0.55, 0.4, "slap", "3f8cff", ""],
	"frying_pan": ["Frying pan", "BONG!", 0.9, 1.6, "pot", "6a6f80", "ring"],
	"watermelon": ["Watermelon", "SPLAT!", 0.8, 1.4, "splat", "ff5566", "melon"],
	"chair": ["Chair", "CRASH!", 1.0, 2.0, "crash", "fffaf0", ""],
	"water_bucket": ["Water bucket", "SPLOOSH!", 0.7, 1.3, "splash", "7fd4ff", "splash"],
}

static func label(kind: String) -> String:
	return KINDS[kind][0]

static func word(kind: String) -> String:
	return KINDS[kind][1]
