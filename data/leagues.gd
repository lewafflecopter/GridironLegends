## Leagues, Silver League team identities, opponent names and colors, star-player name parts.
## Game data only (no logic). main.gd reads these as DataLeagues.NAME.
## Edit numbers and text here; keep the same names so the game still finds them.

# Four leagues of 10 teams (you + 9). Make the playoffs (top 3) to move up a league.
const LEAGUES := [
	{"name": "Iron League", "base": 6.0, "teams": ["Ironvale Golems", "Duskwood Wolves", "Stormhold Giants", "Emberfall Drakes",
		"Frostmere Yetis", "Saltmarsh Krakens", "Thornbridge Trolls", "Ashen Wraiths", "Goldcrest Griffins"]},
	{"name": "Silver League", "base": 40.0, "teams": ["Blackspire Titans", "Mistral Harpies", "Cindervale Phoenixes", "Ravenmoor Banshees",
		"Ironhide Minotaurs", "Glimmerdeep Basilisks", "Highcrag Rocs", "Venomreach Hydras", "Sunspire Lions"]},
	{"name": "Gold League", "base": 58.0, "teams": ["Dragonmaw Wyrms", "Obsidian Sentinels", "Starfall Valkyries", "Thunderpeak Behemoths",
		"Shadowfen Liches", "Crystalhold Colossi", "Bloodmoon Werewolves", "Skyreach Griffons", "Emberhorn Djinn"]},
	{"name": "Legends League", "base": 78.0, "teams": ["Olympus Immortals", "Abyssal Leviathans", "Celestial Seraphs", "Eternal Pharaohs",
		"Void Reapers", "Primordial Krakens", "Worldtree Ents", "Infernal Hellhounds", "Titanfall Colossi"]},
]

# Silver League: hand-built teams. Each one has a defensive identity ("style") that changes
# how its players behave on the field, a fixed star, and a rating offset on top of the league base.
const TEAM_STYLES := {
	"brutes": {"name": "BRUTES", "desc": "Huge hitters. Much harder to break their tackles."},
	"ballhawk": {"name": "BALLHAWKS", "desc": "Elite secondary. Tight coverage, jumps routes."},
	"speed": {"name": "SPEED", "desc": "Everyone is fast. Hard to outrun to the edge."},
	"blitz": {"name": "BLITZ", "desc": "Fires off the snap. The pocket collapses fast."},
	"swarm": {"name": "SWARM", "desc": "Smart and relentless. Always rallying to the ball."},
}

const TEAM_INFO := {
	"Blackspire Titans": {"col": Color(0.12, 0.12, 0.16), "style": "brutes", "off": 4.0,
		"star": "Grimjaw Ironsides", "role": "DL", "num": 99, "motto": "Nothing gets past the wall."},
	"Mistral Harpies": {"col": Color(0.55, 0.78, 0.9), "style": "ballhawk", "off": 1.0,
		"star": "Night Viper Reyes", "role": "CB", "num": 21, "motto": "Throw it our way. Please."},
	"Cindervale Phoenixes": {"col": Color(0.95, 0.42, 0.1), "style": "speed", "off": 2.0,
		"star": "Blitz Achebe", "role": "S", "num": 3, "motto": "You can't outrun fire."},
	"Ravenmoor Banshees": {"col": Color(0.35, 0.15, 0.45), "style": "blitz", "off": 0.0,
		"star": "Ghost Draven", "role": "LB", "num": 13, "motto": "You'll hear us before you see us."},
	"Ironhide Minotaurs": {"col": Color(0.5, 0.2, 0.12), "style": "brutes", "off": -1.0,
		"star": "Hammerfist Okonjo", "role": "LB", "num": 54, "motto": "Head down. Charge."},
	"Glimmerdeep Basilisks": {"col": Color(0.1, 0.55, 0.4), "style": "ballhawk", "off": 3.0,
		"star": "Razor Nakashima", "role": "S", "num": 8, "motto": "One look and you're frozen."},
	"Highcrag Rocs": {"col": Color(0.85, 0.75, 0.55), "style": "speed", "off": -2.0,
		"star": "Cyclone Lindgren", "role": "CB", "num": 1, "motto": "Strike from above."},
	"Venomreach Hydras": {"col": Color(0.4, 0.75, 0.15), "style": "swarm", "off": 5.0,
		"star": "Wolfsbane Duval", "role": "LB", "num": 66, "motto": "Cut one down, two more show up."},
	"Sunspire Lions": {"col": Color(0.95, 0.78, 0.2), "style": "blitz", "off": 8.0,
		"star": "Thunder Kane", "role": "DL", "num": 91, "motto": "Kings of the Silver League."},
}

const STAR_FIRST := ["Grimjaw", "Vex", "Boulder", "Night Viper", "Ironclad", "Razor", "Hammerfist", "Ghost", "Tank", "Blitz",
	"Thunder", "Dagger", "Juggernaut", "Wolfsbane", "Brick", "Cyclone"]

const STAR_LAST := ["Thorne", "Malakai", "Okonjo", "Reyes", "Vasquez", "Kowalski", "Draven", "Achebe", "Lindgren", "Marchetti",
	"Stone", "Blackwood", "Nakashima", "Duval", "Ironsides", "Kane"]

const STAR_ROLES := ["LB", "LB", "S", "CB", "DL"]

const LEAGUE_LOOK := [
	{"col": Color(0.55, 0.58, 0.62), "tag": "ROOKIE", "blurb": "Where every legend starts. Slow, forgiving defenses."},
	{"col": Color(0.78, 0.84, 0.95), "tag": "TOUGH", "blurb": "Fast, smart, hard-hitting. Every team has its own style."},
	{"col": Color(1.0, 0.8, 0.3), "tag": "BRUTAL", "blurb": "The best in the land. Mistakes get punished."},
	{"col": Color(0.85, 0.45, 1.0), "tag": "MYTHIC", "blurb": "Gods and monsters. Only true legends survive."},
]

const OPPONENTS := [
	"Ironvale Golems", "Duskwood Wolves", "Stormhold Giants", "Emberfall Drakes",
	"Frostmere Yetis", "Saltmarsh Krakens", "Thornbridge Trolls", "Ashen Wraiths",
	"Goldcrest Griffins", "Blackspire Titans",
]

const OPP_COLORS := [
	Color(0.45, 0.45, 0.5), Color(0.38, 0.2, 0.55), Color(0.1, 0.45, 0.25), Color(0.9, 0.38, 0.1),
	Color(0.85, 0.9, 0.95), Color(0.05, 0.5, 0.55), Color(0.4, 0.45, 0.15), Color(0.13, 0.13, 0.15),
	Color(0.85, 0.68, 0.15), Color(0.5, 0.08, 0.12),
]

const GEN_FIRST := ["Jax", "Talon", "Rhett", "Bram", "Cole", "Dax", "Orin", "Kade", "Silas", "Mako", "Theo", "Zane",
	"Ronan", "Fitz", "Gage", "Ike", "Nash", "Quill", "Rook", "Bodhi", "Cyrus", "Dorian", "Ezra"]

const GEN_LAST := ["Stormborn", "Ashford", "Blackwell", "Crane", "Dunmore", "Everhart", "Frost", "Graves", "Holt",
	"Ironwood", "Keel", "Lockhart", "Marlow", "North", "Oakes", "Pike", "Quarry", "Ravensworth", "Steel", "Thorne",
	"Vale", "Whitlock", "Yarrow", "Zephyr"]
