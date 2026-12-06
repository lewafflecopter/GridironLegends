## Teammates, starting roster, depth chart groups and recruits.
## Game data only (no logic). main.gd reads these as DataRoster.NAME.
## Edit numbers and text here; keep the same names so the game still finds them.

# --- Your teammates (you meet them in town and can upgrade them) ---
const TEAMMATES := [
	{"id": "coach", "name": "Coach Marla Stone", "pos": "Head Coach", "num": -1, "spot": Vector2(-3.5, -6.0),
		"lines": [
			"Every great player started slow. The difference is what you do between Sundays.",
			"Your line is only as good as the gold you put into it. Talk to them.",
			"Read the blocks. Stay behind your big men, then hit the hole.",
			"Juke the fast ones, truck the small ones, spin out of the grabbers.",
		]},
	{"id": "tomas", "name": "Big Tomas", "pos": "Center", "num": 55, "spot": Vector2(5.5, -3.0),
		"lines": [
			"I snap the ball, then I go find the middle linebacker. He hates me.",
			"Upgrade me and I'll get to that linebacker faster and hold him longer.",
			"My grandma makes the best stew in Hearthfield. Don't tell the cook.",
		]},
	{"id": "ox", "name": "Ox Okafor", "pos": "Left Tackle", "num": 72, "spot": Vector2(-8.0, 2.0),
		"lines": [
			"Nobody gets around the left edge. Nobody.",
			"I've been blocking since I could walk. Before that I just sat on people.",
			"Invest in me and those edge rushers will be eating grass.",
		]},
	{"id": "moose", "name": "Moose Lindqvist", "pos": "Left Guard", "num": 66, "spot": Vector2(-6.5, 7.5),
		"lines": [
			"Run behind me and you'll find a hole big enough to drive a wagon through.",
			"I lift the blacksmith's anvil every morning. Some days it lifts me.",
			"A little gold for the training hall and I'll hold my block all day.",
		]},
	{"id": "hammer", "name": "Hammer Reyes", "pos": "Right Guard", "num": 63, "spot": Vector2(7.5, 7.0),
		"lines": [
			"They call me Hammer because I hit things. Mostly defensive tackles.",
			"You get the glory, I get the bruises. That's the deal.",
			"Upgrade me and I'll stop giving up so much ground.",
		]},
	{"id": "tiny", "name": "Tiny Brooks", "pos": "Right Tackle", "num": 69, "spot": Vector2(9.0, 1.0),
		"lines": [
			"I'm not tiny. It's a joke. Everyone laughs. I don't.",
			"Right side's locked down. Mostly. Sometimes.",
			"Train me up and that right side becomes a wall.",
		]},
	{"id": "duke", "name": "Duke Calloway", "pos": "Fullback", "num": 44, "spot": Vector2(2.0, 9.5),
		"lines": [
			"I lead, you follow. I'll find you a linebacker to hit.",
			"Stay on my hip until I make contact, then cut off my block.",
			"More training means I hold that linebacker longer. You'll feel it.",
		]},
]

# Full roster (you are "you"). Starters are set in the Team screen (M).
const BASE_ROSTER := [
	{"id": "ace", "name": "Ace Maddox", "pos": "QB", "num": 7, "lv": 1},
	{"id": "marcus", "name": "Marcus Hale", "pos": "QB", "num": 10, "lv": 2},
	{"id": "rocket", "name": "Rocket Ruiz", "pos": "RB", "num": 28, "lv": 1},
	{"id": "duke", "name": "Duke Calloway", "pos": "FB", "num": 44, "lv": 1},
	{"id": "bo", "name": "Bo Whitfield", "pos": "FB", "num": 38, "lv": 2},
	{"id": "ox", "name": "Ox Okafor", "pos": "OL", "num": 72, "lv": 1},
	{"id": "moose", "name": "Moose Lindqvist", "pos": "OL", "num": 66, "lv": 1},
	{"id": "tomas", "name": "Big Tomas", "pos": "OL", "num": 55, "lv": 1},
	{"id": "hammer", "name": "Hammer Reyes", "pos": "OL", "num": 63, "lv": 1},
	{"id": "tiny", "name": "Tiny Brooks", "pos": "OL", "num": 69, "lv": 1},
	{"id": "rook", "name": "Rook Patel", "pos": "OL", "num": 61, "lv": 2},
	{"id": "gus", "name": "Gus Ferreira", "pos": "OL", "num": 77, "lv": 1},
	{"id": "jet", "name": "Jet Okonkwo", "pos": "WR", "num": 11, "lv": 1},
	{"id": "slim", "name": "Slim Carter", "pos": "WR", "num": 84, "lv": 1},
	{"id": "zip", "name": "Zip Dumont", "pos": "WR", "num": 17, "lv": 2},
	{"id": "brick", "name": "Brick Halvorsen", "pos": "TE", "num": 88, "lv": 1},
	{"id": "hank", "name": "Hank Moreau", "pos": "TE", "num": 81, "lv": 2},
]

const DEPTH_GROUPS := [
	{"label": "QB", "name": "Quarterbacks", "pos": "QB", "slots": ["QB"]},
	{"label": "HB", "name": "Halfbacks", "pos": "RB", "slots": ["RB"]},
	{"label": "FB", "name": "Fullbacks", "pos": "FB", "slots": ["FB"]},
	{"label": "WR", "name": "Wide Receivers", "pos": "WR", "slots": ["WR1", "WR2"]},
	{"label": "TE", "name": "Tight Ends", "pos": "TE", "slots": ["TE"]},
	{"label": "OL", "name": "Offensive Line", "pos": "OL", "slots": ["LT", "LG", "C", "RG", "RT"]},
]

# Recruiting quests: hit the goal, then sign the player with the Scout in town
const RECRUITS := [
	{"id": "blaze", "name": "Blaze Montoya", "pos": "WR", "num": 1, "lv": 4, "type": "game_yards", "target": 100,
		"goal": "Gain 100+ yards in a single game"},
	{"id": "thor", "name": "Thor Bjornsson", "pos": "OL", "num": 70, "lv": 4, "type": "broken", "target": 10,
		"goal": "Break 10 tackles (career)"},
	{"id": "deacon", "name": "Deacon Price", "pos": "TE", "num": 85, "lv": 4, "type": "wins", "target": 3,
		"goal": "Win 3 games"},
	{"id": "kai", "name": "Kai 'Lightning' Nakamura", "pos": "RB", "num": 26, "lv": 5, "type": "tds", "target": 5,
		"goal": "Score 5 touchdowns (career)"},
	{"id": "mountain", "name": "Mountain Mbeki", "pos": "FB", "num": 45, "lv": 5, "type": "level", "target": 8,
		"goal": "Reach level 8"},
	{"id": "silk", "name": "Silk Delgado", "pos": "WR", "num": 13, "lv": 6, "type": "wins", "target": 6,
		"goal": "Win 6 games"},
]
