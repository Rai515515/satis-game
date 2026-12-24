# The 140 throwable things.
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
	# 11 restaurant
	"menu_card": ["Menu", "ORDER THIS!", 0.45, 0.4, "paper", "7d1f33", ""],
	"soup_bowl": ["Hot soup", "SLURP!", 0.65, 0.9, "splash", "ff8a3d", "hot"],
	"spaghetti": ["Spaghetti", "PASTA LA VISTA!", 0.6, 0.8, "splat", "f6d063", "wear"],
	"candle_stand": ["Candle stand", "SO ROMANTIC!", 0.8, 1.0, "clang", "ffc93c", ""],
	# 12 gym
	"dumbbell": ["Dumbbell", "GAINS!", 0.9, 1.6, "clang", "e5383b", ""],
	"kettlebell": ["Kettlebell", "CLONK!", 0.95, 1.9, "pot", "22b5a5", "ring"],
	"protein_shaker": ["Protein shake", "WHEY!", 0.5, 0.6, "splash", "b98a5e", "splash"],
	"skipping_rope": ["Skipping rope", "THWIP!", 0.45, 0.3, "whoosh", "ff5fa0", ""],
	# 13 road trip
	"road_map": ["Road map", "YOU ARE HERE!", 0.35, 0.2, "paper", "bfe0a5", "stick"],
	"traffic_cone": ["Traffic cone", "NO ENTRY!", 0.6, 0.7, "plastic", "ff7a1a", "wear"],
	"spare_tyre": ["Spare tyre", "FLAT!", 0.9, 1.7, "bounce", "2c2a33", "bounce"],
	"car_horn": ["Car horn", "PAAAAARP!", 0.5, 0.5, "horn", "ffc93c", "scare"],
	# 14 beach
	"camera": ["Camera", "SAY CHEESE!", 0.7, 0.9, "snap", "79c7ff", "scare"],
	"beach_ball": ["Beach ball", "BOING!", 0.4, 0.3, "bounce", "e5383b", "bounce"],
	"sand_bucket": ["Sand bucket", "SANDY!", 0.6, 0.9, "poof", "f0d08c", "cloud"],
	"coconut": ["Coconut", "BONK!", 0.9, 1.3, "wood", "7a4a2a", "ring"],
	# 15 airport
	"suitcase": ["Suitcase", "OVERWEIGHT!", 0.95, 1.9, "thud", "ffb020", ""],
	"neck_pillow": ["Neck pillow", "COMFY!", 0.35, 0.4, "pillow", "7b6cf0", "wear"],
	"passport": ["Passport", "EXPIRED!", 0.35, 0.2, "slap", "1f3f77", "stick"],
	"metal_tray": ["Security tray", "BEEEEP!", 0.75, 1.0, "clang", "aeb8c6", "ring"],
	# 16 supermarket
	"onion_sack": ["8 kg of onions", "TEARS!", 0.95, 1.8, "thud", "b04a78", "sneeze"],
	"milk_carton": ["Milk", "FINALLY!", 0.55, 0.8, "splash", "fffaf0", "splash"],
	"egg_tray": ["Eggs", "CRACK!", 0.6, 0.6, "crunch", "ffd23f", "splash"],
	"shopping_basket": ["Shopping basket", "CHECKOUT!", 0.6, 0.8, "plastic", "e5383b", "wear"],
	# 17 cricket
	"cricket_bat": ["Cricket bat", "FOUR!", 0.9, 1.2, "wood", "e8c48c", ""],
	"cricket_ball": ["Cricket ball", "HOWZAT!", 0.7, 0.7, "thwack", "b3202c", "bounce"],
	"stumps": ["Stumps", "BOWLED!", 0.65, 0.7, "wood", "f0d39a", "shatter"],
	"helmet": ["Helmet", "SAFETY FIRST!", 0.5, 0.8, "plastic", "2459b8", "wear"],
	# 18 wedding
	"flower_garland": ["Garland", "CONGRATS!", 0.35, 0.3, "poof", "ff9a1f", "wear"],
	"laddu": ["Laddu", "MITHAI!", 0.45, 0.5, "splat", "f7a71c", "stick"],
	"dhol": ["Dhol", "DHAM!", 0.85, 1.4, "pot", "b8322f", "ring"],
	"turban": ["Groom's turban", "WRONG GROOM!", 0.35, 0.4, "pillow", "ff4f79", "wear"],
	# 19 office
	"laptop": ["Laptop", "CTRL ALT DEFEAT!", 0.85, 1.2, "keys", "4a7dff", "shatter"],
	"stapler": ["Stapler", "CHOMP!", 0.55, 0.5, "snap", "e5383b", ""],
	"coffee_mug": ["Coffee", "MONDAY!", 0.6, 0.7, "splash", "6a3b20", "splash"],
	"paper_stack": ["Paperwork", "FILED!", 0.6, 0.9, "paper", "fffaf0", "confetti"],
	# 20 fair
	"candy_floss": ["Candy floss", "FLOOF!", 0.3, 0.2, "poof", "ffb9dc", "wear"],
	"teddy": ["Teddy", "CUDDLE!", 0.35, 0.5, "pillow", "b97a45", "bounce"],
	"ring_toss": ["Ring toss", "WINNER!", 0.65, 0.7, "wood", "3f8cff", "confetti"],
	"toy_hammer": ["Squeaky hammer", "SQUEAK!", 0.7, 0.5, "bounce", "e5383b", "ring"],
	# 21 clinic
	"thermometer": ["Thermometer", "37.0! LIAR!", 0.45, 0.3, "glass", "e5383b", "hot"],
	"stethoscope": ["Stethoscope", "BA-DUM!", 0.4, 0.3, "slap", "3a63c9", ""],
	"pill_bottle": ["Vitamins", "RATTLE!", 0.4, 0.3, "plastic", "ff9a3d", "confetti"],
	"hot_water_bag": ["Hot water bag", "GLOOP!", 0.55, 0.8, "splat", "e0475f", "splash"],
	# 22 camp
	"torch": ["Torch", "FOUND YOU!", 0.6, 0.6, "plastic", "ffc93c", "scare"],
	"marshmallow": ["Marshmallow", "STICKY!", 0.35, 0.2, "splat", "fffaf0", "stick"],
	"sleeping_bag": ["Sleeping bag", "FLUMP!", 0.5, 0.9, "pillow", "2f9e6a", ""],
	"mosquito_racket": ["Mosquito racket", "BZZT!", 0.7, 0.5, "snap", "ffdf3d", "scare"],
	# 23 library
	"thick_book": ["Thick book", "CHAPTER ONE!", 0.85, 1.4, "thud", "2f7d5b", ""],
	"globe": ["Globe", "WORLD TOUR!", 0.7, 0.9, "wood", "4a9fe8", "ring"],
	"desk_lamp": ["Desk lamp", "BRIGHT IDEA!", 0.65, 0.8, "clang", "ffd23f", "scare"],
	"hush_sign": ["Hush sign", "SHHH!", 0.55, 0.5, "wood", "e5383b", ""],
	# 24 flat-pack
	"toolbox": ["Toolbox", "CLUNK!", 0.95, 1.9, "clang", "e5383b", ""],
	"spanner": ["Spanner", "TWANG!", 0.7, 0.7, "clang", "aeb8c6", "ring"],
	"paint_roller": ["Paint roller", "SPLOTCH!", 0.45, 0.5, "splat", "ff9ecb", "splash"],
	"instruction_sheet": ["The manual", "READ ME!", 0.35, 0.1, "paper", "fffaf0", "stick"],
	# 25 gaming
	"controller": ["Controller", "PRESS X!", 0.55, 0.5, "plastic", "6a4fe0", ""],
	"headset": ["Headset", "MUTED!", 0.45, 0.4, "plastic", "22d3a5", "wear"],
	"energy_can": ["Energy drink", "BZZZING!", 0.55, 0.5, "splash", "1fd655", "splash"],
	"gaming_mouse": ["Gaming mouse", "DOUBLE CLICK!", 0.45, 0.3, "snap", "3b3450", ""],
	# 26 dog park
	"frisbee": ["Frisbee", "FWIP!", 0.6, 0.4, "whoosh", "ff8a1f", "ring"],
	"dog_bowl": ["Dog bowl", "DINNER!", 0.65, 0.8, "clang", "3f8cff", "confetti"],
	"squeaky_bone": ["Squeaky bone", "SQUEE!", 0.4, 0.4, "bounce", "ffd9e6", "bounce"],
	"tennis_ball": ["Tennis ball", "FETCH!", 0.45, 0.3, "bounce", "d3ee3a", "bounce"],
	# 27 snow
	"snowball": ["Snowball", "PAFF!", 0.5, 0.5, "poof", "f4faff", "cream"],
	"shovel": ["Snow shovel", "DOINNNG!", 0.85, 1.1, "clang", "3f8cff", "ring"],
	"scarf": ["Scarf", "WEAR IT!", 0.3, 0.3, "pillow", "e5383b", "wear"],
	"snowman_head": ["Snowman's head", "BRAIN FREEZE!", 0.75, 1.1, "poof", "f7fbff", "cloud"],
	# 28 gallery
	"paint_tube": ["Paint tube", "SQUIDGE!", 0.45, 0.4, "squirt", "8d3bff", "splash"],
	"paintbrush": ["Paintbrush", "SWISH!", 0.4, 0.3, "slap", "3f8cff", "splash"],
	"gold_frame": ["Gold frame", "PRICELESS!", 0.75, 1.0, "crash", "ffc93c", ""],
	"marble_bust": ["Marble bust", "CLASSIC!", 1.0, 2.0, "crunch", "e9ebf0", "ring"],
	# 29 quiz
	"buzzer": ["Buzzer", "WRONG!", 0.7, 0.9, "horn", "e5383b", "scare"],
	"big_cheque": ["Big cheque", "ZERO RUPEES!", 0.55, 0.5, "paper", "bfeccb", ""],
	"trophy": ["Trophy", "LOSER!", 0.9, 1.4, "clang", "ffc93c", "ring"],
	"cue_cards": ["Cue cards", "NEXT QUESTION!", 0.35, 0.2, "paper", "9fd0ff", "confetti"],
	# 30 court
	"gavel": ["Gavel", "ORDER!", 0.9, 1.1, "wood", "8a4a22", "ring"],
	"law_book": ["Law book", "SECTION 420!", 0.85, 1.4, "thud", "8c1f2f", ""],
	"evidence_bag": ["Evidence", "EXHIBIT A!", 0.5, 0.4, "paper", "cfe6f2", "stick"],
	"judge_wig": ["Judge's wig", "YOUR HONOUR!", 0.3, 0.3, "poof", "ece6dc", "wear"],
}

static func label(kind: String) -> String:
	return KINDS[kind][0]

static func word(kind: String) -> String:
	return KINDS[kind][1]
