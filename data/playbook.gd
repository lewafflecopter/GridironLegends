## Plays, routes, defensive looks, drills, challenges and game moments.
## Game data only (no logic). main.gd reads these as DataPlaybook.NAME.
## Edit numbers and text here; keep the same names so the game still finds them.

# Pass routes: list of (downfield, toward-the-middle) offsets from the receiver's start
const ROUTES := {
	"go": [Vector2(26, 0)],
	"slant": [Vector2(3, 0), Vector2(15, 10)],
	"out": [Vector2(8, 0), Vector2(8, -10)],
	"post": [Vector2(10, 0), Vector2(28, 9)],
	"curl": [Vector2(11, 0), Vector2(9, 0.5)],
	"comeback": [Vector2(14, 0), Vector2(11, -3)],
	"corner": [Vector2(10, 0), Vector2(24, -9)],
	"seam": [Vector2(22, 0)],
	"drag": [Vector2(4, 0), Vector2(5, 20)],
	"flat": [Vector2(1, -8), Vector2(4, -14)],
	"wheel": [Vector2(1, -7), Vector2(20, -9)],
	"check": [Vector2(5, 0)],
}

const RB_BOOK := [
	{"name": "BLAST", "call": "DIVE", "side": 1.0},
	{"name": "TOSS RIGHT", "call": "SWEEP", "side": 1.0},
	{"name": "TOSS LEFT", "call": "SWEEP", "side": -1.0},
	{"name": "SLY LEFT", "call": "COUNTER", "side": 1.0},
	{"name": "SLY RIGHT", "call": "COUNTER", "side": -1.0},
	{"name": "DELAY", "call": "DRAW", "side": 1.0},
]

const QB_BOOK := [
	{"name": "QUAKE", "call": "DEEP SHOT", "routes": {"WR1": "go", "WR2": "post", "RB": "wheel", "TE": "seam"}},
	{"name": "ROLL UP", "call": "QUICK", "routes": {"WR1": "out", "WR2": "curl", "RB": "flat", "TE": "drag"}},
	{"name": "SWEETNESS", "call": "QUICK", "routes": {"WR1": "slant", "WR2": "slant", "RB": "check", "TE": "curl"}},
	{"name": "ZOOTIE", "call": "PLAY ACTION", "routes": {"WR1": "comeback", "WR2": "post", "RB": "flat", "TE": "seam"}},
	{"name": "CORNERS", "call": "DEEP SHOT", "routes": {"WR1": "corner", "WR2": "corner", "RB": "check", "TE": "drag"}},
	{"name": "BUBBLE", "call": "SCREEN", "routes": {"WR1": "curl", "WR2": "curl", "RB": "screen", "TE": "out"}},
]

const RB_PLAYS := [
	{"id": "DIVE", "desc": "inside run between the guards"},
	{"id": "SWEEP", "desc": "pitch outside, follow your blockers to the edge"},
	{"id": "COUNTER", "desc": "the line fakes right, you cut back LEFT"},
	{"id": "DRAW", "desc": "fake a pass, then hit the hole the rushers left"},
]

const QB_PLAYS := [
	{"id": "QUICK", "desc": "slants, curls and flats: ball out fast"},
	{"id": "DEEP SHOT", "desc": "go routes and posts, extra protection"},
	{"id": "PLAY ACTION", "desc": "fake the handoff, linebackers bite"},
	{"id": "SCREEN", "desc": "let them rush, dump it to the RB (3) with blockers"},
]

const RB_LOOKS := {
	"BASE 3-1": {"tell": "Balanced front. No tricks.", "good": [], "bad": []},
	"STACKED BOX": {"tell": "The safety is creeping down: 5 in the box!", "good": ["SWEEP"], "bad": ["DIVE", "DRAW"]},
	"BLITZ": {"tell": "The linebacker walked up to the line: he's coming!", "good": ["DRAW", "COUNTER"], "bad": ["DIVE"]},
	"LIGHT BOX": {"tell": "Linebacker split out wide, safety deep. The middle is soft.", "good": ["DIVE", "DRAW"], "bad": ["SWEEP"]},
	"SPY": {"tell": "Their linebacker is mirroring you: a spy.", "good": ["SWEEP", "DIVE"], "bad": ["COUNTER", "DRAW"]},
}

const QB_LOOKS := {
	"MAN": {"tell": "Corners pressed up, one-on-one everywhere.", "good": ["DEEP SHOT", "PLAY ACTION"], "bad": ["SCREEN"]},
	"ZONE": {"tell": "Corners bailing deep: zone coverage. Find the soft spots.", "good": ["PLAY ACTION", "QUICK"], "bad": ["DEEP SHOT", "SCREEN"]},
	"BLITZ": {"tell": "Linebacker showing blitz! Your RB will be open early.", "good": ["QUICK", "SCREEN"], "bad": ["DEEP SHOT", "PLAY ACTION"]},
	"PREVENT": {"tell": "The safety is WAY back. They're giving you everything short.", "good": ["QUICK", "SCREEN"], "bad": ["DEEP SHOT"]},
}

const DRILLS := {
	"dash": {"name": "40-Yard Dash", "desc": "Run 40 yards as fast as you can. Speed is everything."},
	"gauntlet": {"name": "Gauntlet", "desc": "Six defenders, 45 yards. Spin and blink past them. 3 hits and you're out."},
	"smash": {"name": "Dummy Smash", "desc": "8 tackling dummies, 12 seconds. TRUCK ([) them flat for points."},
	"tutorial": {"name": "Training Camp Tutorial", "desc": "Learn the moves."},
	"toss": {"name": "Target Toss", "desc": "Three moving hoops at 10, 20 and 32 yards. 10 balls. Press 1-3 to throw."},
}

# Side quests: optional challenges attached to a play for bonus XP.
const CHALLENGES := [
	{"id": "spin_q", "text": "Side quest: spin out of a tackle", "xp": 60},
	{"id": "break1", "text": "Side quest: break a tackle", "xp": 50},
	{"id": "break2", "text": "Side quest: break 2 tackles on one play", "xp": 110},
	{"id": "long", "text": "Side quest: rip off a 12+ yard run", "xp": 90},
	{"id": "nostop", "text": "Side quest: don't get stopped at or behind the line", "xp": 40},
]

const QB_CHALLENGES := [
	{"id": "qb_15", "text": "Side quest: complete a 15+ yard pass", "xp": 80},
	{"id": "qb_nosack", "text": "Side quest: don't get sacked", "xp": 40},
	{"id": "qb_complete", "text": "Side quest: complete a pass", "xp": 50},
	{"id": "qb_scramble", "text": "Side quest: scramble for 5+ yards", "xp": 70},
]

# Game moments, grouped by quarter. One is picked from each group per game.
const MOMENT_GROUPS := [
	[
		{"title": "1st Quarter — Opening Drive", "down": 1, "dist": 30, "ball": 25, "goal": "first_down"},
		{"title": "1st Quarter", "down": 2, "dist": 21, "ball": 32, "goal": "first_down"},
	],
	[
		{"title": "2nd Quarter", "down": 3, "dist": 9, "ball": 45, "goal": "first_down"},
		{"title": "2nd Quarter — Red Zone", "down": 2, "dist": 18, "ball": 82, "goal": "first_down"},
	],
	[
		{"title": "3rd Quarter", "down": 2, "dist": 24, "ball": 60, "goal": "first_down"},
		{"title": "3rd Quarter — Backed Up", "down": 1, "dist": 30, "ball": 8, "goal": "first_down"},
	],
	[
		{"title": "4th Quarter — Goal Line, Down by 3", "down": 3, "dist": 0, "ball": 96, "goal": "td"},
		{"title": "4th Quarter — Ice the Game", "down": 3, "dist": 6, "ball": 38, "goal": "first_down"},
		{"title": "4th Quarter — Down by 4, Need a Spark", "down": 1, "dist": 30, "ball": 70, "goal": "first_down"},
	],
]
