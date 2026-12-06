## Stats, skill trees, abilities and gear.
## Game data only (no logic). main.gd reads these as DataSkills.NAME.
## Edit numbers and text here; keep the same names so the game still finds them.

const STAT_NAMES := {
	"arm": "Arm Strength",
	"accuracy": "Accuracy",
	"mobility": "Mobility",
	"vision": "Vision",
	"speed": "Speed",
	"power": "Power",
	"break_tackle": "Break Tackle",
	"agility": "Agility",
}

const STAT_DESC := {
	"speed": "Your top running speed. Outrun pursuit and turn the corner.",
	"power": "Yards after contact, less slowdown on hits, and a stronger truck stick.",
	"break_tackle": "Your chance to bounce off a defender who gets to you.",
	"agility": "Sharper cuts, better jukes and spins, and faster move cooldowns.",
	"arm": "How fast your throws fly. Fast balls are harder to break up.",
	"accuracy": "How close your throws land to the target, and fewer picks.",
	"mobility": "Your speed and agility when you scramble out of the pocket.",
	"vision": "Better reads: more of your passes get completed.",
}

# --- Skill tree: 1 skill point per level, unlock perks in order down each branch ---
# --- Skill trees. Every skill has ranks (max), unlocks once its parent (req) has 1+ rank,
#     and branches into new options. row = depth, col = -1 left / 0 middle / 1 right.
const SKILL_TREE := [
	{"id": "elusive", "name": "ELUSIVENESS", "color": "#5fe8ff", "nodes": [
		{"id": "quick_feet", "name": "Quick Feet", "max": 3, "req": "", "row": 0, "col": 0,
			"desc": "Your jukes recharge faster.", "per": "-10% juke cooldown"},
		{"id": "ankle_breaker", "name": "Ankle Breaker", "max": 3, "req": "quick_feet", "row": 1, "col": -1,
			"desc": "Jukes fool defenders more often.", "per": "+4% whiff chance"},
		{"id": "spin_doctor", "name": "Spin Doctor", "max": 3, "req": "quick_feet", "row": 1, "col": 1,
			"desc": "Spins recharge faster and catch defenders from farther away.", "per": "-10% spin cooldown, +0.2 yd reach"},
		{"id": "ghost", "name": "Ghost", "max": 3, "req": "ankle_breaker", "row": 2, "col": -1,
			"desc": "Landing a juke or spin gives you a burst of speed.", "per": "+0.4s speed burst"},
		{"id": "untouchable", "name": "Untouchable", "max": 3, "req": "spin_doctor", "row": 2, "col": 1,
			"desc": "Tacklers slide off you for longer while you spin.", "per": "+0.08s spin protection"},
		{"id": "phantom_step", "name": "PHANTOM STEP", "max": 1, "req": "ghost", "row": 3, "col": 0,
			"desc": "Ultimate: one juke hits every defender within 4 yards, with +25% whiff chance.", "per": "Ultimate"},
	]},
	{"id": "power", "name": "POWER", "color": "#ff7a45", "nodes": [
		{"id": "iron_shoulders", "name": "Iron Shoulders", "max": 3, "req": "", "row": 0, "col": 0,
			"desc": "A bigger timing window for the truck stick.", "per": "+17% truck window"},
		{"id": "bulldozer", "name": "Bulldozer", "max": 3, "req": "iron_shoulders", "row": 1, "col": -1,
			"desc": "Your truck stick lands more often.", "per": "+4% truck success"},
		{"id": "stiff_arm", "name": "Stiff Arm", "max": 3, "req": "iron_shoulders", "row": 1, "col": 1,
			"desc": "Shrug off defenders who get a hand on you.", "per": "+4% break tackle chance"},
		{"id": "battering_ram", "name": "Battering Ram", "max": 3, "req": "bulldozer", "row": 2, "col": -1,
			"desc": "Trucked defenders fly farther and stay down longer.", "per": "+30% knockback, +0.3s down"},
		{"id": "leg_drive", "name": "Leg Drive", "max": 3, "req": "stiff_arm", "row": 2, "col": 1,
			"desc": "Keep churning for extra yards after contact.", "per": "+35% yards after contact"},
		{"id": "earthquake", "name": "EARTHQUAKE", "max": 1, "req": "battering_ram", "row": 3, "col": -1,
			"desc": "Ultimate: trucking a defender blasts everyone within 3 yards.", "per": "Ultimate"},
		{"id": "shockwave", "name": "SHOCKWAVE", "max": 1, "req": "leg_drive", "row": 3, "col": 1,
			"desc": "Unlocks the SHOCKWAVE power (key 6): slam the ground and blast every defender within 4 yards off their feet.", "per": "New power: Shockwave"},
		{"id": "unstoppable", "name": "UNSTOPPABLE", "max": 1, "req": "earthquake", "row": 4, "col": 0,
			"desc": "Capstone: the first tackle attempt of each DRIVE always fails.", "per": "Capstone"},
	]},
	{"id": "mental", "name": "VISION", "color": "#b388ff", "nodes": [
		{"id": "film_study", "name": "Film Study", "max": 5, "req": "", "row": 0, "col": 0,
			"desc": "Earn more XP from every play.", "per": "+5% XP"},
		{"id": "hole_reader", "name": "Hole Reader", "max": 3, "req": "film_study", "row": 1, "col": -1,
			"desc": "Your blockers hold their blocks longer.", "per": "+0.2s block time"},
		{"id": "clutch", "name": "Clutch", "max": 3, "req": "film_study", "row": 1, "col": 1,
			"desc": "You play bigger in the 4th quarter.", "per": "+6% all stats in Q4"},
		{"id": "leader", "name": "LEADER", "max": 1, "req": "hole_reader", "row": 2, "col": -1,
			"desc": "Ultimate: your teammates' simulated drives score more often.", "per": "Ultimate: +15% drive TD chance"},
		{"id": "iron_will", "name": "Iron Will", "max": 3, "req": "clutch", "row": 2, "col": 1,
			"desc": "Shake off hits faster when you break a tackle.", "per": "-25% slowdown after contact"},
	]},
	{"id": "powers", "name": "POWERS", "color": "#c77dff", "nodes": [
		{"id": "blink_range", "name": "Blink Training", "max": 3, "req": "", "row": 0, "col": 0,
			"desc": "Blink takes you farther. At the start it barely moves you.", "per": "+1 yd blink distance"},
		{"id": "blink_charge", "name": "Blink Recharge", "max": 2, "req": "blink_range", "row": 1, "col": -1,
			"desc": "Rank 1: Blink refreshes every drive instead of once a game. Rank 2: +1 Blink per drive.", "per": "faster Blink"},
		{"id": "haste_train", "name": "Haste Training", "max": 3, "req": "blink_range", "row": 1, "col": 1,
			"desc": "Haste lasts longer and goes faster.", "per": "+0.4s Haste, +5% Haste speed"},
		{"id": "blink_master", "name": "BLINK MASTER", "max": 1, "req": "blink_charge", "row": 2, "col": -1,
			"desc": "Blink goes 2 more yards and stuns everyone you blink past.", "per": "Capstone"},
		{"id": "second_wind", "name": "SECOND WIND", "max": 1, "req": "haste_train", "row": 2, "col": 1,
			"desc": "Haste recharges every play instead of once a drive.", "per": "Capstone"},
	]},
]

const QB_SKILL_TREE := [
	{"id": "arm", "name": "ARM", "color": "#ff7a45", "nodes": [
		{"id": "strong_arm", "name": "Strong Arm", "max": 5, "req": "", "row": 0, "col": 0,
			"desc": "Your throws fly faster.", "per": "+5% throw speed"},
		{"id": "deep_shot", "name": "Deep Shot", "max": 3, "req": "strong_arm", "row": 1, "col": -1,
			"desc": "Your receivers run deeper routes.", "per": "+1.5 yds on deep routes"},
		{"id": "frozen_rope", "name": "Frozen Rope", "max": 3, "req": "strong_arm", "row": 1, "col": 1,
			"desc": "Even more zip on every throw.", "per": "+6% throw speed"},
		{"id": "bomb_squad", "name": "BOMB SQUAD", "max": 1, "req": "deep_shot", "row": 2, "col": -1,
			"desc": "Ultimate: deep routes go 4 yds deeper and receivers run 10% faster.", "per": "Ultimate"},
		{"id": "heavens_arrow", "name": "HEAVEN'S ARROW", "max": 1, "req": "bomb_squad", "row": 3, "col": 0,
			"desc": "Capstone: your passes can never be intercepted.", "per": "Capstone"},
	]},
	{"id": "accuracy", "name": "ACCURACY", "color": "#5fe8ff", "nodes": [
		{"id": "touch", "name": "Touch", "max": 5, "req": "", "row": 0, "col": 0,
			"desc": "More of your passes get caught.", "per": "+2% completion"},
		{"id": "placement", "name": "Ball Placement", "max": 3, "req": "touch", "row": 1, "col": -1,
			"desc": "Throws land closer to where you aimed.", "per": "-15% throw error"},
		{"id": "back_shoulder", "name": "Back Shoulder", "max": 3, "req": "touch", "row": 1, "col": 1,
			"desc": "Defenders pick off fewer of your throws.", "per": "-15% interception chance"},
		{"id": "pinpoint", "name": "Pinpoint", "max": 3, "req": "placement", "row": 2, "col": -1,
			"desc": "Perfectly placed balls are caught more often.", "per": "+3% completion"},
		{"id": "pre_snap", "name": "Pre-Snap Reads", "max": 3, "req": "back_shoulder", "row": 2, "col": 1,
			"desc": "Your receivers get open faster.", "per": "+4% receiver speed"},
		{"id": "sniper", "name": "SNIPER", "max": 1, "req": "pinpoint", "row": 3, "col": 0,
			"desc": "Ultimate: every throw is perfectly placed, +15% completion.", "per": "Ultimate"},
	]},
	{"id": "scramble", "name": "SCRAMBLING", "color": "#7dff7d", "nodes": [
		{"id": "escape_artist", "name": "Escape Artist", "max": 3, "req": "", "row": 0, "col": 0,
			"desc": "You run faster when you scramble.", "per": "+7% scramble speed"},
		{"id": "pocket_presence", "name": "Pocket Presence", "max": 3, "req": "escape_artist", "row": 1, "col": -1,
			"desc": "Pass rushers take longer to reach you.", "per": "-7% rusher speed"},
		{"id": "quick_feet", "name": "Quick Feet", "max": 3, "req": "escape_artist", "row": 1, "col": 1,
			"desc": "Your jukes recharge faster.", "per": "-10% juke cooldown"},
		{"id": "unstoppable", "name": "SLIPPERY", "max": 1, "req": "phantom_step", "row": 3, "col": 0,
			"desc": "Capstone: the first tackle or sack attempt each DRIVE always fails.", "per": "Capstone"},
		{"id": "phantom_step", "name": "HOUDINI", "max": 1, "req": "quick_feet", "row": 2, "col": 1,
			"desc": "Ultimate: one juke hits every defender within 4 yards, +25% whiff chance.", "per": "Ultimate"},
	]},
	{"id": "powers", "name": "POWERS", "color": "#c77dff", "nodes": [
		{"id": "blink_range", "name": "Blink Training", "max": 3, "req": "", "row": 0, "col": 0,
			"desc": "Blink takes you farther. At the start it barely moves you.", "per": "+1 yd blink distance"},
		{"id": "blink_charge", "name": "Blink Recharge", "max": 2, "req": "blink_range", "row": 1, "col": -1,
			"desc": "Rank 1: Blink refreshes every drive instead of once a game. Rank 2: +1 Blink per drive.", "per": "faster Blink"},
		{"id": "haste_train", "name": "Haste Training", "max": 3, "req": "blink_range", "row": 1, "col": 1,
			"desc": "Haste lasts longer and goes faster.", "per": "+0.4s Haste, +5% Haste speed"},
		{"id": "blink_master", "name": "BLINK MASTER", "max": 1, "req": "blink_charge", "row": 2, "col": -1,
			"desc": "Blink goes 2 more yards and stuns everyone you blink past.", "per": "Capstone"},
		{"id": "second_wind", "name": "SECOND WIND", "max": 1, "req": "haste_train", "row": 2, "col": 1,
			"desc": "Haste recharges every play instead of once a drive.", "per": "Capstone"},
	]},
]

const ABILITIES := [
	{"id": "blink", "key": KEY_5, "label": "5", "name": "Blink Step", "cost": 30.0},
	{"id": "shock", "key": KEY_6, "label": "6", "name": "Shockwave", "cost": 45.0},
	{"id": "haste", "key": KEY_7, "label": "7", "name": "Haste", "cost": 25.0},
]

# --- Gear shop. Bonuses add to your stats (RB keys and QB keys) ---
const GEAR := [
	{"id": "cleats1", "slot": "Cleats", "name": "Swift Cleats", "rarity": "Common", "price": 80, "bonus": {"speed": 4, "mobility": 4}},
	{"id": "cleats2", "slot": "Cleats", "name": "Cleats of the Gale", "rarity": "Rare", "price": 300, "bonus": {"speed": 10, "agility": 4, "mobility": 10}},
	{"id": "cleats3", "slot": "Cleats", "name": "Hermes Spikes", "rarity": "Legendary", "price": 900, "bonus": {"speed": 20, "agility": 10, "mobility": 20}},
	{"id": "gloves1", "slot": "Gloves", "name": "Grip Gloves", "rarity": "Common", "price": 80, "bonus": {"break_tackle": 4, "accuracy": 4}},
	{"id": "gloves2", "slot": "Gloves", "name": "Troll-Hide Gloves", "rarity": "Rare", "price": 300, "bonus": {"break_tackle": 10, "power": 4, "accuracy": 10}},
	{"id": "gloves3", "slot": "Gloves", "name": "Gauntlets of the Titan", "rarity": "Legendary", "price": 900, "bonus": {"break_tackle": 20, "power": 10, "accuracy": 20}},
	{"id": "pads1", "slot": "Pads", "name": "Iron Pads", "rarity": "Common", "price": 80, "bonus": {"power": 4, "arm": 4}},
	{"id": "pads2", "slot": "Pads", "name": "Dragonscale Pads", "rarity": "Rare", "price": 300, "bonus": {"power": 10, "break_tackle": 4, "arm": 10}},
	{"id": "pads3", "slot": "Pads", "name": "Juggernaut Plate", "rarity": "Legendary", "price": 900, "bonus": {"power": 22, "break_tackle": 8, "arm": 20}},
	{"id": "helm1", "slot": "Helmet", "name": "Visor Helmet", "rarity": "Common", "price": 100, "bonus": {"agility": 4, "vision": 4}},
	{"id": "helm2", "slot": "Helmet", "name": "Owl-Eye Helm", "rarity": "Rare", "price": 350, "bonus": {"agility": 10, "vision": 10}},
	{"id": "helm3", "slot": "Helmet", "name": "Crown of Legends", "rarity": "Legendary", "price": 1000,
		"bonus": {"speed": 6, "power": 6, "break_tackle": 6, "agility": 6, "arm": 6, "accuracy": 6, "mobility": 6, "vision": 6}},
]
