extends Node3D

# Game data lives in data/*.gd (leagues, skills, roster, playbook, story)
const DataLeagues = preload("res://data/leagues.gd")
const DataSkills = preload("res://data/skills.gd")
const DataRoster = preload("res://data/roster.gd")
const DataPlaybook = preload("res://data/playbook.gd")
const DataStory = preload("res://data/story.gd")

# Small drawing / animation helpers live in ui/ and anim/
const StiffArm = preload("res://anim/stiff_arm.gd")
const PlayCard = preload("res://ui/play_card.gd")
const SlantBox = preload("res://ui/slant_box.gd")
const RingFrame = preload("res://ui/ring_frame.gd")
const AbilitySlot = preload("res://ui/ability_slot.gd")
const Sunburst = preload("res://ui/sunburst.gd")
const FlashField = preload("res://ui/flash_field.gd")
const TownMap = preload("res://ui/town_map.gd")
const PlaceArt = preload("res://ui/place_art.gd")
## Gridiron Legends — 3D prototype
## You play key moments ("bits and pieces") of each game as a running back.
## Your four stats change what happens on every carry. Level up, spend points,
## and climb from a slow level-1 rookie to the best in the world in 10 seasons.
##
## All gameplay math happens in YARDS on a flat 2D field (x = downfield, y = across).
## The 3D scene just mirrors it: field (x, y) -> world (x, 0, y). 1 world unit = 1 yard.

const FIELD_LEN := 120.0     # yards, including both end zones
const FIELD_W := 53.3        # yards
const GOAL_X := 110.0        # the goal line you're running toward
const GAMES_PER_SEASON := 9   # one game vs each of the other 9 teams in your league
const MAX_SEASONS := 10
const POINTS_PER_LEVEL := 4
const SPIN_TIME := 0.4
const TRUCK_WINDOW := 0.42    # seconds your shoulder is lowered after pressing truck (2)
const SPRINT_MULT := 1.3
const STAMINA_DRAIN := 40.0   # per second while sprinting
const STAMINA_REGEN := 18.0   # per second while not sprinting

const STAT_KEYS := ["speed", "power", "break_tackle", "agility"]
const QB_STAT_KEYS := ["arm", "accuracy", "mobility", "vision"]
const STAT_NAMES = DataSkills.STAT_NAMES   # data/skills.gd

const LEAGUES = DataLeagues.LEAGUES   # data/leagues.gd
const TEAM_STYLES = DataLeagues.TEAM_STYLES   # data/leagues.gd
const TEAM_INFO = DataLeagues.TEAM_INFO   # data/leagues.gd
const STAR_FIRST = DataLeagues.STAR_FIRST   # data/leagues.gd
const STAR_LAST = DataLeagues.STAR_LAST   # data/leagues.gd
const STAR_ROLES = DataLeagues.STAR_ROLES   # data/leagues.gd
const OPPONENTS = DataLeagues.OPPONENTS   # data/leagues.gd
const OPP_COLORS = DataLeagues.OPP_COLORS   # data/leagues.gd
const HOME_JERSEY := Color(0.1, 0.22, 0.62)
const HOME_HELMET := Color(0.95, 0.75, 0.15)
const PANTS := Color(0.9, 0.9, 0.86)

const CHALLENGES = DataPlaybook.CHALLENGES   # data/playbook.gd

# The very first play of your career: you + one blocker vs one defender.
const FIRST_DOWN_YDS := 30   # arcade rules: 30 yards for a first down
const CAMP_MOMENT := {"title": "Training Camp — 1 on 1", "down": 1, "dist": 10, "ball": 40,
	"goal": "first_down", "drill": true}

const MOMENT_GROUPS = DataPlaybook.MOMENT_GROUPS   # data/playbook.gd

const SKILL_TREE = DataSkills.SKILL_TREE   # data/skills.gd

const QB_SKILL_TREE = DataSkills.QB_SKILL_TREE   # data/skills.gd

const QB_CHALLENGES = DataPlaybook.QB_CHALLENGES   # data/playbook.gd
const QB_CAMP_MOMENT := {"title": "Training Camp — Pitch and Catch", "down": 1, "dist": 10, "ball": 40,
	"goal": "first_down", "drill": true}

const ROUTES = DataPlaybook.ROUTES   # data/playbook.gd

const GEAR = DataSkills.GEAR   # data/skills.gd
const RARITY_COLORS := {"Common": "#e8e8e8", "Rare": "#5fa8ff", "Epic": "#c77dff", "Legendary": "#ffa53a"}
const MAX_ENERGY := 3
const RECRUITS = DataRoster.RECRUITS   # data/roster.gd  (old goal-based recruiting, no longer used)
const FREE_AGENTS = DataRoster.FREE_AGENTS   # data/roster.gd
const SCOUT_SPOT := Vector2(-6.0, -14.0)
const STAT_COLORS := {"speed": Color(0.3, 0.9, 1.0), "power": Color(1.0, 0.5, 0.2), "break_tackle": Color(1.0, 0.3, 0.35),
	"agility": Color(0.4, 1.0, 0.5), "arm": Color(1.0, 0.5, 0.2), "accuracy": Color(0.3, 0.9, 1.0),
	"mobility": Color(0.4, 1.0, 0.5), "vision": Color(0.75, 0.55, 1.0)}
const DEPTH_GROUPS = DataRoster.DEPTH_GROUPS   # data/roster.gd

const TEAMMATES = DataRoster.TEAMMATES   # data/roster.gd
const BASE_ROSTER = DataRoster.BASE_ROSTER   # data/roster.gd
const SLOTS := ["QB", "RB", "FB", "LT", "LG", "C", "RG", "RT", "WR1", "WR2", "TE"]
const SLOT_POS := {"QB": "QB", "RB": "RB", "FB": "FB", "LT": "OL", "LG": "OL", "C": "OL", "RG": "OL",
	"RT": "OL", "WR1": "WR", "WR2": "WR", "TE": "TE",
	"LE": "DL", "DT": "DL", "NT": "DL", "RE": "DL", "WLB": "LB", "MLB": "LB", "SLB": "LB",
	"CB1": "CB", "CB2": "CB", "FS": "S", "SS": "S"}
const DEF_SLOTS := ["LE", "DT", "NT", "RE", "WLB", "MLB", "SLB", "CB1", "CB2", "FS", "SS"]
const DEF_START := {"LE": "grizz", "DT": "tank", "NT": "mako", "RE": "rhino", "WLB": "wolf", "MLB": "sato", "SLB": "cash",
	"CB1": "flash", "CB2": "lockdown", "FS": "ghost", "SS": "hawk"}
const SLOT_NAMES := {"QB": "Quarterback", "RB": "Running Back", "FB": "Fullback", "LT": "Left Tackle",
	"LG": "Left Guard", "C": "Center", "RG": "Right Guard", "RT": "Right Tackle", "WR1": "Wide Receiver 1",
	"WR2": "Wide Receiver 2", "TE": "Tight End", "LE": "Left End", "DT": "Defensive Tackle", "NT": "Nose Tackle",
	"RE": "Right End", "WLB": "Weak-side Linebacker", "MLB": "Middle Linebacker", "SLB": "Strong-side Linebacker",
	"CB1": "Cornerback 1", "CB2": "Cornerback 2", "FS": "Free Safety", "SS": "Strong Safety"}

const TOWN_ORIGIN := Vector3(60, -300, 26)   # far below the stadium, out of sight
const GATE_SPOT := Vector2(0, -19)
const UPGRADE_COST := 6           # gold per level for a teammate upgrade (cost = 20 + 6 x level)
const MAX_MATE_LEVEL := 99

# --- Career ---
var stats := {"speed": 1, "power": 1, "break_tackle": 1, "agility": 1}
var level := 1
var xp := 0
var points := 0
var gold := 0
var mate_lv := {}        # teammate id -> level
var lineup := {}         # slot -> player id ("you" for your slot)
var roster: Array = []   # everyone on your team (grows when you sign recruits)
# Recruiting quests
var career_tds := 0
var career_broken := 0
var best_game_yards := 0
var signed := {}         # recruit id -> true
# League + season
var league_idx := 0
var league_teams: Array = []   # [{name, color, rating, w, l, pf, pa, you, star, star_role, star_num}]
var schedule: Array = []       # 9 rounds, each 5 pairs [a, b] of team indices (0 = you)
var week := 0
var opp_team_idx := 1
var playoff_stage := ""        # "", "semi", "final"
var season_note := ""
var made_playoffs := false
# Simulated games + stats
const SNAPS_PER_GAME := 10
var home_score := 0
var away_score := 0
var game_stats := {}     # player id -> {stat: n}
var season_stats := {}
var career_stats := {}
var last_play := {}      # what happened on your last snap
var sim_lines: Array = []
var last_box := ""       # last game's box score text
var caught_by := ""      # receiver id on a completed pass (QB career)
var stats_panel: PanelContainer
var stats_text: RichTextLabel
var stats_tab := 0
var stats_return_state := ""
var recruit_announced := {}
var career_pos := "RB"   # "RB" or "QB"
var team_panel: PanelContainer
var team_text: RichTextLabel
var team_sel := 0
var team_return_state := ""
var team_msg := ""
var team_group := 0
var team_card := 0
var team_mark := -1
var team_left: VBoxContainer
var team_right: VBoxContainer
var team_info: RichTextLabel
var team_head: Label
var tree_box: HBoxContainer
var tree_dim: ColorRect
var build_panel: PanelContainer
var build_sel := 0
var build_return_state := ""
var tree_sel_b := 0
var tree_sel_n := 0
var ui_font: Font
var head_font: FontVariation
const NAVY := Color(0.04, 0.065, 0.12, 0.97)
const GOLD := Color(0.86, 0.68, 0.3)
const GOLD_DIM := Color(0.45, 0.36, 0.18)
const GOLD_TXT := Color(0.96, 0.78, 0.35)
const BLUE_LINE := Color(0.22, 0.5, 0.95)
var tree_sub: Label
var _faces := {}
# Stats HUD
var hud_panel: PanelContainer
var hud_title: Label
var hud_sub: Label
var hud_xp: ProgressBar
var hud_xp_lbl: Label
var hud_res: Label
var hud_rows: Array = []
var hud_pts: Label
var energy := 3
var prep_bonus := 0.0      # Practice: +% to all your stats for the next game
var owned_gear := {}       # gear id -> true
var equipped := {}         # slot -> gear id
var town_spots: Array = [] # {kind, name, pos}
var near_spot: Dictionary = {}
var shop_panel: PanelContainer
var shop_sel := 0
var shop_msg := ""
var shop_return_state := ""
var season := 1
var game_num := 1
var game_yards := 0
var game_tds := 0
var game_wins := 0
var in_camp := true
var god_mode := false   # G key: testing cheat
var saved_stats := {}     # 9 key: real stats while the 999 cheat is on
var tree_points := 0
var perks := {}           # perk id -> true
var tree_return_state := ""
var tree_panel: PanelContainer
var tree_cols: Array = []   # RichTextLabels
var tree_title: Label
# Pass plays
var pass_state := ""        # "", "waiting", "in_air", "caught", "done"
var ball_node: Node3D
var ball_from := Vector3.ZERO
var ball_to := Vector2.ZERO
var ball_t := 0.0
var ball_time := 0.9
var target_ring: MeshInstance3D
var burst_timer := 0.0
var first_hit_used := false
var qb_fig: Dictionary = {}
var qb_pos := Vector2.ZERO
# QB career
var receivers: Array = []         # {id, fig, pos, vel, route, wi, key, spd, tag, chase}
var carrier_override: Dictionary = {}
var throw_target: Dictionary = {}
var qb_sacked := false
var qb_completed := false
var qb_long := false
var qb_scrambled := false
var ring_node: Node3D
# Anime look
var ui_layer: CanvasLayer
var speed_lines: ColorRect
var speed_mat: ShaderMaterial
var speed_amt := 0.0
var flash_rect: ColorRect
var _outline_mats := {}

const OUTLINE_SHADER := """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled;
uniform float thickness = 0.03;
uniform vec4 color : source_color = vec4(0.03, 0.02, 0.06, 1.0);
void vertex() { VERTEX += NORMAL * thickness; }
void fragment() { ALBEDO = color.rgb; }
"""

const SPEED_LINES_SHADER := """
shader_type canvas_item;
uniform float intensity = 0.0;
float hash(float n) { return fract(sin(n) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV - vec2(0.5);
	uv.x *= 1.7;
	float ang = atan(uv.y, uv.x);
	float r = length(uv);
	float slot = floor((ang + 3.14159) / 6.28318 * 180.0);
	float h = hash(slot + floor(TIME * 14.0) * 17.0);
	float line = step(0.8, h) * smoothstep(0.32, 0.75, r);
	COLOR = vec4(1.0, 1.0, 1.0, line * intensity * 0.6);
}
"""

# --- Town ---
var town_root: Node3D
var town_rb: Dictionary = {}
var town_pos := Vector2(0, 9)
var town_vel := Vector2.ZERO
var town_mates: Array = []      # {data, fig, tag}
var town_obstacles: Array = []  # {c: Vector2, r: float}
var near_target: Dictionary = {}
var dialog_mate: Dictionary = {}
var dialog_line := 0
var sun: DirectionalLight3D
var world_env: Environment
var dialog_label: Label
var town_lights: Array = []

# --- Current game / play ---
var moments: Array = []
var moment_idx := 0
var cur: Dictionary = {}
var state := "pre_snap"   # pre_snap, play, after_play, game_over, career_over
var los := 35.0           # line of scrimmage, in field yards (0-120)

var pos := Vector2.ZERO   # ball carrier, in yards
var vel := Vector2.ZERO   # yards / second
var rb_down := false
var juke_cd := 0.0
var juke_timer := 0.0
var juke_vel := Vector2.ZERO
var slow_timer := 0.0
var spin_cd := 0.0
var spin_timer := 0.0
var spin_base_yaw := 0.0
var truck_window := 0.0
var truck_cd := 0.0
var truck_hit := false
var cam_shake := 0.0
var stamina := 100.0
var sprinting := false
var play_time := 0.0
var broken := 0
var whiffs := 0
var game_objectives := 0

var defenders: Array = []
var linemen: Array = []
var popups: Array = []
var center_body := ""

# --- 3D scene ---
var cam: Camera3D
var cam_look := Vector3.ZERO
var cam_mode := 0                 # 0 = behind the runner, 1 = sideline broadcast
var figures_root: Node3D
var rb_fig: Dictionary = {}
var rb_ring_mat: StandardMaterial3D
var field_mat: StandardMaterial3D
var los_line: MeshInstance3D
var fd_line: MeshInstance3D
var endzone_label: Label3D
var _mats := {}

# --- Animated character model (Quaternius "Animated Human", CC0) ---
const HUMAN_PATH := "res://models/AnimatedHuman.fbx"
const MODEL_YAW := 90.0          # turns the model to face +X (downfield)
const PLAYER_HEIGHT := 1.95      # yards
var human_scene: PackedScene = null
var human_anims := {}            # "run" / "idle" / "down" / "block" -> animation name

# --- UI ---
var hud: Label
var center: Label
var controls: Label
var stamina_bar: ProgressBar
var moves_label: Label


func _ready() -> void:
	randomize()
	get_tree().set_auto_accept_quit(false)   # closing the window saves first (see _notification)
	setup_audio_buses()
	load_human()
	load_hero()
	load_lineman()
	build_world()
	setup_theme()
	build_ui()
	mate_lv["coach"] = 1
	roster = BASE_ROSTER.duplicate(true)
	for r in roster:
		mate_lv[r["id"]] = start_lv(int(r["lv"]))
	build_town()
	features_ready()
	show_menu()


# ================================================================== world

func build_world() -> void:
	# Sky, lighting, and post-processing
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.1, 0.38, 0.95)
	sky_mat.sky_horizon_color = Color(0.7, 0.88, 1.0)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.3
	env.adjustment_contrast = 1.08
	world_env = env
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)

	# Ground around the field
	var ground := MeshInstance3D.new()
	var gm := PlaneMesh.new()
	gm.size = Vector2(320, 220)
	ground.mesh = gm
	ground.material_override = mat(Color(0.12, 0.3, 0.13), 1.0)
	ground.position = Vector3(FIELD_LEN * 0.5, -0.02, FIELD_W * 0.5)
	add_child(ground)

	# The field itself (texture is drawn in code, see paint_field)
	var field := MeshInstance3D.new()
	var fm := PlaneMesh.new()
	fm.size = Vector2(FIELD_LEN, FIELD_W)
	field.mesh = fm
	field_mat = StandardMaterial3D.new()
	field_mat.roughness = 0.95
	field_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	field_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	field.material_override = field_mat
	field.position = Vector3(FIELD_LEN * 0.5, 0, FIELD_W * 0.5)
	add_child(field)
	setup_grass(field, ground)

	# Yard numbers painted on the grass
	for yl in range(20, 110, 10):
		var num: int = yl - 10 if yl <= 60 else 110 - yl
		for zz in [9.0, FIELD_W - 9.0]:
			var l := Label3D.new()
			l.text = str(num)
			l.font_size = 220
			l.pixel_size = 0.01
			l.outline_size = 0
			l.modulate = Color(1, 1, 1, 0.85)
			l.rotation_degrees = Vector3(-90, 0, 0)
			l.position = Vector3(float(yl), 0.02, zz)
			add_child(l)

	endzone_label = Label3D.new()
	endzone_label.font_size = 256
	endzone_label.pixel_size = 0.012
	endzone_label.outline_size = 0
	endzone_label.modulate = Color(1, 1, 1, 0.9)
	endzone_label.rotation_degrees = Vector3(-90, -90, 0)
	endzone_label.position = Vector3(115.0, 0.02, FIELD_W * 0.5)
	add_child(endzone_label)

	var home_ez := Label3D.new()
	home_ez.text = "LEGENDS"
	home_ez.font_size = 256
	home_ez.pixel_size = 0.012
	home_ez.outline_size = 0
	home_ez.rotation_degrees = Vector3(-90, 90, 0)
	home_ez.position = Vector3(5.0, 0.02, FIELD_W * 0.5)
	add_child(home_ez)

	# Line of scrimmage (blue) and first-down line (yellow), like a TV broadcast
	ball_node = Node3D.new()
	add_child(ball_node)
	make_football(ball_node, 0.62)
	ball_trail = make_ball_trail()
	ball_node.add_child(ball_trail)
	ball_node.visible = false
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(1.0, 0.9, 0.2)
	var tor := TorusMesh.new()
	tor.inner_radius = 1.0
	tor.outer_radius = 1.2
	target_ring = add_mesh(self, tor, rm, Vector3.ZERO)
	target_ring.scale = Vector3(1, 0.1, 1)
	target_ring.visible = false
	los_line = make_line(Color(0.25, 0.55, 1.0))
	fd_line = make_line(Color(1.0, 0.85, 0.1))

	build_goalpost(0.0, -1.0)
	build_goalpost(FIELD_LEN, 1.0)
	build_stands()

	figures_root = Node3D.new()
	add_child(figures_root)

	cam = Camera3D.new()
	cam.fov = 62.0
	add_child(cam)
	cam.current = true


func paint_field(opp_color: Color) -> void:
	var px := 16                     # texture pixels per yard
	var w := int(FIELD_LEN) * px
	var h := int(FIELD_W * px)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))   # clear = grass shows through (drawn by GRASS_SHADER)
	# End zones
	img.fill_rect(Rect2i(0, 0, 10 * px, h), HOME_JERSEY.darkened(0.15))
	img.fill_rect(Rect2i(110 * px, 0, 10 * px, h), opp_color.darkened(0.25))
	var white := Color(0.97, 0.97, 0.97)
	# Yard lines
	for yl in range(10, 111, 5):
		var lw := 4 if yl % 10 == 0 or yl == 10 or yl == 110 else 3
		img.fill_rect(Rect2i(yl * px - lw / 2, 0, lw, h), white)
	# Hash marks and sideline ticks every yard
	var hashes := [1.0, 23.58, 29.72, FIELD_W - 1.0]
	for yd in range(11, 110):
		if yd % 5 == 0:
			continue
		for hy in hashes:
			img.fill_rect(Rect2i(yd * px - 1, int(float(hy) * px) - 6, 2, 12), white)
	# Border
	img.fill_rect(Rect2i(0, 0, w, 6), white)
	img.fill_rect(Rect2i(0, h - 6, w, 6), white)
	img.fill_rect(Rect2i(0, 0, 6, h), white)
	img.fill_rect(Rect2i(w - 6, 0, 6, h), white)
	paint_logo(img, px)
	img.generate_mipmaps()
	var paint_tex := ImageTexture.create_from_image(img)
	field_mat.albedo_texture = paint_tex
	if grass_mat:
		grass_mat.set_shader_parameter("paint", paint_tex)


func make_line(c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.3, 0.02, FIELD_W)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func build_goalpost(x: float, outward: float) -> void:
	var yellow := mat(Color(1.0, 0.85, 0.1), 0.4)
	var root := Node3D.new()
	root.position = Vector3(x + outward * 1.0, 0, FIELD_W * 0.5)
	add_child(root)
	add_mesh(root, cylinder(0.15, 3.3), yellow, Vector3(0, 1.65, 0))
	var bar := add_mesh(root, cylinder(0.1, 6.2), yellow, Vector3(0, 3.3, 0))
	bar.rotation_degrees = Vector3(90, 0, 0)
	for side in [-1.0, 1.0]:
		add_mesh(root, cylinder(0.08, 10.0), yellow, Vector3(0, 8.3, 3.1 * side))


func build_stands() -> void:
	# Crowd = noisy colored texture on stepped boxes
	var noise := FastNoiseLite.new()
	noise.frequency = 0.35
	var tex := NoiseTexture2D.new()
	tex.noise = noise
	tex.width = 512
	tex.height = 64
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.3, 0.5, 0.7, 1.0])
	grad.colors = PackedColorArray([
		Color(0.08, 0.08, 0.1), HOME_JERSEY, Color(0.85, 0.85, 0.8), HOME_HELMET, Color(0.35, 0.2, 0.15)])
	tex.color_ramp = grad
	var crowd := StandardMaterial3D.new()
	crowd.albedo_texture = tex
	crowd.roughness = 1.0
	crowd.uv1_scale = Vector3(6, 1, 1)
	var wall := mat(Color(0.15, 0.17, 0.2), 0.8)

	for side_v in [-1.0, 1.0]:
		var side: float = side_v
		var base_z := -5.0 if side < 0.0 else FIELD_W + 5.0
		# Sideline wall
		add_mesh(self, box(FIELD_LEN + 20, 1.2, 0.4), wall, Vector3(FIELD_LEN * 0.5, 0.6, base_z - side * 1.0))
		for tier in range(7):
			var z := base_z + side * (tier * 2.2 + 1.2)
			add_mesh(self, box(FIELD_LEN + 20, 1.4, 2.2), crowd, Vector3(FIELD_LEN * 0.5, 1.4 + tier * 1.4, z))
	build_stadium_shell()


# ================================================================== 3D helpers

func mat(c: Color, rough: float = 0.7, metal: float = 0.0) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [c.to_html(), rough, metal]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	m.rim_enabled = true
	m.rim = 0.25
	_mats[key] = m
	return m


## Anime ink outline (inverted hull). thickness is in the mesh's local units.
func outline_mat(thickness: float) -> ShaderMaterial:
	var key := snappedf(thickness, 0.0001)
	if _outline_mats.has(key):
		return _outline_mats[key]
	var sh := Shader.new()
	sh.code = OUTLINE_SHADER
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("thickness", thickness)
	_outline_mats[key] = sm
	return sm


## A toon material for players, with a black ink outline.
func inked(c: Color, rough: float = 0.6, metal: float = 0.0, thickness: float = 0.035) -> StandardMaterial3D:
	var key := "ink_%s_%s_%s_%s" % [c.to_html(), rough, metal, thickness]
	if _mats.has(key):
		return _mats[key]
	var m := (mat(c, rough, metal).duplicate()) as StandardMaterial3D
	m.next_pass = outline_mat(thickness)
	_mats[key] = m
	return m


func add_mesh(parent: Node3D, mesh: Mesh, m: Material, p: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = p
	parent.add_child(mi)
	return mi


func capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c


func sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return s


func box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func cylinder(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	return c


func load_human() -> void:
	if not ResourceLoader.exists(HUMAN_PATH):
		print("No character model found, using block figures.")
		return
	human_scene = load(HUMAN_PATH) as PackedScene
	if human_scene == null:
		return
	var probe := human_scene.instantiate()
	var ap := find_node_of(probe, "AnimationPlayer") as AnimationPlayer
	if ap:
		var names := ap.get_animation_list()
		print("Character animations: ", names)
		for nm in names:
			var low := String(nm).to_lower()
			if low.ends_with("run") and not human_anims.has("run"):
				human_anims["run"] = nm
			elif low.ends_with("idle") and not human_anims.has("idle"):
				human_anims["idle"] = nm
			elif low.ends_with("death") and not human_anims.has("down"):
				human_anims["down"] = nm
			elif low.ends_with("punch") and not human_anims.has("block"):
				human_anims["block"] = nm
			elif low.ends_with("jump") and not human_anims.has("jump"):
				human_anims["jump"] = nm
	probe.free()
	if not human_anims.has("run"):
		print("Model has no Run animation, using block figures.")
		human_scene = null


func find_node_of(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var f := find_node_of(c, cls)
		if f:
			return f
	return null


func collect_meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		collect_meshes(c, out)


## Real animated player: the Quaternius model + helmet and pads on its bones.
func make_model_figure(jersey: Color, helmet: Color, number: int, parent: Node3D = null) -> Dictionary:
	var chest_root: Node3D = null
	var root := Node3D.new()
	(parent if parent else figures_root).add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var model := human_scene.instantiate() as Node3D
	body.add_child(model)
	model.rotation_degrees.y = MODEL_YAW

	# Measure and scale the model to football-player height
	var meshes: Array = []
	collect_meshes(model, meshes)
	var box_all := AABB()
	var first := true
	var inv := model.global_transform.affine_inverse()
	for mi in meshes:
		var mesh_i: MeshInstance3D = mi
		var bb: AABB = (inv * mesh_i.global_transform) * mesh_i.get_aabb()
		box_all = bb if first else box_all.merge(bb)
		first = false
	var h := maxf(box_all.size.y, 0.001)
	var sc := PLAYER_HEIGHT / h
	model.scale = Vector3(sc * 1.35, sc, sc * 1.35)   # bulk them up: football build
	model.position.y = -box_all.position.y * sc

	# Team colors: tint the uniform
	var tint := jersey.lerp(Color.WHITE, 0.08)
	for mi in meshes:
		var mesh_i: MeshInstance3D = mi
		for si in mesh_i.get_surface_override_material_count():
			var m := mesh_i.get_active_material(si)
			if m is BaseMaterial3D:
				var dup := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
				dup.albedo_color = tint
				dup.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
				dup.specular_mode = BaseMaterial3D.SPECULAR_TOON
				dup.rim_enabled = true
				dup.rim = 0.3
				# Outline thickness must be in this mesh's own units (FBX meshes carry their own scale)
				var ms := mesh_i.global_transform.basis.get_scale()
				dup.next_pass = outline_mat(0.02 / maxf(maxf(ms.x, ms.y), 0.0001))
				mesh_i.set_surface_override_material(si, dup)

	# Helmet + facemask on the Head bone, shoulder pads on the chest
	var skel := find_node_of(model, "Skeleton3D") as Skeleton3D
	if skel:
		var gs := skel.global_transform.basis.get_scale()
		var f := Vector3(maxf(gs.x, 0.0001), maxf(gs.y, 0.0001), maxf(gs.z, 0.0001))
		var head := BoneAttachment3D.new()
		head.bone_name = "Head"
		skel.add_child(head)
		var hroot := Node3D.new()
		hroot.scale = Vector3.ONE / f
		head.add_child(hroot)
		add_mesh(hroot, sphere(0.21), inked(helmet, 0.2, 0.35, 0.025), Vector3(0, 0.12, 0))
		var fm := add_mesh(hroot, box(0.3, 0.14, 0.06), inked(Color(0.85, 0.85, 0.85), 0.3, 0.6, 0.015), Vector3(0, 0.06, 0.19))
		fm.name = "Facemask"
		var chest := BoneAttachment3D.new()
		chest.bone_name = "Spine2"
		skel.add_child(chest)
		var croot := Node3D.new()
		croot.scale = Vector3.ONE / f
		chest.add_child(croot)
		add_mesh(croot, box(0.78, 0.22, 0.46), inked(jersey, 0.6, 0.0, 0.025), Vector3(0, 0.22, 0))
		chest_root = croot

	# Jersey numbers, front and back: DECALS projected onto the jersey itself, so they wrap the
	# body and move with it instead of floating in front of it. On the chest bone.
	if chest_root and number >= 0:
		var tex := jersey_num_tex(number, Color.WHITE if jersey.get_luminance() < 0.6 else Color(0.1, 0.1, 0.1))
		for front in [true, false]:
			var dc := Decal.new()
			dc.texture_albedo = tex
			dc.add_to_group("jersey_decal")
			dc.size = Vector3(0.34, 0.42, 0.27)
			dc.normal_fade = 0.45        # only the side facing the projector (no number bleeding through)
			dc.upper_fade = 0.05
			dc.lower_fade = 0.05
			# Decals shoot down their local -Y. Front: into the chest (-Z), text right = +X, down = -Y.
			if front:
				dc.basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
				dc.position = Vector3(0, -0.08, 0.2)
			else:
				dc.basis = Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
				dc.position = Vector3(0, -0.04, -0.2)
			chest_root.add_child(dc)
	for facing in ([] if (number < 0 or chest_root) else [-90.0, 90.0]):
		var n := Label3D.new()
		n.text = str(number)
		n.font_size = 64
		n.pixel_size = 0.006
		n.outline_size = 8
		n.modulate = Color.WHITE if jersey.get_luminance() < 0.6 else Color(0.1, 0.1, 0.1)
		n.double_sided = false
		if chest_root:
			var front: bool = facing > 0
			n.rotation_degrees = Vector3(0, 0.0 if front else 180.0, 0)
			n.position = Vector3(0, -0.02, 0.25 if front else -0.25)
			chest_root.add_child(n)
		else:
			n.rotation_degrees = Vector3(0, facing, 0)
			n.position = Vector3(0.22 * (1.0 if facing > 0 else -1.0), 1.3, 0)
			body.add_child(n)

	var ap := find_node_of(model, "AnimationPlayer") as AnimationPlayer
	for key in ["run", "idle", "block", "jump"]:
		if human_anims.has(key) and ap.has_animation(human_anims[key]):
			ap.get_animation(human_anims[key]).loop_mode = Animation.LOOP_LINEAR
	if human_anims.has("down") and ap.has_animation(human_anims["down"]):
		ap.get_animation(human_anims["down"]).loop_mode = Animation.LOOP_NONE
	ap.play(human_anims.get("idle", human_anims["run"]))
	ap.seek(randf() * 0.8, true)
	return {"root": root, "body": body, "ap": ap, "anim": "idle", "t": 0.0, "skel": skel}


func animate_model(fig: Dictionary, p: Vector2, v: Vector2, down: bool, delta: float,
		blocking: bool, face: Vector2) -> void:
	var root: Node3D = fig["root"]
	root.position = Vector3(p.x, 0.0, p.y)
	# Smooth the velocity first: raw per-frame velocity is jittery and makes models twitch
	var vs: Vector2 = fig.get("vs", v)
	vs = vs.lerp(v, minf(1.0, delta * 12.0))
	fig["vs"] = vs
	var spd := vs.length()
	var old_yaw := root.rotation.y
	if blocking and face.length() > 0.01:
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-face.y, face.x), minf(1.0, delta * 9.0))
	elif spd > 0.8 and not down:
		# Turn faster when running fast so cuts look sharp, slower when jogging so it isn't twitchy
		var turn := lerpf(7.0, 14.0, clampf(spd / 9.0, 0.0, 1.0))
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-vs.y, vs.x), minf(1.0, delta * turn))
	var yaw_rate := wrapf(root.rotation.y - old_yaw, -PI, PI) / maxf(delta, 0.0001)
	# Pick the animation, with a little hysteresis so it doesn't flicker between run and idle
	var cur: String = fig["anim"]
	var want := "idle"
	if down:
		want = "down"
	elif blocking:
		want = "block"
	elif spd > (0.5 if cur == "run" else 1.1):
		want = "run"
	if fig.has("force"):
		want = String(fig["force"])
	var anims: Dictionary = human_anims
	var hero: bool = fig.get("hero", false)
	var custom: bool = fig.has("anims")   # Meshy linemen bring their own clips
	if hero:
		anims = hero_anims
		if want == "block" or want == "jump":
			want = "ready"
		elif want == "run" and spd < 3.5 and anims.has("walk"):
			want = "walk"
	elif custom:
		anims = fig["anims"]
		if want == "run" and spd < 3.5 and anims.has("walk"):
			want = "walk"
	if not anims.has(want):
		want = "idle" if anims.has("idle") else "run"
	var ap: AnimationPlayer = fig["ap"]
	if want != cur:
		var blend := 0.12 if want == "down" else 0.22
		ap.play(anims[want], blend)
		fig["anim"] = want
	match want:
		"run":
			# Match leg speed to ground speed so feet don't skate
			ap.speed_scale = clampf(spd / (7.2 if hero or custom else 6.5), 0.55, 1.8)
		"walk":
			ap.speed_scale = clampf(spd / 2.2, 0.6, 1.5)
		"block":
			ap.speed_scale = 0.9 if custom else 0.55
		"throw":
			ap.speed_scale = 2.2
		"down":
			ap.speed_scale = 1.4
		_:
			ap.speed_scale = 1.0
	# Lean forward into the run, bank into turns, and tip over when tackled
	var body: Node3D = fig["body"]
	var lean := 0.0
	var bank := 0.0
	if want == "run" or want == "walk":
		lean = -0.16 * clampf(spd / 8.0, 0.0, 1.0)
		bank = clampf(-yaw_rate * spd * 0.012, -0.32, 0.32)
	elif want == "block" and not custom:
		lean = -0.3
	if down and (hero or (custom and not anims.has("down"))):
		lean = -1.45 * float(fig.get("fall_sign", 1.0))   # Meshy models: tip over (forward, or back if hit head-on)
	if fig.has("tackle_t"):
		# Diving tackle: launch forward and lay out flat
		lean = -1.35 * smoothstep(0.0, 0.32, float(fig["tackle_t"]))
	body.rotation.z = lerpf(body.rotation.z, lean, minf(1.0, delta * (6.0 if down else 9.0)))
	body.rotation.x = lerpf(body.rotation.x, bank, minf(1.0, delta * 8.0))


## Builds a football player out of simple shapes. Local +X is "forward".
func make_figure(jersey: Color, helmet: Color, number: int, parent: Node3D = null) -> Dictionary:
	if human_scene:
		return make_model_figure(jersey, helmet, number, parent)
	var root := Node3D.new()
	(parent if parent else figures_root).add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var jm := inked(jersey, 0.6)
	var pm := inked(PANTS, 0.7)
	var hm := inked(helmet, 0.2, 0.35)
	var cleat := inked(Color(0.06, 0.06, 0.06), 0.5)

	var legs := []
	for side in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.position = Vector3(0, 0.95, 0.15 * side)
		body.add_child(hip)
		add_mesh(hip, capsule(0.13, 0.95), pm, Vector3(0, -0.45, 0))
		add_mesh(hip, box(0.3, 0.12, 0.16), cleat, Vector3(0.06, -0.9, 0))
		legs.append(hip)
	add_mesh(body, capsule(0.3, 0.85), jm, Vector3(0, 1.3, 0))          # torso
	add_mesh(body, box(0.5, 0.2, 0.92), jm, Vector3(0, 1.6, 0))         # shoulder pads
	var arms := []
	for side in [-1.0, 1.0]:
		var sh := Node3D.new()
		sh.position = Vector3(0, 1.55, 0.46 * side)
		body.add_child(sh)
		add_mesh(sh, capsule(0.09, 0.7), jm, Vector3(0, -0.3, 0))
		arms.append(sh)
	add_mesh(body, sphere(0.25), hm, Vector3(0.02, 1.93, 0))            # helmet
	add_mesh(body, box(0.08, 0.2, 0.32), mat(Color(0.85, 0.85, 0.85), 0.3, 0.6), Vector3(0.25, 1.86, 0))  # facemask

	# Jersey numbers, front and back
	for facing in ([] if number < 0 else [-90.0, 90.0]):
		var n := Label3D.new()
		n.text = str(number)
		n.font_size = 64
		n.pixel_size = 0.006
		n.outline_size = 6
		n.modulate = Color.WHITE if jersey.get_luminance() < 0.6 else Color(0.1, 0.1, 0.1)
		n.double_sided = false
		n.rotation_degrees = Vector3(0, facing, 0)
		n.position = Vector3(0.31 * (1.0 if facing > 0 else -1.0), 1.33, 0)
		body.add_child(n)

	return {"root": root, "body": body, "legL": legs[0], "legR": legs[1],
		"armL": arms[0], "armR": arms[1], "t": randf() * 6.0}


## Running animation: face the direction of travel, swing arms and legs, lean, and fall when down.
func animate_fig(fig: Dictionary, p: Vector2, v: Vector2, down: bool, delta: float,
		blocking: bool = false, face: Vector2 = Vector2.ZERO) -> void:
	if fig.has("ap"):
		animate_model(fig, p, v, down, delta, blocking, face)
		return
	var root: Node3D = fig["root"]
	root.position = Vector3(p.x, 0.0, p.y)
	var spd := v.length()
	if blocking and face.length() > 0.01:
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-face.y, face.x), minf(1.0, delta * 10.0))
	elif spd > 0.4 and not down:
		var yaw := atan2(-v.y, v.x)
		root.rotation.y = lerp_angle(root.rotation.y, yaw, minf(1.0, delta * 12.0))
	var t: float = float(fig["t"]) + delta * (3.0 + spd * 1.3)
	fig["t"] = t
	var amt := clampf(spd / 8.0, 0.0, 1.0)
	if down:
		amt = 0.0
	var body: Node3D = fig["body"]
	var tilt := -1.45 if down else -0.28 * amt
	body.rotation.z = lerpf(body.rotation.z, tilt, minf(1.0, delta * (7.0 if down else 10.0)))
	body.position.y = absf(sin(t)) * 0.12 * amt
	(fig["legL"] as Node3D).rotation.z = sin(t) * 0.85 * amt
	(fig["legR"] as Node3D).rotation.z = -sin(t) * 0.85 * amt
	(fig["armL"] as Node3D).rotation.z = -sin(t) * 0.75 * amt
	(fig["armR"] as Node3D).rotation.z = sin(t) * 0.75 * amt
	if blocking and not down:
		# Locked up: low lean, arms punched forward, feet chopping
		var bt: float = float(fig["t"]) * 2.5
		body.rotation.z = lerpf(body.rotation.z, -0.45, minf(1.0, delta * 10.0))
		body.position.y = 0.0
		(fig["armL"] as Node3D).rotation.z = 1.35 + sin(bt) * 0.08
		(fig["armR"] as Node3D).rotation.z = 1.35 - sin(bt) * 0.08
		(fig["legL"] as Node3D).rotation.z = 0.35 + sin(bt) * 0.25
		(fig["legR"] as Node3D).rotation.z = -0.25 - sin(bt) * 0.25


# ================================================================== UI

func build_ui() -> void:
	var layer := CanvasLayer.new()
	ui_layer = layer
	add_child(layer)
	# Anime speed lines + impact flash (drawn under the HUD)
	speed_lines = ColorRect.new()
	speed_lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	speed_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_mat = ShaderMaterial.new()
	var ssh := Shader.new()
	ssh.code = SPEED_LINES_SHADER
	speed_mat.shader = ssh
	speed_lines.material = speed_mat
	flash_rect = ColorRect.new()
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.color = Color(1, 1, 1, 0)
	layer.add_child(speed_lines)
	layer.add_child(flash_rect)

	hud = Label.new()
	hud.visible = false
	layer.add_child(hud)
	build_hud(layer)

	controls = Label.new()
	style_label(controls, 15, true)
	set_controls(field_controls())

	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = 100.0
	stamina_bar.show_percentage = false
	stamina_bar.custom_minimum_size = Vector2(260, 16)
	stamina_bar.size = Vector2(260, 16)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.03, 0.05, 0.1, 0.75)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.95, 0.45)
	fill.set_corner_radius_all(6)
	stamina_bar.add_theme_stylebox_override("background", bg)
	stamina_bar.add_theme_stylebox_override("fill", fill)
	stamina_bar.visible = false   # otherwise it sits at the top-left corner until the first play
	layer.add_child(stamina_bar)

	moves_label = Label.new()
	style_label(moves_label, 16, true)
	moves_label.visible = false   # same: an empty box at the top-left on the menu
	layer.add_child(moves_label)
	layer.add_child(controls)

	dialog_label = Label.new()
	dialog_label.add_theme_font_size_override("font_size", 21)
	dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_label.custom_minimum_size = Vector2(760, 0)
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = Color(0.02, 0.035, 0.07, 0.96)
	dsb.border_color = GOLD
	dsb.set_border_width_all(3)
	dsb.set_corner_radius_all(12)
	dsb.set_content_margin_all(22)
	dialog_label.add_theme_stylebox_override("normal", dsb)
	dialog_label.hide()
	# Speaker name plate: gold tab sitting on the dialogue box (GL-002)
	speaker_plate = Label.new()
	speaker_plate.add_theme_font_size_override("font_size", 20)
	speaker_plate.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02))
	var psb := StyleBoxFlat.new()
	psb.bg_color = GOLD_TXT
	psb.set_corner_radius_all(8)
	psb.content_margin_left = 14
	psb.content_margin_right = 14
	psb.content_margin_top = 4
	psb.content_margin_bottom = 4
	speaker_plate.add_theme_stylebox_override("normal", psb)
	speaker_plate.position = Vector2(18, -22)
	speaker_plate.visible = false
	dialog_label.add_child(speaker_plate)
	var clear_plate := func() -> void:
		if not dialog_label.visible:
			speaker_plate.visible = false
	dialog_label.visibility_changed.connect(clear_plate)
	layer.add_child(dialog_label)

	center = Label.new()
	center.add_theme_font_size_override("font_size", 22)
	build_tree_ui(layer)
	build_team_ui(layer)
	build_shop_ui(layer)
	build_stats_ui(layer)
	build_build_ui(layer)
	center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.1, 0.82)
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(26)
	center.add_theme_stylebox_override("normal", sb)
	layer.add_child(center)


func style_label(l: Label, size: int, panel: bool) -> void:
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	if panel:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.03, 0.05, 0.1, 0.7)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(10)
		l.add_theme_stylebox_override("normal", sb)


# ================================================================== flow

func start_game() -> void:
	cutaway_lock = false
	pending_move = ""
	fumble_now = false
	clear_fireballs()
	pending_clones = []
	move_plays = 0
	move_used_drive = -1
	mana = MANA_MAX
	blink_left = blink_charges()
	ab_cd = {}
	if not in_camp:
		game_live = true
		levelup_seen = false
		game_xp_bank = 0
		level_at_kickoff = level
		points_at_kickoff = points
		tree_at_kickoff = tree_points
	moments.clear()
	drive_num = 1
	drive_play = 0
	if not in_camp:
		moments.append(drive_start_moment())
	# (old system: 10 random snaps spread over the 4 quarters — kept for training camp only)
	var per_q := [3, 2, 3, 2] if in_camp else [0, 0, 0, 0]
	for q in 4:
		for i in per_q[q]:
			var m: Dictionary = (MOMENT_GROUPS[q] as Array).pick_random().duplicate()
			if m["goal"] != "td":
				m["ball"] = clampi(int(m["ball"]) + randi_range(-12, 12), 5, 88)
				m["down"] = randi_range(1, 3)
				m["dist"] = FIRST_DOWN_YDS if int(m["down"]) == 1 else randi_range(6, FIRST_DOWN_YDS - 3)
				if int(m["ball"]) + int(m["dist"]) >= 100:
					m["goal"] = "td"   # the marker would be past the goal line: it's goal to go
					m["dist"] = 0
			m["q"] = q + 1
			m["challenge"] = (QB_CHALLENGES if career_pos == "QB" else CHALLENGES).pick_random()
			moments.append(m)
	home_score = 0
	away_score = 0
	game_stats = {}
	sim_lines = []
	last_play = {}
	bc_used = false
	if not in_camp and not lab_mode:
		reset_game_sim()
		sim_first_quarter()
	# Swing passes: 1 per game (2 with the JUGS perk). Never on the goal line.
	var pass_count := 0   # swing passes are off for now
	var order := [0, 1, 2, 3]
	order.shuffle()
	for idx in order:
		if pass_count <= 0 or idx >= moments.size():
			break
		var mm: Dictionary = moments[idx]
		if mm["goal"] == "td":
			continue
		mm["pass"] = true
		mm["title"] = String(mm["title"]) + "  ·  SWING PASS"
		pass_count -= 1
	moment_idx = 0
	game_yards = 0
	game_tds = 0
	game_objectives = 0
	begin_game_extras()
	paint_field(opp_color())
	endzone_label.text = opponent_name().to_upper()
	if not in_camp and not sim_lines.is_empty():
		var rl := sim_lines.duplicate()
		sim_lines = []
		show_sim_recap("1ST QUARTER", rl, Callable(self, "setup_moment"))
		return
	setup_moment()


func show_menu() -> void:
	state = "menu"
	exhibition = false
	paint_field(opp_color())
	endzone_label.text = "GRIDIRON LEGENDS"
	los_line.visible = false
	fd_line.visible = false
	set_controls("")
	hud.text = ""
	hud_panel.visible = false
	center.hide()
	show_menu_screen()
	return
	show_center("G R I D I R O N   L E G E N D S\n\nTen seasons. Level 1. Become the best in the world.\n\nChoose your path:\n\n[1]  RUNNING BACK\nJuke, spin and truck your way downfield.\n\n[2]  QUARTERBACK\nRead the defense, hit your receivers, scramble when it breaks down.")


func start_career(p: String) -> void:
	career_pos = p
	roster = BASE_ROSTER.duplicate(true)
	mate_lv = {"coach": 1}
	for r in roster:
		mate_lv[r["id"]] = start_lv(int(r["lv"]))
	signed = {}
	scouted = {}
	drafted_ids = {}
	scout_points = 0
	draft_pending = false
	draft_class = 0
	tips_seen = {}
	camp_played = false
	if p == "QB":
		stats = {"arm": 1, "accuracy": 1, "mobility": 1, "vision": 1}
	else:
		stats = {"speed": 1, "power": 1, "break_tackle": 1, "agility": 1}
	init_lineup()
	league_idx = 0
	history = []
	reset_extras()
	init_season()
	los_line.visible = true


# Controls help: hidden behind [H] so it doesn't cover the HUD (short hints like "Enter: next" always show)
var controls_src := ""
var controls_open := false


func set_controls(t: String) -> void:
	controls_src = t
	refresh_controls()


func refresh_controls() -> void:
	if controls == null:
		return
	if controls_src == "" or controls_src.length() < 60:
		controls.text = controls_src
	elif controls_open:
		var parts := PackedStringArray()
		for bit in controls_src.split("   "):
			if bit.strip_edges() != "":
				parts.append(bit.strip_edges())
		controls.text = "\n".join(parts) + "\n[H] Hide"
	elif controls_src.contains("Gate up north"):
		controls.text = "Next game: walk to the gate up north     [H] Controls"
	else:
		controls.text = "[H] Controls"


func toggle_controls_help() -> void:
	controls_open = not controls_open
	refresh_controls()


func field_controls() -> String:
	if career_pos == "QB":
		return "Move: WASD   Throw: 1-4 " + ("(pauses: pick pass + aim)" if throw_pick else "(tap = lob, hold = bullet)") + "   FIELD GENERAL: G   BALL CONTROL: Shift (ball in the air, once per game)   Run: 1 Spin  2 Truck   Skills: 5 6 7   Taunt: 8   Ult: 9   Camera: C   Snap: Enter   Team: M   Stats: K   Build: P   Tree: T"
	return "Move: WASD   Spin: 1   Truck: 2   Skills: 5 6 7   Taunt: 8   Ult: 9   Camera: C   Snap: Enter   Team: M   Stats: K   Build: P   Tree: T"


func skill_tree() -> Array:
	return QB_SKILL_TREE if career_pos == "QB" else SKILL_TREE


func start_camp() -> void:
	in_camp = true
	camp_played = true
	review_shown = false
	levelup_seen = false
	var m: Dictionary = (QB_CAMP_MOMENT if career_pos == "QB" else CAMP_MOMENT).duplicate()
	m["challenge"] = QB_CHALLENGES[2] if career_pos == "QB" else CHALLENGES[0]
	moments = [m]
	moment_idx = 0
	game_yards = 0
	game_tds = 0
	game_objectives = 0
	paint_field(opp_color())
	endzone_label.text = "TRAINING CAMP"
	setup_moment()


func setup_moment() -> void:
	cur = moments[moment_idx]
	los = 10.0 + float(cur["ball"])
	state = "pre_snap"
	pos = Vector2(los - 5.0, FIELD_W * 0.5)
	carrier_override = {}
	caught_by = ""
	receivers.clear()
	throw_target = {}
	qb_sacked = false
	qb_completed = false
	ai_carrier = false
	if rank("second_wind") > 0:
		haste_used = false   # Second Wind: Haste every play (otherwise once per drive)
	iron_t = 0.0
	haste_t = 0.0
	ai_dir = Vector2(1, 0)
	qb_long = false
	qb_scrambled = false
	if career_pos == "QB":
		pos = Vector2(los - 4.5, FIELD_W * 0.5)
	if cur.get("pass", false):
		pos = Vector2(los - 4.0, FIELD_W * 0.5 + 4.5)
	vel = Vector2.ZERO
	rb_down = false
	juke_cd = 0.0
	juke_timer = 0.0
	slow_timer = 0.0
	spin_cd = 0.0
	spin_timer = 0.0
	truck_window = 0.0
	truck_cd = 0.0
	truck_hit = false
	burst_timer = 0.0
	catch_grace = 0.0
	pass_state = ""
	if ball_node:
		ball_node.visible = false
	if target_ring:
		target_ring.visible = false
	stamina = 100.0
	sprinting = false
	play_time = 0.0
	broken = 0
	whiffs = 0
	for p in popups:
		(p["node"] as Node).queue_free()
	popups.clear()
	spawn_players()
	apply_star()
	apply_team_style()
	star_move_snap()
	after_spawn()

	los_line.position = Vector3(los, 0.015, FIELD_W * 0.5)
	if cur["goal"] == "first_down" and los + float(cur["dist"]) < GOAL_X:
		fd_line.position = Vector3(los + float(cur["dist"]), 0.015, FIELD_W * 0.5)
		fd_line.visible = true
	else:
		fd_line.visible = false

	update_camera(0.0, true)
	var intro := moment_text() + "\n\n[Enter] Snap the ball"
	if not in_camp:
		var head := "LEGENDS  %d  —  %d  %s        %s   ·   Drive %d of %d   ·   Play %d\n" % [home_score, away_score,
			opponent_name().split(" ")[1].to_upper(), period_name(), drive_num, DRIVES_PER_GAME, drive_play + 1]
		if sim_lines.size() > 0:
			head += "\n" + "\n".join(PackedStringArray(sim_lines)) + "\n"
		intro = head + "\n" + intro
	if in_camp and career_pos == "QB":
		intro = "TRAINING CAMP\nYou, one receiver, one cornerback.\nWatch your receiver's route and press 1 to throw when he's open.\n\n" + intro
	elif in_camp:
		intro = "TRAINING CAMP\nYou + one blocker vs one defender.\nStay behind your blocker, then beat your man.\n\n" + intro
	elif moment_idx == 0:
		var gl := ("WEEK %d of %d" % [week + 1, GAMES_PER_SEASON]) if playoff_stage == "" else ("PLAYOFF SEMIFINAL" if playoff_stage == "semi" else "CHAMPIONSHIP")
		var star := league_teams[opp_team_idx] as Dictionary
		intro = "SEASON %d  ·  %s  ·  %s\nvs %s (%d-%d)   ·   defense rating %d\nSTAR: #%d %s (%s) — way better than everyone else. Watch him.\n" % [season,
			LEAGUES[league_idx]["name"].to_upper(), gl, opponent_name(), int(star["w"]), int(star["l"]), int(opp_rating()),
			int(star["star_num"]), star["star"], star["star_role"]] + style_line() + "\n" + intro
		if season_note != "":
			intro = season_note + "\n\n" + intro
	last_intro = intro + game_intro_extras()
	show_center(last_intro)
	update_hud()
	# A new game (or a star move) opens with the star's cutaway FIRST: nothing else on screen until it's done
	if moment_idx == 0 and not in_camp and drill_kind == "" and not league_teams.is_empty() and not lab_mode:
		cutaway_lock = true   # no snapping until the star has said his piece
		center.hide()
		star_cutaway(false, Callable(self, "after_star_intro"))
		return
	if pending_move != "":
		cutaway_lock = true
		center.hide()
		star_cutaway(true, Callable(self, "after_star_move"))
		return
	if playcall_active() and cur_look != "":
		open_book()   # situation + play cards on one screen


## After the cutaways: bring back the play intro and the playbook.
func show_play_call() -> void:
	cutaway_lock = false
	if state != "pre_snap":
		return
	center.show()
	if playcall_active() and cur_look != "":
		open_book()


func after_star_move() -> void:
	if pending_move == "clone":
		reveal_clones()
	pending_move = ""
	show_play_call()


const SNAP_DELAY := 0.5   # seconds between calling the play and the snap
var snap_pending := false


## Play picked: close the book, show the call, snap half a second later.
func queue_snap() -> void:
	if snap_pending:
		return
	snap_pending = true
	close_book()
	if play_call != "":
		anime_banner(String(play_card.get("name", play_call)).to_upper(), Color(1.0, 0.85, 0.3))
	var go := func() -> void:
		if snap_pending and state == "pre_snap":
			snap()
		snap_pending = false
	get_tree().create_timer(SNAP_DELAY, true, false, true).timeout.connect(go)


func snap() -> void:
	snap_pending = false
	ult_used_play = false
	close_book()
	replay_frames.clear()
	rec_accum = 1.0
	on_snap()
	if career_pos == "RB" and drill_kind == "" and not in_camp:
		var handoff := func() -> void:
			if state == "play":
				give_ball(rb_fig)
		get_tree().create_timer(0.25).timeout.connect(handoff)
	state = "play"
	center.hide()


func advance() -> void:
	if state == "after_play" and not in_camp:
		drive_advance()
		return
	if state == "after_play":
		if not in_camp:
			sim_between(moment_idx == moments.size() - 1)
		moment_idx += 1
		if moment_idx < moments.size():
			setup_moment()
		else:
			finish_game()
	elif state == "game_over":
		go_to_town()


func next_game() -> void:
	if in_camp and not camp_played:
		start_camp()   # first trip to the Stadium: training camp
		return
	if in_camp:
		in_camp = false
		start_game()
		return
	season_note = ""
	if playoff_stage == "":
		week += 1
		if week < GAMES_PER_SEASON:
			opp_team_idx = my_opponent(week)
			game_num = week + 1
			start_game()
			return
		# Regular season over: who made the playoffs?
		var order := standings_order()
		var my_seed := order.find(0) + 1
		if my_seed <= 3:
			made_playoffs = true
			if my_seed == 1:
				# Bye: #2 and #3 play, you get the winner in the championship
				var w := sim_match(order[1], order[2])
				playoff_stage = "final"
				opp_team_idx = w
				season_note = "PLAYOFFS! You're the #1 my_seed and got a BYE.\n%s won the semifinal. Now it's the CHAMPIONSHIP." % league_teams[w]["name"]
			else:
				playoff_stage = "semi"
				opp_team_idx = order[2] if my_seed == 2 else order[1]
				season_note = "PLAYOFFS! You're the #%d my_seed. Semifinal vs #%d %s.\nWin it to face #1 %s in the championship." % [my_seed,
					3 if my_seed == 2 else 2, league_teams[opp_team_idx]["name"], league_teams[order[0]]["name"]]
			anime_banner("PLAYOFFS!", Color(1.0, 0.85, 0.2))
			start_game()
			return
		your_finish = "#%d, missed playoffs" % my_seed
		season_champion = sim_match(order[0], sim_match(order[1], order[2]))
		end_season("You finished #%d and missed the playoffs (top 3 only).\nYou stay in the %s." % [my_seed, LEAGUES[league_idx]["name"]])
		return
	if playoff_stage == "semi_won":
		var order2 := standings_order()
		playoff_stage = "final"
		opp_team_idx = order2[0]
		season_note = "CHAMPIONSHIP GAME vs #1 %s!" % league_teams[opp_team_idx]["name"]
		start_game()
		return
	# Playoffs are over (lost, or played the final)
	end_season(playoff_note)


## Wraps up a season: promotion if you made the playoffs, then the next season starts.
func end_season(note: String) -> void:
	if awards_done_season != season:
		show_awards(note)
		return
	var t := note
	if made_playoffs and league_idx < LEAGUES.size() - 1:
		league_idx += 1
		t += ("\n" if t != "" else "") + "PROMOTED to the %s!" % LEAGUES[league_idx]["name"]
		anime_banner("PROMOTED!", Color(1.0, 0.85, 0.2))
	elif made_playoffs:
		t += ("\n" if t != "" else "") + "You stay at the top: the Legends League."
	season += 1
	season_stats = {}
	if season > MAX_SEASONS:
		career_over()
		return
	init_season()
	season_note = "NEW SEASON %d  ·  %s\n%s" % [season, LEAGUES[league_idx]["name"], t]
	start_game()


## Starters get better by playing: +2 levels for a win, +1 for a loss (up to 99).
func mates_after_game(won: bool) -> String:
	if exhibition:
		return ""
	var gain := 2 if won else 1
	var seen := {}
	for slot in lineup:
		var pid := String(lineup[slot])
		if pid == "you" or pid == "" or seen.has(pid):
			continue
		seen[pid] = true
		mate_lv[pid] = mini(mate_lvl(pid) + gain, MAX_MATE_LEVEL)
	return "Your starters gained +%d level%s.\n" % [gain, "" if gain == 1 else "s"]


func finish_game() -> void:
	state = "game_over"
	if game_live:
		game_live = false
		add_xp(game_xp_bank)   # now the whole game's XP lands at once
		game_xp_bank = 0
	if in_camp:
		add_xp(50)
		gold += 100
		center_body = "TRAINING CAMP COMPLETE  (+50 XP, +100 gold)\n\nHead into Hearthfield to meet your teammates.\nSeason 1 opens against the %s.\n" % opponent_name()
		refresh_center()
		update_hud()
		return
	var ot := ""
	if home_score == away_score:
		# Overtime: one sudden-death drive
		if randf() < 0.55:
			score_pts("home", 3, 5, 0.0, "LEGENDS walk-off OT field goal")
			ot = "  (OT field goal!)"
		else:
			score_pts("away", 3, 5, 0.0, "%s OT field goal" % opp_abbr())
			ot = "  (lost in OT)"
	var won := home_score > away_score
	games_played += 1
	merge_stats()
	record_week_result(won)
	var t := "FINAL:  LEGENDS %d  —  %d  %s%s\n\n" % [home_score, away_score, opponent_name().to_upper(), ot]
	var earned_gold := 0
	if won:
		game_wins += 1
		earned_gold = 100 + maxi(game_yards, 0)
		t += "WIN!  (+150 XP, +%d gold)\n" % earned_gold
		add_xp(150)
	else:
		earned_gold = 40 + maxi(game_yards, 0) / 2
		t += "Loss. (+40 XP, +%d gold)\n" % earned_gold
		add_xp(40)
	gold += earned_gold
	t += mates_after_game(won)
	if not exhibition:
		scout_points = mini(scout_points + 1, 3)
		if playoff_stage == "" and my_w() + my_l() >= GAMES_PER_SEASON and not draft_pending and draft_class != season:
			draft_pending = true
			draft_class = season
			t += "DRAFT DAY! The regular season is over. Visit Scout Ortega to draft a prospect.\n"
		t += "+1 scouting trip (visit Scout Ortega in town).\n"
	t += post_game_extras(won)
	best_game_yards = maxi(best_game_yards, game_yards)
	check_recruits()
	prep_bonus = 0.0   # practice boost was for this game
	t += "Objectives hit: %d / %d\n" % [game_objectives, moments.size()]
	t += "\n" + week_summary(won)
	t += "\nCareer record: %d win%s     ·     Press K for stats & standings\n" % [game_wins, "" if game_wins == 1 else "s"]
	last_box = t
	center_body = t
	update_hud()
	show_box_score()


func career_over() -> void:
	state = "career_over"
	var total := 0
	for k in stat_keys():
		total += int(stats[k])
	delete_save()
	show_center("CAREER OVER\n\nYou finished at Level %d with %d wins.\nTotal stat rating: %d\n\n(World rankings coming soon!)" % [level, game_wins, total])


# ================================================================== input

func _input(event: InputEvent) -> void:
	if state == "settings":
		settings_mouse(event)
		return
	if fg_active:
		fg_mouse(event)
		return
	if tp_active:
		tp_mouse(event)
		return
	if pass_state == "ball_ctrl" and event is InputEventMouseMotion:
		# Mouse flies the ball: left/right turns it, up/down raises and lowers it
		bc_mouse = true
		bc_mouse_d += (event as InputEventMouseMotion).relative
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if state != "town" or hub_root == null or not hub_root.visible:
		return
	for h in hub_hits:
		var r: Rect2 = h[0]
		if r.has_point(mb.position):
			get_viewport().set_input_as_handled()
			var cb: Callable = h[1]
			cb.call()
			return


func _unhandled_input(event: InputEvent) -> void:
	var ke := event as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	var k: int = ke.physical_keycode
	# Number pad works the same as the number row
	if k >= KEY_KP_0 and k <= KEY_KP_9:
		k = KEY_0 + (k - KEY_KP_0)
	elif k == KEY_KP_ENTER:
		k = KEY_ENTER
	if state == "settings":
		settings_input(k)
		return
	if fg_active:
		fg_input(k)
		return
	if tp_active:
		tp_input(k)
		return
	if k == KEY_G and state == "play" and career_pos == "QB":
		fg_open()
		return
	if k == KEY_SHIFT and state == "play" and career_pos == "QB" and pass_state == "qb_air":
		bc_start()
		return
	if lab_mode and k == KEY_ESCAPE and state in ["pre_snap", "after_play"]:
		end_lab()
		return
	if k == KEY_ESCAPE and state in ["menu", "town", "pre_snap", "after_play"]:
		open_settings()
		return
	if k == KEY_H and state not in ["menu", "name_entry"]:
		toggle_controls_help()
		return
	# Testing cheats: only in debug builds (running from the editor), never in an exported game
	if k == KEY_F4 and OS.is_debug_build():
		# debug: toggle the jersey-number decals to measure their cost
		var on := true
		for dn in get_tree().get_nodes_in_group("jersey_decal"):
			(dn as Node3D).visible = not (dn as Node3D).visible
			on = (dn as Node3D).visible
		print("PERF decals now ", "ON" if on else "OFF", " count=", get_tree().get_nodes_in_group("jersey_decal").size())
		return
	if k == KEY_G and ke.ctrl_pressed and ke.shift_pressed and OS.is_debug_build():
		toggle_god_mode()   # Ctrl+Shift+G, so it can't be hit by accident
		return
	if k == KEY_9 and state != "play" and OS.is_debug_build():   # 9 is the Ultimate during a play
		toggle_max_stats()
		return
	if state == "menu":
		menu_key(k)
		return
	if state == "league_pick":
		if k >= KEY_1 and k < KEY_1 + LEAGUES.size():
			pick_league(k - KEY_1)
		elif k == KEY_ESCAPE or k == KEY_BACKSPACE:
			close_league_pick()
			show_menu()
		return
	if state == "town" and hub_key_blocked(k):
		return
	if features_input(k):
		return
	if state == "tree":
		var nb := skill_tree().size()
		match k:
			KEY_W, KEY_UP:
				tree_move(0, -1)
			KEY_S, KEY_DOWN:
				tree_move(0, 1)
			KEY_A, KEY_LEFT:
				tree_move(-1, 0)
			KEY_D, KEY_RIGHT:
				tree_move(1, 0)
			KEY_Q:
				tree_sel_b = (tree_sel_b - 1 + nb) % nb
				tree_sel_n = first_open_node(tree_sel_b)
				refresh_tree()
			KEY_E:
				tree_sel_b = (tree_sel_b + 1) % nb
				tree_sel_n = first_open_node(tree_sel_b)
				refresh_tree()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				buy_selected()
			KEY_R:
				respec()
			KEY_T, KEY_ESCAPE:
				close_tree()
			_:
				if k >= KEY_1 and k <= KEY_3:
					buy_perk(k - KEY_1)
		return
	if state == "build":
		match k:
			KEY_W, KEY_UP:
				build_sel = maxi(build_sel - 1, 0)
				refresh_build()
			KEY_S, KEY_DOWN:
				build_sel = mini(build_sel + 1, stat_keys().size() - 1)
				refresh_build()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_D, KEY_RIGHT:
				spend_point(build_sel)
				refresh_build()
			KEY_P, KEY_ESCAPE:
				close_build()
			_:
				if k >= KEY_1 and k <= KEY_4:
					build_sel = k - KEY_1
					spend_point(build_sel)
					refresh_build()
		return
	if k == KEY_P and state in ["town", "after_play", "game_over", "pre_snap"]:
		open_build()
		return
	if state == "team":
		match k:
			KEY_W, KEY_UP:
				team_card -= 1
				team_msg = ""
				refresh_team()
			KEY_S, KEY_DOWN:
				team_card += 1
				team_msg = ""
				refresh_team()
			KEY_A, KEY_LEFT:
				team_group = (team_group - 1 + DEPTH_GROUPS.size()) % DEPTH_GROUPS.size()
				team_card = 0
				team_mark = -1
				team_msg = ""
				refresh_team()
			KEY_D, KEY_RIGHT:
				team_group = (team_group + 1) % DEPTH_GROUPS.size()
				team_card = 0
				team_mark = -1
				team_msg = ""
				refresh_team()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				team_select()
			KEY_U:
				team_upgrade()
			KEY_M, KEY_ESCAPE:
				close_team()
		return
	if state == "stats":
		if k >= KEY_1 and k <= KEY_6:
			stats_tab = k - KEY_1
			refresh_stats()
		elif k == KEY_K or k == KEY_ESCAPE:
			close_stats()
		return
	if state == "practice_menu":
		practice_input(k)
		return
	if state == "scout":
		if k == KEY_LEFT or k == KEY_A or k == KEY_Q:
			scout_tab_move(-1)
		elif k == KEY_RIGHT or k == KEY_D:
			scout_tab_move(1)
		elif k == KEY_UP or k == KEY_W:
			scout_move(-1)
		elif k == KEY_DOWN or k == KEY_S:
			scout_move(1)
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			scout_act(scout_sel)
		elif k == KEY_E or k == KEY_ESCAPE:
			close_scout()
		return
	if state == "shop":
		match k:
			KEY_W, KEY_UP:
				shop_sel = (shop_sel - 1 + shop_list().size()) % shop_list().size()
				shop_msg = ""
				refresh_shop()
			KEY_S, KEY_DOWN:
				shop_sel = (shop_sel + 1) % shop_list().size()
				shop_msg = ""
				refresh_shop()
			KEY_A, KEY_LEFT:
				shop_jump(-1)
			KEY_D, KEY_RIGHT:
				shop_jump(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_E, KEY_SPACE:
				shop_action()
			KEY_ESCAPE, KEY_Q:
				close_shop()
		return
	if k == KEY_T and state in ["town", "after_play", "game_over", "pre_snap"]:
		open_tree()
		return
	if k == KEY_M and state == "locker":
		close_locker()
		open_team()
		return
	if k == KEY_M and state in ["town", "after_play", "game_over", "pre_snap"]:
		open_team()
		return
	if k == KEY_K and state in ["town", "after_play", "game_over", "pre_snap"]:
		open_stats()
		return
	if state == "town" and k == KEY_TAB:
		hub_focus = "menu" if hub_focus == "map" else "map"
		hub_dirty = true
		return
	if state == "town" and hub_focus == "menu":
		if k == KEY_UP or k == KEY_W:
			hub_menu_sel = (hub_menu_sel - 1 + HUB_MENU.size()) % HUB_MENU.size()
			hub_dirty = true
		elif k == KEY_DOWN or k == KEY_S:
			hub_menu_sel = (hub_menu_sel + 1) % HUB_MENU.size()
			hub_dirty = true
		elif k == KEY_RIGHT or k == KEY_D or k == KEY_ESCAPE:
			hub_focus = "map"
			hub_dirty = true
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_E:
			if String(HUB_MENU[hub_menu_sel][1]) == "MAP":
				hub_focus = "map"
				hub_dirty = true
			else:
				hub_menu(String(HUB_MENU[hub_menu_sel][1]))
		return
	if state == "town":
		if k == KEY_E or k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			hub_go(hub_sel)
		elif k == KEY_UP or k == KEY_W:
			hub_move(Vector2(0, -1))
		elif k == KEY_DOWN or k == KEY_S:
			hub_move(Vector2(0, 1))
		elif k == KEY_LEFT or k == KEY_A:
			hub_move(Vector2(-1, 0))
		elif k == KEY_RIGHT or k == KEY_D:
			hub_move(Vector2(1, 0))
		elif k == KEY_I:
			open_gear()
		elif k == KEY_L:
			open_locker()
		return
	if state == "locker":
		var n := maxi(locker_people().size(), 1)
		if k == KEY_LEFT or k == KEY_A:
			locker_sel = (locker_sel - 1 + n) % n
			refresh_locker()
		elif k == KEY_RIGHT or k == KEY_D:
			locker_sel = (locker_sel + 1) % n
			refresh_locker()
		elif k == KEY_UP or k == KEY_W:
			locker_sel = maxi(locker_sel - 6, 0)
			refresh_locker()
		elif k == KEY_DOWN or k == KEY_S:
			locker_sel = mini(locker_sel + 6, n - 1)
			refresh_locker()
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			locker_talk()
		elif k == KEY_E or k == KEY_ESCAPE:
			close_locker()
		return
	if state == "gear":
		var n2 := maxi(gear_owned().size(), 1)
		if k == KEY_UP or k == KEY_W:
			gear_sel = (gear_sel - 1 + n2) % n2
			refresh_gear()
		elif k == KEY_DOWN or k == KEY_S:
			gear_sel = (gear_sel + 1) % n2
			refresh_gear()
		elif k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			gear_toggle()
		elif k == KEY_I or k == KEY_E or k == KEY_ESCAPE:
			close_gear()
		return
	if state == "dialog":
		var did: String = String((dialog_mate["data"] as Dictionary)["id"]) if not dialog_mate.is_empty() else ""
		if k == KEY_1:
			dialog_line += 1
			show_dialog()
		elif (k == KEY_2 or k == KEY_3) and BOND_CHARS.has(did):
			hang_out(did)   # options are numbered in order: 1 talk, 2 hang out
		elif k == KEY_2 and not BOND_CHARS.has(did):
			try_upgrade()
		elif k == KEY_E or k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_ESCAPE:
			close_dialog()
		return
	if k == KEY_C:
		cam_mode = 1 - cam_mode
		return
	match state:
		"pre_snap":
			if cutaway_lock:
				if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
					skip_cutaway()
				return
			if snap_pending:
				return
			if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
				if playcall_active() and cur_look != "" and not book_open:
					open_book()
				elif book_open:
					queue_snap()   # with the book open, Enter = let the coach call it
				else:
					snap()
		"play":
			if ult_freeze or pass_state == "ball_ctrl":
				return   # frozen for the ultimate cutaway / flying the ball
			if career_pos == "QB" and pass_state == "qb_pocket" and k >= KEY_1 and k <= KEY_4:
				if throw_pick:
					tp_open(k - KEY_1 + 1)
				else:
					start_throw_charge(k - KEY_1 + 1)
				return
			if ai_carrier:
				return   # your receiver is running it himself
			if try_ability(k):
				return
			# 1 / 2 are throws in the pocket, spin / truck once you're running with it
			if k == KEY_1 or k == KEY_SEMICOLON or k == KEY_E:   # (juke removed: it was too strong)
				try_spin()
			elif k == KEY_2 or k == KEY_BRACKETLEFT or k == KEY_B:
				try_truck()
		"after_play", "game_over":
			if k >= KEY_1 and k <= KEY_4:
				spend_point(k - KEY_1)
			elif k == KEY_ENTER or k == KEY_KP_ENTER:
				advance()


func key_down(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)


## Movement is relative to the camera: W/Up always moves "into the screen".
func read_move_input() -> Vector2:
	var f_in := 0.0
	var r_in := 0.0
	if key_down(KEY_W, KEY_UP):
		f_in += 1.0
	if key_down(KEY_S, KEY_DOWN):
		f_in -= 1.0
	if key_down(KEY_D, KEY_RIGHT):
		r_in += 1.0
	if key_down(KEY_A, KEY_LEFT):
		r_in -= 1.0
	var b := cam.global_transform.basis
	var fwd := Vector2(-b.z.x, -b.z.z).normalized()
	var right := Vector2(b.x.x, b.x.z).normalized()
	var dir := fwd * f_in + right * r_in
	if dir.length() > 1.0:
		dir = dir.normalized()
	return dir


# ================================================================== the play

var perf_us := 0          # script time spent in _process (debug readout)
var perf_feat_us := 0


func _process(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	features_process(delta)
	perf_feat_us = Time.get_ticks_usec() - t0
	update_score_bug()
	_process_rest(delta)
	perf_us = Time.get_ticks_usec() - t0


func _process_rest(delta: float) -> void:
	# Anime speed lines: kick in when you're flying
	var want_lines := 0.0
	if state == "play":
		want_lines = clampf((vel.length() - 7.3) / 4.0, 0.0, 1.0)
		if burst_timer > 0.0:
			want_lines = maxf(want_lines, 0.8)
	speed_amt = lerpf(speed_amt, want_lines, minf(1.0, delta * 4.0))
	speed_mat.set_shader_parameter("intensity", speed_amt)
	flash_rect.color.a = maxf(flash_rect.color.a - delta * 3.0, 0.0)
	if state == "play":
		update_play(delta)
	if menu_root:
		menu_root.visible = state == "menu"
	if state == "cutscene":
		cutscene_process(delta)
	if state == "story":
		update_town(delta)
	if state == "replay":
		replay_process(delta)
	if state == "town" or state == "dialog" or state == "scout" or state == "bonds" or state == "practice_menu":
		update_town(delta)
	else:
		sync_figures(delta)
	update_camera(delta, false)
	for p in popups:
		p["t"] = float(p["t"]) - delta
		var l: Label3D = p["node"]
		l.position.y += delta * 1.3
		l.modulate.a = clampf(float(p["t"]), 0.0, 1.0)
		l.scale = l.scale.lerp(Vector3.ONE, clampf(delta * 10.0, 0.0, 1.0))
		if float(p["t"]) <= 0.0:
			l.queue_free()
	popups = popups.filter(func(p): return float(p["t"]) > 0.0)
	controls.reset_size()
	controls.position = Vector2(get_viewport().get_visible_rect().size.x - controls.size.x - 16.0, 12.0)
	if gui_root and gui_root.visible:
		controls.position.y = 92.0   # sit under the scoreboard
	# Full-screen menus have their own key hints along the bottom; the corner hint only overlapped their frame
	controls.visible = controls.text != "" and not dialog_label.visible and not (state in ["town", "practice_menu",
		"shop", "tree", "build", "team", "stats", "settings", "levelup"])
	if speaker_plate and speaker_plate.visible and not dialog_label.text.begins_with("\n"):
		speaker_plate.visible = false   # the box is showing something other than a cutscene line
	if center.visible:
		center.position = (get_viewport().get_visible_rect().size - center.size) * 0.5
	var vps := get_viewport().get_visible_rect().size
	for pnl in [tree_panel, team_panel, shop_panel, stats_panel, build_panel, awards_panel]:
		if pnl and pnl.visible:
			# Shrink big menus to fit the window, then center them
			var fit := minf(1.0, minf((vps.y - 16.0) / maxf(pnl.size.y, 1.0), (vps.x - 16.0) / maxf(pnl.size.x, 1.0)))
			pnl.scale = Vector2(fit, fit)
			pnl.position = ((vps - pnl.size * fit) * 0.5).max(Vector2(4, 4))
	features_late(delta)


func update_camera(delta: float, snap_now: bool) -> void:
	var p3 := Vector3(pos.x, 0.0, pos.y)
	var want_pos: Vector3
	var want_look: Vector3
	if state == "cutscene":
		cutscene_camera(delta)
		return
	if shock_camera():
		return
	if fg_camera():
		return
	if state == "replay":
		# Broadcast angle from the sideline, a little behind the ball carrier
		want_pos = replay_focus + Vector3(-6.0, 4.2, 9.5)
		want_look = replay_focus + Vector3(2.5, 0.8, 0.0)
	elif state == "menu":
		# Slow orbit that stays inside the bowl (a circle this wide went behind the stands)
		var tm := Time.get_ticks_msec() * 0.00008
		want_pos = Vector3(60.0 + cos(tm) * 44.0, 14.0, 26.65 + sin(tm) * 17.0)
		want_look = Vector3(60.0, 2.0, 26.65)
	elif pass_state == "ball_ctrl" and state == "play":
		# Chase cam: right behind the ball, looking where it's going
		var b3 := ball_node.position
		var bd := Vector3(bc_dir.x, 0.0, bc_dir.y)
		want_pos = Vector3(b3.x, 0.0, b3.z) - bd * 6.5 + Vector3(0, 3.4 + b3.y * 0.4, 0)
		want_look = b3 + bd * 6.0 + Vector3(0, -0.4, 0)
	elif (state == "pre_snap" or pass_state == "qb_pocket" or pass_state == "qb_air") and career_pos == "QB" and cam_mode == 0:
		want_pos = p3 + Vector3(-12.0, 9.5, 0.0)
		want_look = p3 + Vector3(12.0, 0.0, 0.0)
	elif state in ["town", "dialog", "scout", "bonds", "event", "notice", "drillmenu", "story"] or (state in ["shop", "tree", "team", "build", "stats"] and not figures_root.visible):
		var tp := TOWN_ORIGIN + Vector3(town_pos.x, 0.0, town_pos.y)
		want_pos = tp + Vector3(0.0, 7.0, 9.5)
		want_look = tp + Vector3(0.0, 1.2, 0.0)
		if state == "dialog":
			want_pos = tp + Vector3(2.5, 3.2, 5.0)
	elif celebrate_t > 0.0 and state == "after_play" and celebrate_kind == "dance" and not rb_fig.is_empty():
		# Close-up in front of Josh, slowly circling while he dances
		var hr := (rb_fig["root"] as Node3D)
		var hp := hr.global_position
		var fwd := Vector3(cos(hr.rotation.y), 0.0, -sin(hr.rotation.y))
		var side := Vector3(fwd.z, 0.0, -fwd.x)
		var sw := sin(celebrate_t * 0.5) * 0.9
		want_pos = hp + (fwd * cos(sw) + side * sin(sw)) * 3.4 + Vector3(0.0, 1.5, 0.0)
		want_look = hp + Vector3(0.0, 1.05, 0.0)
	elif celebrate_t > 0.0 and state == "after_play":
		var ca := celebrate_t * 0.9
		want_pos = p3 + Vector3(-cos(ca) * 6.5, 2.4, sin(ca) * 6.5)
		want_look = p3 + Vector3(0.0, 1.2, 0.0)
	elif cam_mode == 0:
		want_pos = p3 + Vector3(-8.0, 4.6, 0.0)
		want_look = p3 + Vector3(7.0, 0.8, 0.0)
	else:
		want_pos = Vector3(pos.x - 2.0, 16.0, FIELD_W + 19.0)
		want_look = Vector3(pos.x + 2.0, 0.0, clampf(pos.y, 12.0, FIELD_W - 12.0))
	var k := 1.0 if snap_now else minf(1.0, delta * 5.0)
	cam.position = cam.position.lerp(want_pos, k)
	cam_look = cam_look.lerp(want_look, k)
	cam.look_at(cam_look, Vector3.UP)
	if cam_shake > 0.0:
		cam_shake = maxf(cam_shake - delta, 0.0)
		var amp := cam_shake * 0.6
		cam.position += Vector3(randf_range(-amp, amp), randf_range(-amp, amp), randf_range(-amp, amp))


func run_speed() -> float:
	# Yards per second, always at full sprint.
	# Level 1 is still slower than the defensive backs.
	var spd := 7.0 + stat_val("speed") * 0.06
	if taunt_t > 0.0 and state == "play":
		spd *= 0.6   # high-stepping: show-off speed, not real speed
	if haste_t > 0.0:
		spd *= haste_mult()
	if ki_aura_t > 0.0 and rank("super_aura") > 0:
		spd *= 1.15
	if burst_timer > 0.0:
		spd *= 1.25
	spd *= speed_mult_extra()
	return spd * 1.6 if god_mode else spd


func update_play(delta: float) -> void:
	play_time += delta
	record_frame(delta)
	if not in_camp and drill_kind == "":
		quarter_clock = maxf(quarter_clock - delta, 0.0)
	update_throw_charge(delta)
	taunt_cd = maxf(taunt_cd - delta, 0.0)
	catch_grace = maxf(catch_grace - delta, 0.0)
	if drill_kind != "" and drill_update(delta):
		return
	juke_cd = maxf(juke_cd - delta, 0.0)
	slow_timer = maxf(slow_timer - delta, 0.0)

	spin_cd = maxf(spin_cd - delta, 0.0)
	truck_cd = maxf(truck_cd - delta, 0.0)
	burst_timer = maxf(burst_timer - delta, 0.0)
	if truck_window > 0.0:
		truck_window -= delta
		if truck_window <= 0.0 and not truck_hit:
			slow_timer = maxf(slow_timer, 0.3)   # lunged at nothing: lose a step
			popup(pos, "TOO EARLY", Color(1.0, 0.75, 0.4))

	var input := ai_carrier_input(delta) if ai_carrier else read_move_input()
	if pass_state == "ball_ctrl":
		input = Vector2.ZERO   # WASD is flying the ball, not moving the QB
	sprinting = false   # you're always running full speed now

	var max_spd := run_speed()
	if sprinting:
		max_spd *= SPRINT_MULT
	if slow_timer > 0.0:
		max_spd *= 0.45
	if juke_timer > 0.0:
		juke_timer -= delta
		vel = juke_vel
	elif spin_timer > 0.0:
		# Spinning: keep drifting forward, a bit slower
		spin_timer -= delta
		vel = vel.move_toward(vel.normalized() * run_speed() * 0.6, 30.0 * delta)
	else:
		# Agility = how quickly you can change direction.
		var accel := 16.0 + stat_val("agility") * 0.5
		if sprinting:
			accel *= 0.6
		vel = vel.move_toward(input * max_spd, accel * delta)
	pos += vel * delta

	for d in defenders:
		update_defender(d, delta)
	for ol in linemen:
		if ol.get("lead", false):
			update_lead_blocker(ol, delta)
		else:
			update_lineman(ol, delta)
	resolve_collisions()
	update_abilities(delta)

	if pos.x >= GOAL_X:
		end_play("td")
		return
	if pos.y < 0.0 or pos.y > FIELD_W:
		end_play("out")
		return
	if pos.x <= 0.0:
		end_play("out")   # ran out the back of your own end zone
		return

	if career_pos == "QB":
		update_receivers(delta)
		if pass_state == "qb_pocket" and pos.x > los:
			pass_state = "scramble"
			qb_scrambled = true
			popup(pos, "SCRAMBLE!", Color(0.5, 1.0, 0.5))
	if pass_state != "":
		update_pass(delta)
		if state != "play":
			return
	for d in defenders:
		if pass_state == "waiting" or pass_state == "in_air" or pass_state == "qb_air" or pass_state == "ball_ctrl":
			break   # no tackling before the catch
		if catch_grace > 0.0:
			break   # just caught it: a moment to tuck the ball and make a move
		if spin_timer > 0.0:
			break   # mid-spin: hits slide off you
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		if pos.distance_to(d["pos"]) < 0.95:
			if truck_window > 0.0 and not truck_hit:
				if do_truck(d):
					continue
			tackle_attempt(d)
			if state != "play":
				return


## Offensive lineman AI.
## locked: engaged with a defender, staying between him and you while he tries to drive through.
## beat:   just got shed, stumbles for a moment.
## seek:   looks for the nearest free defender near him and picks him up.
## climb:  (center) heads to the second level to block a linebacker.
func update_lineman(ol: Dictionary, delta: float) -> void:
	var op: Vector2 = ol["pos"]
	ol["vel"] = Vector2.ZERO
	var st: String = ol["state"]
	match st:
		"locked":
			var d: Dictionary = ol["target"]
			if float(d["blocked"]) > 0.0 and float(d["stun"]) <= 0.0:
				var dp: Vector2 = d["pos"]
				var to_rb := (pos - dp).normalized()
				# The defender slowly drives the blocker back toward the runner
				var push := to_rb * float(ol["give"]) * delta
				dp += push
				d["pos"] = dp
				d["face"] = to_rb
				var np := dp + to_rb * 0.85
				ol["vel"] = (np - op) / maxf(delta, 0.0001)
				ol["pos"] = np
				ol["face"] = dp - np
			else:
				ol["state"] = "beat"
				ol["timer"] = 0.45
		"beat":
			ol["timer"] = float(ol["timer"]) - delta
			if float(ol["timer"]) <= 0.0:
				ol["state"] = "seek"
		"screen_go":
			# Run out to the screen side, then pick up whoever comes at the back
			var sp: Vector2 = ol["spot"]
			var np3 := op.move_toward(sp, 6.5 * delta)
			ol["vel"] = (np3 - op) / maxf(delta, 0.0001)
			ol["pos"] = np3
			ol["face"] = Vector2(1, 0)
			if np3.distance_to(sp) < 0.6:
				ol["state"] = "seek"
		"seek", "climb":
			if play_time < float(ol.get("start", 0.0)):
				return
			var tgt: Dictionary = ol.get("target", {}) if st == "climb" else find_block_target(op)
			if tgt.is_empty() or float(tgt["stun"]) > 0.0 or float(tgt["blocked"]) > 0.0:
				if st == "climb":
					ol["state"] = "seek"
				return
			var tp: Vector2 = tgt["pos"]
			var np2 := op.move_toward(tp, 6.0 * delta)
			ol["vel"] = (np2 - op) / maxf(delta, 0.0001)
			ol["pos"] = np2
			if np2.distance_to(tp) < 1.0:
				lock_block(ol, tgt, randf_range(0.9, 1.6) + float(ol.get("bonus", 0.0)))
				popup(tp, "BLOCK!", Color(0.5, 0.75, 1.0))


func lock_block(ol: Dictionary, d: Dictionary, hold: float) -> void:
	ol["state"] = "locked"
	ol["target"] = d
	ol["give"] = randf_range(0.3, 0.9)
	d["blocked"] = hold + 0.2 * rank("hole_reader")


func find_block_target(op: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 3.5
	for d in defenders:
		if float(d["blocked"]) > 0.0 or float(d["stun"]) > 0.0:
			continue
		var dp: Vector2 = d["pos"]
		var dd := dp.distance_to(op)
		if dd < best_d:
			best_d = dd
			best = d
	return best


## Training-camp lead blocker: runs at the defender and holds him up for a moment.
func update_lead_blocker(ol: Dictionary, delta: float) -> void:
	var d: Dictionary = ol["def"]
	var op: Vector2 = ol["pos"]
	ol["vel"] = Vector2.ZERO
	if ol["engaged"]:
		if float(d["blocked"]) > 0.0:
			var dp0: Vector2 = d["pos"]
			var to_rb := (pos - dp0).normalized()
			d["face"] = to_rb
			ol["pos"] = dp0 + to_rb * 0.85
			ol["face"] = -to_rb
			ol["locked_now"] = true
		else:
			ol["locked_now"] = false
		return
	if play_time < 0.15:
		return
	var dp: Vector2 = d["pos"]
	var np := op.move_toward(dp, 9.0 * delta)
	ol["vel"] = (np - op) / maxf(delta, 0.0001)
	ol["pos"] = np
	if np.distance_to(dp) < 1.1 and float(d["stun"]) <= 0.0:
		ol["engaged"] = true
		d["blocked"] = float(ol.get("hold", randf_range(0.9, 1.5)))
		popup(dp, "BLOCKED!", Color(0.5, 0.75, 1.0))


func update_defender(d: Dictionary, delta: float) -> void:
	d["vel"] = Vector2.ZERO
	if float(d["blocked"]) > 0.0:
		d["blocked"] = float(d["blocked"]) - delta
		return
	if float(d["stun"]) > 0.0:
		d["stun"] = float(d["stun"]) - delta
		var kb: Vector2 = d.get("kb", Vector2.ZERO)
		if kb.length() > 0.05:
			d["pos"] = (d["pos"] as Vector2) + kb * delta
			d["kb"] = kb.move_toward(Vector2.ZERO, 12.0 * delta)
		return
	if play_time < float(d["delay"]):
		return
	var dp: Vector2 = d["pos"]
	var spd: float = d["spd"]
	spd *= def_speed_mult(d)
	var dist := dp.distance_to(pos)
	var lead := clampf(dist / spd, 0.0, 1.2) * 0.7
	var target := pos + vel * lead
	if career_pos == "QB":
		if pass_state == "qb_pocket" and d.has("cover"):
			# Man coverage: mirror the receiver's moves and jump his route,
			# staying a little over the top (deep safety keeps more cushion)
			var r: Dictionary = d["cover"]
			var rp: Vector2 = r["pos"]
			var rv: Vector2 = r.get("vel", Vector2.ZERO)
			var cush: float = d.get("cushion", 1.0)
			# Loose teams trail and give a big cushion; elite teams mirror and jump routes
			var tight := lerpf(0.25, 0.95, cov_skill)
			var give := lerpf(2.2, 0.6, cov_skill)
			target = rp + rv * (0.35 * tight) + Vector2(give if cush < 3.0 else cush * 0.8, 0.0)
			spd *= lerpf(0.86, 1.03, cov_skill)
			if float(d.get("stumble", 0.0)) > 0.0:
				d["stumble"] = float(d["stumble"]) - delta
				spd *= 0.35   # bit on the route break
		elif pass_state == "ball_ctrl":
			# Everyone hunts the ball you're flying
			target = bc_pos + bc_dir * 1.2
			spd *= lerpf(1.0, 1.15, cov_skill) if dp.distance_to(bc_pos) < 6.0 else 0.95
		elif pass_state == "qb_air":
			# Everyone breaks on the ball; the closest guys burst to it (better teams react faster)
			target = ball_to
			var to_ball := dp.distance_to(ball_to)
			spd *= lerpf(1.08, 1.2, cov_skill) if to_ball < lerpf(3.0, 6.0, cov_skill) else lerpf(0.95, 1.05, cov_skill)
		elif pass_state == "qb_pocket" and rank("pocket_presence") > 0:
			spd *= 1.0 - 0.07 * rank("pocket_presence")
	target = def_target_mod(d, target)
	var np := dp.move_toward(target, spd * delta)
	d["vel"] = (np - dp) / maxf(delta, 0.0001)
	d["pos"] = np


func sync_figures(delta: float) -> void:
	if state == "replay":
		return
	if rb_fig.is_empty():
		return
	animate_fig(rb_fig, pos, vel, rb_down, delta)
	if spin_timer > 0.0:
		var prog := clampf(1.0 - spin_timer / SPIN_TIME, 0.0, 1.0)
		(rb_fig["root"] as Node3D).rotation.y = spin_base_yaw - prog * TAU
	if truck_window > 0.0:
		var rb_body: Node3D = rb_fig["body"]
		rb_body.rotation.z = lerpf(rb_body.rotation.z, -0.6, minf(1.0, delta * 20.0))
	update_move_ui()
	var juke_ready := state == "play" and spin_cd <= 0.0
	var rc := Color(0.3, 1.0, 1.0) if juke_ready else Color(1.0, 0.8, 0.2)
	rb_ring_mat.albedo_color = rc
	for d in defenders:
		var down := float(d["stun"]) > 0.0
		var blk := float(d["blocked"]) > 0.0 and state != "pre_snap"
		animate_fig(d["fig"], d["pos"], d["vel"], down, delta, blk, d.get("face", Vector2(-1, 0)))
		if d.has("air_h"):   # launched by the Shockwave
			var droot: Node3D = (d["fig"] as Dictionary)["root"]
			var av := float(d.get("air_v", 0.0)) - 20.0 * delta
			var ah := float(d["air_h"]) + av * delta
			if ah <= 0.0:
				d.erase("air_h")
				d.erase("air_v")
				droot.position.y = 0.0
				droot.rotation.z = 0.0
				dust(d["pos"], 6, 1.1)
			else:
				d["air_v"] = av
				d["air_h"] = ah
				droot.position.y = ah
				droot.rotation.z = clampf(droot.rotation.z - delta * 7.0, -1.3, 0.0)
	if not qb_fig.is_empty():
		animate_fig(qb_fig, qb_pos, Vector2.ZERO, false, delta)
	for r in receivers:
		animate_fig(r["fig"], r["pos"], r["vel"], false, delta)
		(r["tag"] as Label3D).position = Vector3((r["pos"] as Vector2).x, 3.2, (r["pos"] as Vector2).y)
		(r["tag"] as Label3D).visible = pass_state == "qb_pocket" or state == "pre_snap"
		if pass_state == "qb_pocket":
			var sep := 99.0
			for dd in defenders:
				if float(dd["stun"]) > 0.0 or float(dd["blocked"]) > 0.0:
					continue
				sep = minf(sep, (dd["pos"] as Vector2).distance_to(r["pos"]))
			var cr := lerpf(1.3, 2.1, cov_skill)
			var oc := Color(0.35, 1.0, 0.4) if sep > cr + 1.2 else (Color(1.0, 0.85, 0.2) if sep > cr * 0.7 else Color(1.0, 0.3, 0.25))
			(r["tag"] as Label3D).modulate = oc
		else:
			(r["tag"] as Label3D).modulate = Color.WHITE
	for ol in linemen:
		var locked: bool = (ol.get("state", "") == "locked" or ol.get("locked_now", false)) and state != "pre_snap"
		animate_fig(ol["fig"], ol["pos"], ol.get("vel", Vector2.ZERO), false, delta, locked, ol.get("face", Vector2(1, 0)))


func try_juke() -> void:
	if juke_cd > 0.0:
		return
	var agi := stat_val("agility")
	juke_cd = 0.15 if god_mode else maxf(1.6 - agi * 0.008, 0.6) * (1.0 - 0.1 * rank("quick_feet"))
	var input := read_move_input()
	var dir_y := 0.0
	if absf(input.y) > 0.3:
		dir_y = signf(input.y)
	else:
		var near := nearest_defender_pos()
		dir_y = 1.0 if near.y < pos.y else -1.0
	juke_vel = Vector2(run_speed() * 0.5, dir_y * run_speed() * 1.5)
	juke_timer = 0.18

	var tried := false
	for d in defenders:
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		var dp: Vector2 = d["pos"]
		var reach := 4.0 if has_perk("phantom_step") else 2.8
		if dp.distance_to(pos) < reach:
			tried = true
			# Agility vs the defender's Read.
			var bonus := 0.04 * rank("ankle_breaker") + (0.25 if has_perk("phantom_step") else 0.0)
			var chance := 1.0 if god_mode else clampf(0.25 + bonus + (agi - float(d["read"])) * 0.012, 0.08, 0.95)
			if randf() < chance:
				d["stun"] = 1.0
				whiffs += 1
				popup(dp, "WHIFF!", Color(1, 1, 0.3))
				boss_hit(d, 25, "JUKED")
				play_sfx("whoosh", 0.1, -4.0)
				dust(pos, 5, 0.8)
				on_move_landed()
			else:
				popup(dp, "not fooled", Color(1, 0.6, 0.6))
	if not tried:
		popup(pos, "juke", Color.WHITE)


## Spin move: beats defenders who are right on top of you.
## Uses Agility + Break Tackle vs the defender's Read. Hits slide off while spinning.
func try_spin() -> void:
	if spin_cd > 0.0 or spin_timer > 0.0:
		return
	var skill := (stat_val("agility") + stat_val("break_tackle")) * 0.5
	spin_cd = 0.15 if god_mode else maxf(2.6 - skill * 0.012, 1.0) * (1.0 - 0.1 * rank("spin_doctor"))
	spin_timer = SPIN_TIME + 0.08 * rank("untouchable")
	spin_base_yaw = (rb_fig["root"] as Node3D).rotation.y
	if vel.length() < 1.0:
		vel = Vector2(run_speed() * 0.5, 0.0)
	var tried := false
	for d in defenders:
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		var dp: Vector2 = d["pos"]
		if dp.distance_to(pos) < 1.9 + 0.2 * rank("spin_doctor"):
			tried = true
			var chance := 1.0 if god_mode else clampf(0.35 + (skill - float(d["read"])) * 0.012, 0.1, 0.92)
			if randf() < chance:
				d["stun"] = 1.2
				whiffs += 1
				popup(dp, "SPUN AWAY!", Color(0.5, 1, 1))
				boss_hit(d, 25, "SPUN")
				play_sfx("whoosh", 0.1, -4.0)
				dust(pos, 5, 0.8)
				on_move_landed()
			else:
				d["stun"] = 0.0
				popup(dp, "not fooled", Color(1, 0.6, 0.6))
	if not tried:
		popup(pos, "spin", Color.WHITE)


## Truck stick: lower your shoulder. Time it so the defender hits you inside the window.
func try_truck() -> void:
	if truck_cd > 0.0:
		return
	truck_window = TRUCK_WINDOW * (1.0 + 0.17 * rank("iron_shoulders"))
	truck_hit = false
	truck_cd = 0.15 if god_mode else maxf(1.8 - stat_val("power") * 0.008, 0.8)
	popup(pos, "SHOULDER DOWN", Color(1.0, 0.55, 0.25))


## Returns true if you trucked him (he goes flying), false if he stood you up.
func do_truck(d: Dictionary) -> bool:
	truck_hit = true
	truck_window = 0.0
	var power := stat_val("power")
	var chance := 1.0 if god_mode else clampf(0.6 + 0.04 * rank("bulldozer") + (power - float(d["tackle"])) * 0.015, 0.3, 0.97)
	var dp: Vector2 = d["pos"]
	if randf() < chance:
		var dir := vel.normalized() if vel.length() > 0.5 else Vector2(1, 0)
		d["kb"] = dir * (6.0 + power * 0.05) * (1.0 + 0.3 * rank("battering_ram"))
		d["stun"] = 1.8 + 0.3 * rank("battering_ram")
		broken += 1
		slow_timer = maxf(0.25 - power * 0.002, 0.05)
		cam_shake = 0.4
		popup(dp, "TRUCKED!", Color(1.0, 0.45, 0.2))
		impact(0.09)
		dust(dp, 10, 1.4)
		crowd_hype = maxf(crowd_hype, 0.8)
		ult_add(8.0)
		boss_hit(d, 40, "TRUCKED")
		play_sfx("smack", 0.08, -1.0)
		play_sfx("roar", 0.15, -17.0)
		cam_shake = maxf(cam_shake, 0.45)
		flash_rect.color = Color(1.0, 0.95, 0.85, 0.55)
		if has_perk("earthquake"):
			for o in defenders:
				if is_same(o, d) or float(o["stun"]) > 0.0:
					continue
				var op: Vector2 = o["pos"]
				if op.distance_to(pos) < 3.0:
					o["kb"] = (op - pos).normalized() * 7.0
					o["stun"] = 1.6
					o["blocked"] = 0.0
			popup(pos, "EARTHQUAKE!", Color(1.0, 0.3, 0.1))
			cam_shake = 0.7
		return true
	popup(dp, "STOOD UP! (needs more Power)", Color(1, 0.6, 0.6))
	return false


func update_move_ui() -> void:
	var vp := get_viewport().get_visible_rect().size
	stamina_bar.value = stamina
	stamina_bar.position = Vector2((vp.x - 260.0) * 0.5, vp.y - 40.0)
	var fill := stamina_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		fill.bg_color = Color(1.0, 0.6, 0.2) if sprinting else Color(0.3, 0.95, 0.45)
	var j := "READY" if juke_cd <= 0.0 else "%.1fs" % juke_cd
	var sp := "READY" if spin_cd <= 0.0 else "%.1fs" % spin_cd
	var tr := "READY" if truck_cd <= 0.0 else "%.1fs" % truck_cd
	moves_label.text = "Spin (1): %s     Truck (2): %s" % [sp, tr]
	if career_pos == "QB" and pass_state == "qb_pocket":
		var parts := []
		for r in receivers:
			parts.append("[%d] %s (%s)" % [int(r["key"]), String(r["name"]).split(" ")[0], r["route_name"]])
		moves_label.text = "THROW:  " + "    ".join(PackedStringArray(parts))
	moves_label.reset_size()
	moves_label.position = Vector2((vp.x - moves_label.size.x) * 0.5, vp.y - 82.0)
	var in_play := state == "play"
	update_ability_ui(vp, in_play)
	stamina_bar.visible = false
	moves_label.visible = in_play
	moves_label.position.y = vp.y - 56.0


func nearest_defender_pos() -> Vector2:
	var best := Vector2(pos.x + 1000.0, pos.y)
	var best_d := INF
	for d in defenders:
		var dp: Vector2 = d["pos"]
		var dd := dp.distance_to(pos)
		if dd < best_d:
			best_d = dd
			best = dp
	return best


func tackle_attempt(d: Dictionary) -> void:
	if iron_t > 0.0:
		# Iron Skin: tacklers bounce right off
		var dir := (d["pos"] as Vector2) - pos
		d["kb"] = (dir.normalized() if dir.length() > 0.01 else Vector2(1, 0)) * 8.0
		d["stun"] = 1.4
		broken += 1
		popup(d["pos"], "IRON SKIN!", Color(1.0, 0.85, 0.3))
		play_sfx("smack", 0.1, -3.0)
		on_move_landed()
		return
	if tackle_override(d):
		return
	if god_mode:
		# Nobody brings you down: they bounce off
		var dir := vel.normalized() if vel.length() > 0.5 else Vector2(1, 0)
		d["kb"] = dir * 9.0
		d["stun"] = 1.8
		broken += 1
		cam_shake = 0.25
		popup(d["pos"], "GOD MODE!", Color(1.0, 0.85, 0.2))
		return
	# Break Tackle vs the defender's Tackle.
	var bt := stat_val("break_tackle")
	var chance := clampf(0.12 + 0.04 * rank("stiff_arm") + (bt - float(d["tackle"])) * 0.012, 0.04, 0.9)
	if has_perk("unstoppable") and not first_hit_used:
		first_hit_used = true
		chance = 1.0
	if randf() < chance:
		broken += 1
		d["stun"] = 1.3
		# Power = you lose less momentum when you bounce off a hit.
		slow_timer = maxf(0.4 - stat_val("power") * 0.003, 0.1) * (1.0 - 0.25 * rank("iron_will"))
		popup(pos, "BROKE THE TACKLE!", Color(1, 0.85, 0.2))
		impact(0.06)
		on_broke_tackle(d)
	else:
		# Power = yards after contact as you fall forward.
		var extra := stat_val("power") * 0.045 * randf_range(0.5, 1.0) * (1.0 + 0.35 * rank("leg_drive"))
		pos.x += extra
		if extra >= 0.5:
			popup(pos, "+%.0f yds after contact" % extra, Color(0.6, 1, 0.6))
		d["stun"] = 99.0      # the tackler goes down with you
		on_tackled(d)
		if d.get("star", false) and opp_star_move() == "fumble" and not (career_pos == "QB" and pass_state == "qb_pocket"):
			fumble_now = true
			popup(pos, "FUMBLE!", Color(1.0, 0.3, 0.25), 3.0)
			anime_banner("FUMBLE!", Color(1.0, 0.3, 0.25))
			cam_shake = 0.5
		end_play("tackled")


func end_play(reason: String) -> void:
	if bc_ui or pass_state == "ball_ctrl":
		bc_finish()
	if drill_kind != "":
		finish_drill(reason)
		return
	state = "after_play"
	if pos.x >= GOAL_X:
		reason = "td"
	var td := reason == "td"
	rb_down = reason == "tackled"
	vel = Vector2.ZERO
	for d in defenders:
		d["vel"] = Vector2.ZERO
	if reason == "tackled" and career_pos == "QB" and pass_state == "qb_pocket":
		reason = "sack"
		qb_sacked = true
	if reason == "sack":
		rb_down = true
	if fumble_now:
		fumble_now = false
		reason = "fumble"
	var yards := int(round(pos.x - los))
	if reason == "int":
		yards = 0
		pass_state = "done"
	if reason == "incomplete":
		yards = 0
		pass_state = "done"
	if td:
		yards = int(round(GOAL_X - los))
		popup(pos, "TOUCHDOWN!", Color(1, 0.9, 0.2))
	game_yards += yards
	if td:
		game_tds += 1
		career_tds += 1
	career_broken += broken
	on_play_end(reason, yards, td)
	if not in_camp:
		record_snap(reason, yards, td)

	var t := ""
	match reason:
		"td":
			t = "TOUCHDOWN!\n"
		"out":
			t = "Pushed out of bounds.\n"
		"incomplete":
			t = "Incomplete pass.\n"
		"sack":
			t = "SACKED!\n"
		"int":
			t = "INTERCEPTED!\n"
		"fumble":
			t = "FUMBLE! %s ripped it out. Turnover.\n" % String(league_teams[opp_team_idx]["star"]) if not league_teams.is_empty() else "FUMBLE!\n"
		_:
			t = "Tackled.\n"
	t += "%d yard%s\n\n" % [yards, "" if abs(yards) == 1 else "s"]

	var earned := maxi(yards, 0) * 4
	t += "Yards: +%d XP\n" % earned
	var goal_met: bool = td or (str(cur["goal"]) == "first_down" and yards >= int(cur["dist"]))
	if reason == "int" or reason == "fumble":
		goal_met = false
	if goal_met:
		game_objectives += 1
		earned += 30
		t += "Objective complete: +30 XP\n"
	else:
		t += "Objective failed\n"
	if td:
		earned += 60
		t += "Touchdown: +60 XP\n"
	var ch: Dictionary = cur.get("challenge", NO_QUEST)
	if String(ch["id"]) != "none":
		if challenge_done(ch["id"], yards):
			earned += int(ch["xp"])
			t += "Side quest complete: +%d XP\n" % int(ch["xp"])
		else:
			t += "Side quest missed\n"
	if broken > 0 or whiffs > 0:
		t += "(Broke %d tackle%s, %d juke%s landed)\n" % [broken, "" if broken == 1 else "s", whiffs, "" if whiffs == 1 else "s"]

	earned = int(earned * (1.0 + 0.05 * rank("film_study") + (0.1 if bond_perks.has("kira3") else 0.0)))
	last_play = {"yards": yards, "td": td, "goal_met": goal_met, "reason": reason, "spot": los + yards}
	# Clock keeps running between plays unless the ball went out or fell incomplete
	if not in_camp and not (reason in ["incomplete", "out", "td", "int"]):
		quarter_clock = maxf(quarter_clock - CLOCK_RUNOFF, 0.0)
	if td and not in_camp:
		var tdd := "Josh %d-yd TD run" % yards
		if career_pos == "QB" and caught_by != "":
			tdd = "Josh %d-yd TD pass to %s" % [yards, String(player_info(caught_by)["name"])]
		elif career_pos == "QB":
			tdd = "Josh %d-yd TD run" % yards
		score_pts("home", 7, int(cur.get("q", 2)), quarter_clock, tdd)
	var ups := add_xp(earned)
	if ups > 0:
		t += "\nLEVEL UP!  You're now Level %d  (+%d stat points, +%d skill tree point%s)\n" % [level, ups * POINTS_PER_LEVEL, ups, "" if ups == 1 else "s"]
		anime_banner("LEVEL UP!", Color(1.0, 0.85, 0.2))
	elif game_live:
		t += "+%d XP banked this game (%d total)\n" % [earned, game_xp_bank]
	center_body = t
	# Let the hit / the celebration play out before the summary pops up
	center.hide()
	result_token += 1
	var tok := result_token
	var wait := 1.8 if reason in ["tackled", "sack"] else 1.2
	var show_now := func() -> void:
		if tok == result_token and state == "after_play":
			refresh_center()
	if td and not in_camp:
		# No summary: let him celebrate up close, then roll the replay
		var roll := func() -> void:
			if tok == result_token and state == "after_play":
				start_replay()
		get_tree().create_timer(3.6).timeout.connect(roll)
	else:
		get_tree().create_timer(wait).timeout.connect(show_now)
	update_hud()
	check_recruits()


func challenge_done(id: String, yards: int) -> bool:
	match id:
		"juke":
			return whiffs >= 1
		"spin_q":
			return whiffs >= 1 or broken >= 1
		"break1":
			return broken >= 1
		"break2":
			return broken >= 2
		"long":
			return yards >= 12
		"nostop":
			return yards > 0
		"qb_15":
			return qb_long
		"qb_nosack":
			return not qb_sacked
		"qb_complete":
			return qb_completed
		"qb_scramble":
			return qb_scrambled and yards >= 5
	return false


# ================================================================== progression

func xp_to_next() -> int:
	return 150 + (level - 1) * 90   # steeper curve: one game is a level or two, not seven (GL-027)


func add_xp(amount: int) -> int:
	if game_live:
		game_xp_bank += amount   # banked: levels only count after the final whistle
		return 0
	xp += amount
	var ups := 0
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		points += POINTS_PER_LEVEL
		tree_points += 1
		ups += 1
	return ups


func spend_point(i: int) -> void:
	if points <= 0 or i < 0 or i >= stat_keys().size():
		return
	if not saved_stats.is_empty():
		return   # turn off the 999 cheat (press 9) to spend points on your real stats
	var key: String = stat_keys()[i]
	if int(stats[key]) >= 99:
		return
	stats[key] = int(stats[key]) + 1
	points -= 1
	update_hud()
	if state == "after_play" or state == "game_over":
		refresh_center()


func opp_rating() -> float:
	if league_teams.is_empty():
		return 6.0
	return float((league_teams[opp_team_idx] as Dictionary)["rating"])


func opponent_name() -> String:
	if league_teams.is_empty():
		return "Ironvale Golems"
	return (league_teams[opp_team_idx] as Dictionary)["name"]


func opp_color() -> Color:
	if league_teams.is_empty():
		return OPP_COLORS[0]
	return (league_teams[opp_team_idx] as Dictionary)["color"]


# ================================================================== players

func spawn_players() -> void:
	for c in figures_root.get_children():
		c.queue_free()
	defenders.clear()
	linemen.clear()
	qb_fig = {}

	# You
	rb_fig = make_hero(JOSH_NUM)
	rb_ring_mat = StandardMaterial3D.new()
	rb_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ring := TorusMesh.new()
	ring.inner_radius = 0.7
	ring.outer_radius = 0.85
	if career_pos == "QB":
		(rb_fig["root"] as Node3D).queue_free()
		rb_fig = make_hero(JOSH_NUM)
	var rmi := add_mesh(rb_fig["root"], ring, rb_ring_mat, Vector3(0, 0.03, 0))
	rmi.scale = Vector3(1, 0.15, 1)
	rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mid := FIELD_W * 0.5
	var d := opp_rating()
	var oc := opp_color()
	var helm := oc.darkened(0.45) if oc.get_luminance() > 0.5 else Color(0.82, 0.82, 0.85)
	ring_node = rmi
	if career_pos == "QB":
		spawn_qb_play(mid, d, oc, helm)
		return

	if cur.get("drill", false):
		# 1 on 1: you, one lead blocker, one linebacker
		var lb := make_def("LB", Vector2(los + 6.0, mid), 6.2 + d * 0.026, d, oc, helm, 52)
		lb["delay"] = 0.6
		defenders.append(lb)
		var fb_fig := make_figure(HOME_JERSEY, HOME_HELMET, 44)
		linemen.append({"pos": Vector2(los - 1.5, mid), "def": lb, "fig": fb_fig,
			"lead": true, "engaged": false, "vel": Vector2.ZERO})
		(rb_fig["root"] as Node3D).rotation.y = 0.0
		(lb["fig"]["root"] as Node3D).rotation.y = PI
		sync_figures(0.0)
		return
	# 11 ON 11: your 5 linemen, FB, TE, 2 WRs, QB and you
	#   vs  4 linemen, 3 linebackers, 2 corners and 2 safeties
	var nums := [90, 94, 97, 99, 52, 55, 58, 24, 21, 33, 29]
	# Your line wins early and loses late: stronger defenses shed blocks faster
	var hold_base := clampf(3.0 - d * 0.015, 1.4, 3.0)
	var dls := []
	var di := 0
	for off in [-3.9, -1.3, 1.3, 3.9]:
		var dl := make_def("DL", Vector2(los + 1.0, mid + off), 5.6 + d * 0.022, d, oc, helm, nums[di])
		di += 1
		defenders.append(dl)
		dls.append(dl)
	# Linebackers: Will (weak side), Mike (middle), Sam (strong side)
	var free_side := 1.0 if randf() < 0.5 else -1.0
	var lb_mike := make_def("LB", Vector2(los + 4.8, mid + free_side * randf_range(0.0, 1.5)), 6.2 + d * 0.026, d, oc, helm, nums[5])
	var lb_will := make_def("LB", Vector2(los + 4.5, mid + free_side * 4.5), 6.2 + d * 0.026, d, oc, helm, nums[4])
	var lb_sam := make_def("LB", Vector2(los + 4.5, mid - free_side * 4.5), 6.2 + d * 0.026, d, oc, helm, nums[6])
	for x in [lb_mike, lb_will, lb_sam]:
		defenders.append(x)
	# Offensive line: tackles and guards take the 4 rushers, the center climbs to the Mike
	var line_slots := ["LT", "LG", "C", "RG", "RT"]
	var line_offs := [-5.2, -2.6, 0.0, 2.6, 5.2]
	var dl_for := {"LT": 0, "LG": 1, "RG": 2, "RT": 3}
	for i in 5:
		var slot: String = line_slots[i]
		var lid: String = lineup[slot]
		var lv := mate_level(lid)
		var ofig := make_lineman(HOME_JERSEY, HOME_HELMET, int(player_info(lid)["num"]))
		if slot == "C":
			linemen.append({"pos": Vector2(los - 0.3, mid), "def": lb_mike, "fig": ofig,
				"lead": true, "engaged": false, "vel": Vector2.ZERO, "hold": 0.9 + lv * 0.15})
			continue
		var ol := {"pos": Vector2(los - 0.3, mid + float(line_offs[i])), "fig": ofig,
			"vel": Vector2.ZERO, "face": Vector2(1, 0), "state": "locked"}
		# Upgraded linemen hold longer and give up less ground
		lock_block(ol, dls[int(dl_for[slot])], randf_range(hold_base - 0.6, hold_base + 0.6) + (lv - 1) * 0.25)
		ol["give"] = float(ol["give"]) * maxf(1.0 - (lv - 1) * 0.07, 0.3)
		linemen.append(ol)
	# Fullback leads through the hole onto the Will, tight end seals the Sam
	var fb_id: String = lineup["FB"]
	linemen.append({"pos": Vector2(los - 3.0, mid), "def": lb_will,
		"fig": make_lineman(HOME_JERSEY, HOME_HELMET, int(player_info(fb_id)["num"]), null, 0.88, 0.96),
		"lead": true, "engaged": false, "vel": Vector2.ZERO, "hold": 0.8 + mate_level(fb_id) * 0.15})
	var te_id: String = lineup["TE"]
	linemen.append({"pos": Vector2(los - 0.5, mid - free_side * 7.0), "def": lb_sam,
		"fig": make_lineman(HOME_JERSEY, HOME_HELMET, int(player_info(te_id)["num"]), null, 0.9, 0.98),
		"lead": true, "engaged": false, "vel": Vector2.ZERO, "hold": 0.8 + mate_level(te_id) * 0.15})
	# Secondary: corners out wide, a strong safety in the box and a free safety deep
	for off in [-14.0, 14.0]:
		defenders.append(make_def("CB", Vector2(los + 6.0, mid + off), 6.9 + d * 0.03, d, oc, helm, nums[7 + (0 if off < 0 else 1)]))
	defenders.append(make_def("S", Vector2(los + 9.0, mid - free_side * 3.0), 6.7 + d * 0.03, d, oc, helm, nums[9]))
	defenders.append(make_def("S", Vector2(los + 15.0, mid), 6.8 + d * 0.03, d, oc, helm, nums[10]))
	# Your receivers go block the corners
	var cbs := defenders.filter(func(x): return x["role"] == "CB")
	var wr_slots := ["WR1", "WR2"]
	for wi in 2:
		var wid: String = lineup[wr_slots[wi]]
		var wy := mid - 14.0 if wi == 0 else mid + 14.0
		linemen.append({"pos": Vector2(los - 0.5, wy), "def": cbs[wi], "fig": make_skill(HOME_JERSEY, HOME_HELMET, int(player_info(wid)["num"])),
			"lead": true, "engaged": false, "vel": Vector2.ZERO, "hold": 0.7 + mate_level(wid) * 0.15})

	# Your quarterback, Ace Maddox
	qb_pos = Vector2(los - 1.6, mid)
	qb_fig = make_figure(HOME_JERSEY, HOME_HELMET, int(player_info(lineup["QB"])["num"]))
	if cur.get("pass", false):
		pass_state = "waiting"
		if has_perk("route_runner"):
			for df in defenders:
				if df["role"] != "DL":
					df["pos"] = (df["pos"] as Vector2) + Vector2(2.0, 0.0)

	# Face everyone the right way before the snap
	(rb_fig["root"] as Node3D).rotation.y = 0.0
	for df in defenders:
		((df["fig"] as Dictionary)["root"] as Node3D).rotation.y = PI
	sync_figures(0.0)


func make_def(role: String, yd_pos: Vector2, spd: float, d: float, jersey: Color, helm: Color, number: int) -> Dictionary:
	var p := Vector2(minf(yd_pos.x, FIELD_LEN - 2.0), yd_pos.y)
	return {
		"role": role,
		"pos": p,
		"vel": Vector2.ZERO,
		"spd": spd,
		"tackle": d + randf_range(-6.0, 6.0),
		"read": d + randf_range(-6.0, 6.0),
		"stun": 0.0,
		"blocked": 0.0,
		"delay": randf_range(0.15, 0.45),
		"fig": def_figure(role, jersey, helm, number),
	}


# ================================================================== UI text

func moment_text() -> String:
	var ch: Dictionary = cur["challenge"]
	var t := "%s\n%s  —  ball on %s\n\n" % [cur["title"], down_and_dist(), ball_spot()]
	if cur["goal"] == "td":
		t += "Objective: punch it in for a touchdown\n"
	else:
		t += "Objective: get the first down (%d yds)\n" % int(cur["dist"])
	if String(ch["id"]) != "none":
		t += "%s  (+%d XP)" % [ch["text"], int(ch["xp"])]
	if career_pos == "QB":
		t += "\n\nPLAY CALL: PASS — the numbers over your receivers are your throw buttons (1-4).\nThrow to whoever is open. Cross the line of scrimmage to scramble.\nAfter the catch, your receiver runs it in."
	if cur.get("pass", false):
		t += "\n\nPLAY CALL: SWING PASS — get open to your right.\nThe QB throws to where you're heading (yellow ring). Catch it, then run!"
	return t


func down_and_dist() -> String:
	var downs := ["1st", "2nd", "3rd", "4th"]
	var dn: String = downs[int(cur["down"]) - 1]
	if cur["goal"] == "td":
		return dn + " & Goal"
	return "%s & %d" % [dn, int(cur["dist"])]


func ball_spot() -> String:
	var b := int(cur["ball"])
	if b < 50:
		return "your %d" % b
	if b == 50:
		return "midfield"
	return "their %d" % (100 - b)


func show_center(text: String) -> void:
	center.text = text
	center.show()
	center.reset_size()
	center.position = (get_viewport().get_visible_rect().size - center.size) * 0.5


func refresh_center() -> void:
	var t := center_body
	if points > 0:
		t += "\nYou have %d stat point%s — press P to build your player (or 1-4 to quick-add)" % [points, "" if points == 1 else "s"]
	if tree_points > 0:
		t += "\nSkill tree point%s ready — press T to open the skill tree" % ("" if tree_points == 1 else "s")
	t += "\n\n[Enter] Continue"
	show_center(t)


func popup(at: Vector2, text: String, c: Color, height: float = 2.7) -> void:
	# Anti-spam: the same text again (ability mashing) refreshes the one already showing
	for p in popups:
		var pl: Label3D = p["node"]
		if is_instance_valid(pl) and pl.text == text and float(p["t"]) > 0.25:
			pl.position = Vector3(at.x, height, at.y)
			pl.modulate = c
			p["t"] = 1.2
			pl.scale = Vector3.ONE * 1.25
			return
	# Different text close by: stack it above instead of on top
	var lift := 0.0
	for p in popups:
		var pl2: Label3D = p["node"]
		if is_instance_valid(pl2) and float(p["t"]) > 0.6 and Vector2(pl2.position.x, pl2.position.z).distance_to(at) < 2.0:
			lift = maxf(lift, pl2.position.y - height + 0.75)
	height += lift
	# Never more than 4 on screen: the oldest goes first
	while popups.size() >= 4:
		var old: Dictionary = popups.pop_front()
		if is_instance_valid(old["node"]):
			(old["node"] as Node).queue_free()
	var l := Label3D.new()
	l.text = text
	l.font_size = 96
	l.pixel_size = 0.01
	l.outline_size = 28
	l.outline_modulate = Color(0.05, 0.02, 0.1)
	l.modulate = c
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font = head_font
	l.position = Vector3(at.x, height, at.y)
	add_child(l)
	popups.append({"node": l, "t": 1.2})


# ================================================================== TOWN (Hearthfield)

## Swing pass: the QB throws to where you're heading; you have to be there to catch it.
func update_pass(delta: float) -> void:
	match pass_state:
		"waiting":
			qb_pos.x = maxf(qb_pos.x - 2.5 * delta, los - 3.5)   # QB drops back
			if play_time >= 0.6:
				ball_time = 0.85
				var lead := vel * ball_time
				var err := 0.0 if has_perk("route_runner") else maxf(0.3, 1.0 - (mate_level(lineup["QB"]) - 1) * 0.08)
				ball_to = pos + lead + Vector2(randf_range(-err, err), randf_range(-err, err))
				ball_to.y = clampf(ball_to.y, 1.0, FIELD_W - 1.0)
				ball_from = Vector3(qb_pos.x, 2.2, qb_pos.y)
				ball_t = 0.0
				pass_state = "in_air"
				ball_node.visible = true
				target_ring.visible = true
				target_ring.position = Vector3(ball_to.x, 0.06, ball_to.y)
				popup(qb_pos, "THROW!", Color.WHITE)
		"ball_ctrl":
			update_ball_ctrl(delta)
		"qb_air":
			ball_t += delta
			var kq := clampf(ball_t / ball_time, 0.0, 1.0)
			var to3q := Vector3(ball_to.x, 1.3, ball_to.y)
			var prev_q := ball_node.position
			ball_node.position = ball_from.lerp(to3q, kq) + Vector3(0, sin(kq * PI) * throw_arc, 0)
			aim_ball(ball_node.position - prev_q, lerpf(18.0, 34.0, throw_power), delta)
			# Receiver gets his hands up just before the ball gets there
			if ball_time - ball_t < 0.45 and not throw_target.is_empty():
				var tf: Dictionary = throw_target["fig"]
				if not tf.has("force"):
					tf["force"] = "catch"
			if kq < 0.92 and ball_hits_defender():
				return
			if kq >= 1.0:
				resolve_qb_catch()
		"in_air":
			ball_t += delta
			var k := clampf(ball_t / ball_time, 0.0, 1.0)
			var to3 := Vector3(ball_to.x, 1.2, ball_to.y)
			var prev_r := ball_node.position
			ball_node.position = ball_from.lerp(to3, k) + Vector3(0, sin(k * PI) * 3.0, 0)
			aim_ball(ball_node.position - prev_r, 22.0, delta)
			if k >= 1.0:
				resolve_catch()


func resolve_catch() -> void:
	target_ring.visible = false
	var reach := 2.2 if has_perk("route_runner") else 1.6
	if pos.distance_to(ball_to) > reach and not god_mode:
		ball_node.visible = false
		popup(ball_to, "OVERTHROWN!", Color(1, 0.6, 0.6))
		end_play("incomplete")
		return
	var chance := 0.68 + (0.2 if has_perk("soft_hands") else 0.0) + stat_val("agility") * 0.002
	if has_perk("jugs") or god_mode:
		chance = 1.0
	if not has_perk("mossed") and not god_mode:
		for d in defenders:
			if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
				continue
			if (d["pos"] as Vector2).distance_to(pos) < 1.3 and randf() < 0.5:
				ball_node.visible = false
				popup(d["pos"], "BROKEN UP!", Color(1, 0.5, 0.5))
				end_play("incomplete")
				return
	if randf() < chance:
		pass_state = "caught"
		ball_node.visible = false
		popup(pos, "CATCH!", Color(1.0, 0.9, 0.3))
		impact(0.05)
		if has_perk("yac"):
			burst_timer = 1.5
	else:
		ball_node.visible = false
		popup(pos, "DROPPED!", Color(1, 0.5, 0.5))
		end_play("incomplete")


func stat_keys() -> Array:
	return QB_STAT_KEYS if career_pos == "QB" else STAT_KEYS


## Stat lookup used by the running engine. While you control a receiver after a catch,
## his ratings are used; a QB uses Mobility for running.
func stat_val(k: String) -> float:
	if carrier_override.has(k):
		return float(carrier_override[k])
	var mult := 1.0 + prep_bonus + set_bonus()
	if int(cur.get("q", 0)) == 4:
		mult += 0.06 * rank("clutch")
	if k == "break_tackle" and bond_perks.has("rosa3"):
		mult += 0.08
	if k == "speed" and bond_perks.has("goku3"):
		mult += 0.05
	if stats.has(k):
		return (float(stats[k]) + gear_bonus(k)) * mult
	if k == "speed" or k == "agility":
		return (float(stats.get("mobility", 1)) + gear_bonus("mobility")) * mult * (1.0 + 0.07 * rank("escape_artist"))
	return 1.0


func gear_bonus(k: String) -> float:
	var total := 0.0
	for slot in equipped:
		var g := gear_by_id(equipped[slot])
		total += float((g.get("bonus", {}) as Dictionary).get(k, 0))
	return total


func gear_by_id(id: String) -> Dictionary:
	for g in GEAR:
		if g["id"] == id:
			return g
	return loot_by_id(id)


func player_info(id: String) -> Dictionary:
	if id == "you":
		return {"id": "you", "name": "JOSH", "pos": career_pos, "num": JOSH_NUM, "lv": level}
	for r in roster:
		if r["id"] == id:
			return r
	return {"id": id, "name": "?", "pos": "?", "num": 0, "lv": 1}


func init_lineup() -> void:
	lineup = {"QB": "you" if career_pos == "QB" else "ace", "RB": "you" if career_pos == "RB" else "rocket",
		"FB": "duke", "LT": "ox", "LG": "moose", "C": "tomas", "RG": "hammer", "RT": "tiny",
		"WR1": "jet", "WR2": "slim", "TE": "brick"}
	for sl in DEF_SLOTS:
		lineup[sl] = DEF_START[sl]


# ================================================================== team management

func on_move_landed() -> void:
	mana = minf(mana + 8.0, MANA_MAX)
	impact(0.05)
	if rank("ghost") > 0:
		burst_timer = 0.4 * rank("ghost")


func has_perk(id: String) -> bool:
	return int(perks.get(id, 0)) > 0


# ================================================================== skill tree UI

## Freeze-frame + white flash: makes big hits feel like an anime impact frame.
func impact(dur: float) -> void:
	if ult_freeze:
		flash_rect.color.a = 0.45
		return
	Engine.time_scale = 0.06
	flash_rect.color.a = 0.45
	speed_amt = 1.0
	get_tree().create_timer(dur, true, false, true).timeout.connect(_end_hitstop)


func _end_hitstop() -> void:
	if ult_freeze:
		return
	Engine.time_scale = 1.0


## Big slanted banner that slides across the screen.
func anime_banner(text: String, c: Color) -> void:
	var lb := Label.new()
	lb.text = text
	lb.add_theme_font_size_override("font_size", 84)
	lb.add_theme_color_override("font_color", c)
	lb.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.1))
	lb.add_theme_constant_override("outline_size", 22)
	lb.rotation = -0.08
	lb.add_theme_font_override("font", head_font)
	ui_layer.add_child(lb)
	lb.reset_size()
	var vp := get_viewport().get_visible_rect().size
	var y := vp.y * 0.3
	lb.position = Vector2(-lb.size.x - 50.0, y)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(lb, "position:x", (vp.x - lb.size.x) * 0.5, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.9)
	tw.tween_property(lb, "position:x", vp.x + 50.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(lb.queue_free)


## Cheat: every stat to 999. Press 9 again to get your real stats back.
func toggle_max_stats() -> void:
	if saved_stats.is_empty():
		saved_stats = stats.duplicate()
		for k in stat_keys():
			stats[k] = 999
		popup(pos, "ALL STATS 999", Color(1.0, 0.85, 0.2))
	else:
		stats = saved_stats.duplicate()
		saved_stats = {}
		popup(pos, "stats back to normal", Color.WHITE)
	update_hud()


func toggle_god_mode() -> void:
	god_mode = not god_mode
	if god_mode:
		gold += 1000
		popup(pos, "GOD MODE ON  +1000 gold", Color(1.0, 0.85, 0.2))
	else:
		popup(pos, "god mode off", Color.WHITE)
	if state == "town" or state == "dialog":
		refresh_tags()
	if state == "dialog":
		show_dialog()
	update_hud()


## A teammate's real level, 1-99 (what the Depth Chart shows).
func mate_lvl(id: String) -> int:
	return int(mate_lv.get(id, 1))


## Gameplay strength on the old 1-10 scale, worked out from his ratings (OVR 48 = 1 ... OVR 95+ = 10).
## All the on-field formulas (blocks, catches, routes, sims) read this.
func mate_level(id: String) -> int:
	return clampi(1 + (ovr(id) - 48) / 5, 1, 10)


## Old data levels (1-6) to the 1-99 scale: 1 -> 1, 2 -> 11, 4 -> 31, 6 -> 51.
func start_lv(old: int) -> int:
	return clampi(1 + (old - 1) * 10, 1, MAX_MATE_LEVEL)


func mate_cost(lv: int) -> int:
	return 20 + UPGRADE_COST * lv


# ---- Teammate ratings: four stats per position, like Josh's
const POS_STATS := {
	"QB": [["arm", "ARM", "Arm Strength"], ["accuracy", "ACC", "Accuracy"], ["mobility", "MOB", "Mobility"], ["vision", "VIS", "Vision"]],
	"RB": [["speed", "SPD", "Speed"], ["power", "POW", "Power"], ["break_tackle", "BTK", "Break Tackle"], ["agility", "AGI", "Agility"]],
	"FB": [["run_block", "RBK", "Run Block"], ["strength", "STR", "Strength"], ["power", "POW", "Power"], ["speed", "SPD", "Speed"]],
	"WR": [["speed", "SPD", "Speed"], ["hands", "HND", "Hands"], ["route", "RTE", "Route Running"], ["release", "REL", "Release"]],
	"TE": [["hands", "HND", "Hands"], ["run_block", "RBK", "Run Block"], ["strength", "STR", "Strength"], ["route", "RTE", "Route Running"]],
	"OL": [["pass_block", "PBK", "Pass Block"], ["run_block", "RBK", "Run Block"], ["strength", "STR", "Strength"], ["awareness", "AWR", "Awareness"]],
	"DL": [["pass_rush", "PRS", "Pass Rush"], ["run_stop", "RST", "Run Stop"], ["strength", "STR", "Strength"], ["pursuit", "PUR", "Pursuit"]],
	"LB": [["tackle", "TAK", "Tackling"], ["pursuit", "PUR", "Pursuit"], ["coverage", "COV", "Coverage"], ["speed", "SPD", "Speed"]],
	"CB": [["man_cov", "MCV", "Man Coverage"], ["zone_cov", "ZCV", "Zone Coverage"], ["speed", "SPD", "Speed"], ["ball_skill", "BSK", "Ball Skills"]],
	"S": [["zone_cov", "ZCV", "Zone Coverage"], ["tackle", "TAK", "Tackling"], ["speed", "SPD", "Speed"], ["hit_power", "HIT", "Hit Power"]],
}


## Your defense, 1 (weak) to 10 (elite): plays the other team's drives.
func team_defense() -> float:
	var tot := 0.0
	for sl in DEF_SLOTS:
		tot += float(mate_level(String(lineup.get(sl, ""))))
	return tot / float(DEF_SLOTS.size())


## Old saves and new careers: make sure every defender and defensive slot exists.
func ensure_roster() -> void:
	var have := {}
	for r in roster:
		have[r["id"]] = true
	for r in BASE_ROSTER:
		if not have.has(r["id"]):
			roster.append((r as Dictionary).duplicate())
			if not mate_lv.has(r["id"]):
				mate_lv[r["id"]] = start_lv(int(r["lv"]))
	for sl in DEF_SLOTS:
		if String(lineup.get(sl, "")) == "":
			lineup[sl] = DEF_START[sl]


func pos_stats(pos: String) -> Array:
	return POS_STATS.get(pos, POS_STATS["OL"])


## One rating, 1-99. Each player has his own starting strengths (from his id) and climbs to ~99 at level 99.
func mate_stat(id: String, key: String) -> int:
	if id == "you":
		return int(minf(stat_val(key), 99.0)) if stats.has(key) else 0
	var lv := mate_lvl(id)
	var base := 38 + absi(hash(id + key)) % 18          # 38-55
	var info := player_info(id)
	var keys := pos_stats(String(info.get("pos", "OL")))
	if keys.size() > 0 and String(keys[absi(hash(id)) % keys.size()][0]) == key:
		base += 8                                        # his signature skill
	return clampi(int(round(float(base) + float(99 - base) * float(lv - 1) / 98.0)), 1, 99)


func build_town() -> void:
	town_root = Node3D.new()
	town_root.position = TOWN_ORIGIN
	add_child(town_root)

	# Grass and cobblestone plaza
	var grass := MeshInstance3D.new()
	var gpm := PlaneMesh.new()
	gpm.size = Vector2(140, 140)
	grass.mesh = gpm
	grass.material_override = mat(Color(0.25, 0.45, 0.18), 1.0)
	grass.position.y = -0.03
	town_root.add_child(grass)

	var cn := FastNoiseLite.new()
	cn.noise_type = FastNoiseLite.TYPE_CELLULAR
	cn.frequency = 0.08
	var ctex := NoiseTexture2D.new()
	ctex.noise = cn
	ctex.width = 256
	ctex.height = 256
	ctex.seamless = true
	var cg := Gradient.new()
	cg.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	cg.colors = PackedColorArray([Color(0.62, 0.58, 0.52), Color(0.5, 0.46, 0.41), Color(0.3, 0.27, 0.24)])
	ctex.color_ramp = cg
	var cobble := StandardMaterial3D.new()
	cobble.albedo_texture = ctex
	cobble.uv1_scale = Vector3(10, 10, 1)
	cobble.roughness = 0.9
	var plaza := MeshInstance3D.new()
	var ppm := PlaneMesh.new()
	ppm.size = Vector2(48, 48)
	plaza.mesh = ppm
	plaza.material_override = cobble
	town_root.add_child(plaza)

	build_fountain()

	# Houses around the plaza
	var walls := [Color(0.92, 0.85, 0.7), Color(0.85, 0.72, 0.55), Color(0.78, 0.82, 0.86),
		Color(0.95, 0.9, 0.8), Color(0.7, 0.55, 0.45)]
	var roofs := [Color(0.6, 0.2, 0.15), Color(0.35, 0.25, 0.2), Color(0.2, 0.3, 0.45), Color(0.45, 0.15, 0.12)]
	# No houses on the south side, so the camera never ends up inside one
	var spots := [Vector2(-18, -10), Vector2(-21, 3), Vector2(-24, 14), Vector2(24, 13), Vector2(20, 1),
		Vector2(17, -11), Vector2(-9, -19), Vector2(10, -19)]
	for i in spots.size():
		var sp: Vector2 = spots[i]
		var w := randf_range(6.0, 8.0)
		var dd := randf_range(5.5, 7.0)
		var hh := randf_range(4.0, 5.5)
		var kinds := {4: ["shop", "GEAR SHOP"], 0: ["train", "TRAINING HALL"], 1: ["practice", "PRACTICE FIELD"], 5: ["work", "THE GOLDEN MUG\n(help wanted)"],
			2: ["drills", "PROVING GROUNDS\n(mini-games)"], 3: ["trophy", "HALL OF FAME"]}
		var kind: Array = kinds.get(i, ["", ""])
		build_house(sp, w, dd, hh, walls[i % walls.size()], roofs[i % roofs.size()], kind[1])
		if kind[0] != "":
			var door := sp + (-sp.normalized()) * (dd * 0.5 + 1.6)
			town_spots.append({"kind": kind[0], "name": String(kind[1]).split("\n")[0], "pos": door})
		town_obstacles.append({"c": sp, "r": maxf(w, dd) * 0.55})

	# Trees
	for tp in [Vector2(-12, -14), Vector2(13, -14), Vector2(-27, 7), Vector2(27, 8), Vector2(-24, -4),
			Vector2(24, -5), Vector2(0, 25), Vector2(-25, 12), Vector2(25, 16)]:
		build_tree(tp)
		town_obstacles.append({"c": tp, "r": 0.8})

	# Lamp posts
	for lp in [Vector2(-5, -5), Vector2(5, -5), Vector2(-5, 5), Vector2(5, 5), Vector2(-3, -15), Vector2(3, -15)]:
		build_lamp(lp)

	build_gate()

	# The Scout: recruiting quests
	var scout := make_figure(Color(0.45, 0.12, 0.12), Color(0.15, 0.15, 0.15), -1, town_root)
	animate_fig(scout, SCOUT_SPOT, Vector2.ZERO, false, 0.0)
	(scout["root"] as Node3D).rotation.y = -PI * 0.5
	var stag := Label3D.new()
	stag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	stag.text = "Scout Ines Ortega\nRECRUITING"
	small_tag(stag)
	stag.modulate = Color(1.0, 0.6, 0.4)
	stag.position = Vector3(SCOUT_SPOT.x, 2.75, SCOUT_SPOT.y)
	town_root.add_child(stag)
	scout_alert = Label3D.new()
	scout_alert.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	scout_alert.text = "!"
	scout_alert.fixed_size = true
	scout_alert.font_size = 64
	scout_alert.pixel_size = 0.0012
	scout_alert.outline_size = 14
	scout_alert.modulate = Color(1.0, 0.25, 0.2)
	scout_alert.position = Vector3(SCOUT_SPOT.x, 3.6, SCOUT_SPOT.y)
	scout_alert.visible = false
	town_root.add_child(scout_alert)
	town_obstacles.append({"c": SCOUT_SPOT, "r": 0.7})
	town_spots.append({"kind": "scout", "name": "Scout", "pos": SCOUT_SPOT + Vector2(1.2, 0.8)})

	# Your player in town
	town_rb = make_hero(JOSH_NUM, town_root)

	# Teammates
	for m in TEAMMATES:
		var is_coach: bool = m["id"] == "coach"
		var fig := make_figure(Color(0.15, 0.3, 0.2) if is_coach else HOME_JERSEY,
			Color(0.1, 0.1, 0.1) if is_coach else HOME_HELMET, int(m["num"]), town_root)
		var tag := Label3D.new()
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		small_tag(tag)
		tag.position = Vector3((m["spot"] as Vector2).x, 2.75, (m["spot"] as Vector2).y)
		town_root.add_child(tag)
		var entry := {"data": m, "fig": fig, "tag": tag}
		town_mates.append(entry)
		town_obstacles.append({"c": m["spot"], "r": 0.7})
		animate_fig(fig, m["spot"], Vector2.ZERO, false, 0.0)
		(fig["root"] as Node3D).rotation.y = randf() * TAU
	refresh_tags()


func build_fountain() -> void:
	var stone := mat(Color(0.7, 0.68, 0.64), 0.85)
	add_mesh(town_root, cylinder(3.0, 0.8), stone, Vector3(0, 0.4, 0))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.2, 0.5, 0.8, 0.8)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.05
	water.metallic = 0.3
	water.emission_enabled = true
	water.emission = Color(0.05, 0.15, 0.3)
	add_mesh(town_root, cylinder(2.7, 0.1), water, Vector3(0, 0.78, 0))
	add_mesh(town_root, cylinder(0.35, 2.4), stone, Vector3(0, 1.6, 0))
	add_mesh(town_root, cylinder(1.1, 0.3), stone, Vector3(0, 2.7, 0))
	add_mesh(town_root, cylinder(0.95, 0.06), water, Vector3(0, 2.86, 0))
	# A golden football on top, it's that kind of town
	var ball := add_mesh(town_root, sphere(0.45), mat(Color(1.0, 0.8, 0.25), 0.2, 0.8), Vector3(0, 3.4, 0))
	ball.scale = Vector3(1.5, 0.9, 0.9)
	town_obstacles.append({"c": Vector2.ZERO, "r": 3.3})


func build_house(p: Vector2, w: float, d: float, h: float, wall: Color, roof: Color, sign_text: String) -> void:
	var house := Node3D.new()
	house.position = Vector3(p.x, 0, p.y)
	var to_center := -p.normalized()
	house.rotation.y = atan2(to_center.x, to_center.y)   # front (+Z) faces the plaza
	town_root.add_child(house)
	add_mesh(house, box(w, h, d), mat(wall, 0.9), Vector3(0, h * 0.5, 0))
	# Timber frame trim
	var wood := mat(Color(0.3, 0.2, 0.12), 0.8)
	add_mesh(house, box(w + 0.1, 0.25, d + 0.1), wood, Vector3(0, h * 0.55, 0))
	for cx in [-w * 0.5, w * 0.5]:
		add_mesh(house, box(0.25, h, 0.25), wood, Vector3(cx, h * 0.5, d * 0.5))
	var pm := PrismMesh.new()
	pm.size = Vector3(w + 0.8, 2.6, d + 0.8)
	add_mesh(house, pm, mat(roof, 0.75), Vector3(0, h + 1.3, 0))
	add_mesh(house, box(0.7, 1.2, 0.7), mat(Color(0.45, 0.35, 0.3), 0.9), Vector3(w * 0.25, h + 2.0, -d * 0.15))  # chimney
	# Door and glowing windows
	add_mesh(house, box(1.3, 2.2, 0.15), mat(Color(0.35, 0.2, 0.1), 0.7), Vector3(0, 1.1, d * 0.5 + 0.05))
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.8, 0.45)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.7, 0.3)
	glow.emission_energy_multiplier = 2.0
	for wx in [-w * 0.3, w * 0.3]:
		add_mesh(house, box(1.0, 1.0, 0.12), glow, Vector3(wx, h * 0.62, d * 0.5 + 0.05))
	if sign_text != "":
		var sgn := Label3D.new()
		sgn.text = sign_text
		sgn.font_size = 72
		sgn.pixel_size = 0.01
		sgn.outline_size = 12
		sgn.modulate = Color(1.0, 0.85, 0.4)
		sgn.position = Vector3(0, h + 0.2, d * 0.5 + 0.3)
		house.add_child(sgn)


func build_tree(p: Vector2) -> void:
	var t := Node3D.new()
	t.position = Vector3(p.x, 0, p.y)
	town_root.add_child(t)
	var s := randf_range(0.85, 1.3)
	t.scale = Vector3.ONE * s
	add_mesh(t, cylinder(0.3, 2.4), mat(Color(0.4, 0.27, 0.15), 0.9), Vector3(0, 1.2, 0))
	var leaf := mat(Color(0.2, 0.45, 0.18).lerp(Color(0.5, 0.55, 0.15), randf() * 0.4), 0.85)
	add_mesh(t, sphere(1.6), leaf, Vector3(0, 3.3, 0))
	add_mesh(t, sphere(1.2), leaf, Vector3(0.7, 4.2, 0.3))
	add_mesh(t, sphere(1.1), leaf, Vector3(-0.6, 4.0, -0.4))


func build_lamp(p: Vector2) -> void:
	var iron := mat(Color(0.12, 0.12, 0.13), 0.5, 0.6)
	add_mesh(town_root, cylinder(0.1, 3.4), iron, Vector3(p.x, 1.7, p.y))
	var bulb := StandardMaterial3D.new()
	bulb.albedo_color = Color(1.0, 0.85, 0.5)
	bulb.emission_enabled = true
	bulb.emission = Color(1.0, 0.75, 0.35)
	bulb.emission_energy_multiplier = 3.0
	add_mesh(town_root, sphere(0.3), bulb, Vector3(p.x, 3.5, p.y))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.45)
	l.omni_range = 9.0
	l.light_energy = 1.6
	l.position = Vector3(p.x, 3.4, p.y)
	town_root.add_child(l)
	town_lights.append(l)


func build_gate() -> void:
	var stone := mat(Color(0.55, 0.52, 0.5), 0.85)
	for gx in [-3.0, 3.0]:
		add_mesh(town_root, box(1.2, 6.0, 1.2), stone, Vector3(gx, 3.0, GATE_SPOT.y))
	add_mesh(town_root, box(7.4, 1.2, 1.4), stone, Vector3(0, 6.4, GATE_SPOT.y))
	var banner := add_mesh(town_root, box(5.0, 0.9, 0.1), mat(HOME_JERSEY, 0.7), Vector3(0, 5.3, GATE_SPOT.y + 0.75))
	banner.name = "Banner"
	var sgn := Label3D.new()
	sgn.text = "TO THE STADIUM"
	sgn.font_size = 64
	sgn.pixel_size = 0.01
	sgn.outline_size = 10
	sgn.modulate = HOME_HELMET
	sgn.position = Vector3(0, 5.3, GATE_SPOT.y + 0.85)
	town_root.add_child(sgn)
	var ring_m := StandardMaterial3D.new()
	ring_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_m.albedo_color = Color(1.0, 0.8, 0.25)
	var ring := TorusMesh.new()
	ring.inner_radius = 1.6
	ring.outer_radius = 1.8
	var r := add_mesh(town_root, ring, ring_m, Vector3(0, 0.05, GATE_SPOT.y + 1.0))
	r.scale = Vector3(1, 0.1, 1)
	for gx in [-3.0, 3.0]:
		town_obstacles.append({"c": Vector2(gx, GATE_SPOT.y), "r": 0.9})


func refresh_tags() -> void:
	for e in town_mates:
		var m: Dictionary = e["data"]
		var tag: Label3D = e["tag"]
		if BOND_CHARS.has(String(m["id"])):
			tag.text = "%s\n%s\n♥ Bond Lv %d" % [m["name"], m["pos"], bond_level(String(m["id"]))]
			tag.modulate = Color(1.0, 0.65, 0.8) if can_hang(String(m["id"])) else Color(0.85, 0.85, 0.9)
		elif m["id"] == "coach":
			tag.text = "%s\n%s" % [m["name"], m["pos"]]
			tag.modulate = Color(0.7, 1.0, 0.7)
		else:
			var lv := mate_lvl(m["id"])
			tag.text = "%s  Lv %d\n%s" % [m["name"], lv, m["pos"]]
			var can := lv < MAX_MATE_LEVEL and gold >= mate_cost(lv)
			tag.modulate = Color(1.0, 0.9, 0.3) if can else Color.WHITE


# Daytime brightness (lower = darker). Night games use their own values.
const DAY_SUN := 1.0
const DAY_AMBIENT := 0.45
const DAY_EXPOSURE := 0.82


func set_town_lighting(on: bool) -> void:
	if on:
		sun.rotation_degrees = Vector3(-18, 70, 0)
		sun.light_color = Color(1.0, 0.72, 0.48)
		sun.light_energy = 1.1
		(world_env.sky.sky_material as ProceduralSkyMaterial).sky_horizon_color = Color(1.0, 0.65, 0.45)
		(world_env.sky.sky_material as ProceduralSkyMaterial).sky_top_color = Color(0.25, 0.3, 0.6)
	else:
		sun.rotation_degrees = Vector3(-52, -35, 0)
		sun.light_color = Color.WHITE
		sun.light_energy = DAY_SUN
		(world_env.sky.sky_material as ProceduralSkyMaterial).sky_horizon_color = Color(0.7, 0.88, 1.0)
		(world_env.sky.sky_material as ProceduralSkyMaterial).sky_top_color = Color(0.1, 0.38, 0.95)


func go_to_town() -> void:
	state = "town"
	energy = MAX_ENERGY
	center.hide()
	figures_root.visible = false
	los_line.visible = false
	fd_line.visible = false
	set_town_lighting(true)
	town_pos = Vector2(0, 10)
	town_vel = Vector2.ZERO
	(town_rb["root"] as Node3D).rotation.y = PI * 0.5
	set_controls("Move: WASD   Talk: E   Team: M   Stats: K   Build: P   Tree: T   (Gate up north = next game)")
	refresh_tags()
	update_hud()
	update_camera(0.0, true)
	on_town_arrive()


func leave_town() -> void:
	save_game()
	set_music("theme", -12.0, 2.0)
	dialog_label.hide()
	moves_label.hide()
	figures_root.visible = true
	los_line.visible = true
	set_town_lighting(false)
	set_controls(field_controls())
	next_game()


func update_town(delta: float) -> void:
	if state == "town" and (hub_root == null or not hub_root.visible):
		var input := read_move_input()
		town_vel = town_vel.move_toward(input * 5.5, 30.0 * delta)
	else:
		town_vel = Vector2.ZERO
	town_pos += town_vel * delta
	# Don't walk through buildings, trees or people
	for o in town_obstacles:
		var c: Vector2 = o["c"]
		var r: float = float(o["r"]) + 0.45
		var off := town_pos - c
		if off.length() < r:
			town_pos = c + off.normalized() * r
	town_pos.x = clampf(town_pos.x, -19.0, 19.0)
	town_pos.y = clampf(town_pos.y, -19.0, 13.0)
	animate_fig(town_rb, town_pos, town_vel, false, delta)

	# Teammates idle, and turn to look at you when you're close
	near_target = {}
	var best := 2.8
	for e in town_mates:
		var m: Dictionary = e["data"]
		var sp: Vector2 = m["spot"]
		animate_fig(e["fig"], sp, Vector2.ZERO, false, delta)
		var dist := sp.distance_to(town_pos)
		if dist < 6.0:
			var to_me := town_pos - sp
			var root: Node3D = (e["fig"] as Dictionary)["root"]
			root.rotation.y = lerp_angle(root.rotation.y, atan2(-to_me.y, to_me.x), minf(1.0, delta * 6.0))
		if dist < best:
			best = dist
			near_target = e
	var at_gate := town_pos.distance_to(GATE_SPOT + Vector2(0, 1)) < 2.6
	near_spot = {}
	for sp in town_spots:
		if (sp["pos"] as Vector2).distance_to(town_pos) < 2.6:
			near_spot = sp

	if state == "town" and (hub_root == null or not hub_root.visible):
		var vp := get_viewport().get_visible_rect().size
		if not near_target.is_empty():
			moves_label.text = "[E] Talk to %s" % (near_target["data"] as Dictionary)["name"]
		elif not near_spot.is_empty():
			moves_label.text = spot_prompt(near_spot)
		elif at_gate:
			moves_label.text = "[E] Head to the stadium  —  %s" % next_game_label()
		else:
			moves_label.text = "Hearthfield   ·   Gold: %d   ·   Energy: %d/%d   ·   Visit the Training Hall, Practice Field, Golden Mug or Gear Shop" % [gold, energy, MAX_ENERGY]
		moves_label.show()
		moves_label.reset_size()
		moves_label.position = Vector2((vp.x - moves_label.size.x) * 0.5, vp.y - 60.0)
	else:
		moves_label.hide()
	controls.reset_size()
	controls.position = Vector2(get_viewport().get_visible_rect().size.x - controls.size.x - 16.0, 12.0)
	if gui_root and gui_root.visible:
		controls.position.y = 92.0   # sit under the scoreboard


func next_game_label() -> String:
	if in_camp:
		return "Season 1, Week 1 vs %s" % opponent_name()
	if playoff_stage == "" and week + 1 < GAMES_PER_SEASON:
		return "Week %d vs %s" % [week + 2, league_teams[my_opponent(week + 1)]["name"]]
	if playoff_stage == "semi_won":
		return "the CHAMPIONSHIP"
	return "the end of the regular season (see where you finished!)" if playoff_stage == "" else "the season wrap-up"


func town_interact() -> void:
	if not near_target.is_empty():
		dialog_mate = near_target
		dialog_line = 0
		state = "dialog"
		show_dialog()
		return
	if not near_spot.is_empty():
		do_activity(near_spot["kind"])
		return
	if town_pos.distance_to(GATE_SPOT + Vector2(0, 1)) < 2.6:
		leave_town()


func spot_prompt(sp: Dictionary) -> String:
	match sp["kind"]:
		"shop":
			return "[E] Enter the Gear Shop"
		"train":
			return "[E] Train in the weight room  (1 energy → +1 stat point)   ·   Energy %d/%d" % [energy, MAX_ENERGY]
		"practice":
			return "[E] Run practice drills  (1 energy → +60 XP and +10%% stats next game)   ·   Energy %d/%d" % [energy, MAX_ENERGY]
		"scout":
			var n_ready := ready_recruits()
			return "[E] Free agency and scouting with Ines Ortega" + ("   ·   DRAFT DAY!" if draft_pending else "") \
				+ ("   ·   %d scouting trip%s" % [scout_points, "" if scout_points == 1 else "s"] if scout_points > 0 else "") \
				+ ("   ·   %d free agent%s ready to sign!" % [n_ready, "" if n_ready == 1 else "s"] if n_ready > 0 else "")
		"work":
			return "[E] Work a shift at the Golden Mug  (1 energy → +%d gold)   ·   Energy %d/%d" % [work_pay(), energy, MAX_ENERGY]
	return feature_prompt(sp)


func work_pay() -> int:
	return 50 + season * 15


## Spend energy between games: train, practice or work.
func do_activity(kind: String) -> void:
	if features_activity(kind):
		return
	if kind == "shop":
		open_shop()
		return
	if kind == "scout":
		state = "scout"
		moves_label.hide()
		show_scout("")
		return
	if energy <= 0:
		anime_banner("OUT OF ENERGY", Color(1.0, 0.5, 0.5))
		popup(Vector2(TOWN_ORIGIN.x, TOWN_ORIGIN.z) + town_pos, "Rest up: play a game to recharge", Color(1, 0.7, 0.7), TOWN_ORIGIN.y + 2.9)
		return
	energy -= 1
	match kind:
		"train":
			points += 1
			anime_banner("TRAINED!  +1 STAT POINT", Color(1.0, 0.55, 0.25))
		"practice":
			prep_bonus = minf(prep_bonus + 0.1, 0.3)
			var ups := add_xp(60)
			anime_banner("PRACTICE!  +60 XP" + ("  ·  LEVEL UP!" if ups > 0 else ""), Color(0.4, 1.0, 0.6))
		"work":
			gold += work_pay()
			anime_banner("SHIFT DONE!  +%d GOLD" % work_pay(), Color(1.0, 0.85, 0.2))
	refresh_tags()
	update_hud()


func show_dialog(extra: String = "") -> void:
	var m: Dictionary = dialog_mate["data"]
	var lines: Array = m["lines"]
	var t := ""
	if BOND_CHARS.has(String(m["id"])):
		show_bond_dialog(m, extra)
		return
	if m["id"] == "coach":
		t = "%s  —  %s\n\n" % [m["name"], m["pos"]]
		if dialog_line % (lines.size() + 1) == lines.size():
			t += "\"Season report: %d wins so far. You're level %d. %s\"" % [game_wins, level,
				"Keep stacking wins." if game_wins > 0 else "Let's get that first W."]
		else:
			t += "\"%s\"" % lines[dialog_line % (lines.size() + 1)]
		t += "\n\n[1] Keep talking     [E] Leave"
	else:
		var lv := mate_lvl(m["id"])
		t = "%s  —  %s  (Lv %d · OVR %d)\n\n\"%s\"" % [m["name"], m["pos"], lv, ovr(m["id"]), lines[dialog_line % lines.size()]]
		t += "\n\nUpgrade effect: " + upgrade_text(m["id"])
		if lv >= MAX_MATE_LEVEL:
			t += "\n\n[1] Keep talking     MAXED OUT     [E] Leave"
		else:
			t += "\n\n[1] Keep talking     [2] Upgrade to Lv %d (%d gold, you have %d)     [E] Leave" % [lv + 1, mate_cost(lv), gold]
	if extra != "":
		t += "\n\n" + extra
	dialog_label.text = t
	dialog_label.show()
	dialog_label.reset_size()
	set_portrait(String(m["id"]), String(m["name"]).to_upper())
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func upgrade_text(id: String) -> String:
	match id:
		"tomas":
			return "gets to the middle linebacker faster and holds him longer."
		"duke":
			return "lead-blocks a linebacker on every play; upgrades make it last longer."
		_:
			return "holds his block longer and gets pushed back less."


func try_upgrade() -> void:
	var m: Dictionary = dialog_mate["data"]
	if m["id"] == "coach":
		return
	var lv := mate_lvl(m["id"])
	if lv >= MAX_MATE_LEVEL:
		return
	var cost := mate_cost(lv)
	if gold < cost:
		show_dialog("Not enough gold yet. Win some games!")
		return
	gold -= cost
	mate_lv[m["id"]] = lv + 1
	refresh_tags()
	update_hud()
	popup(Vector2(TOWN_ORIGIN.x, TOWN_ORIGIN.z) + (m["spot"] as Vector2), "LEVEL UP!", Color(1, 0.85, 0.3), TOWN_ORIGIN.y + 2.9)
	show_dialog("\"Let's go! I'm feeling stronger already.\"")


func close_dialog() -> void:
	state = "town"
	dialog_label.hide()


# ================================================================== QB career

func spawn_qb_play(mid: float, d: float, oc: Color, helm: Color) -> void:
	cov_skill = coverage_skill()
	var nums := [90, 91, 94, 97, 52, 54, 58, 24, 21, 33, 29]
	var drill: bool = cur.get("drill", false)
	# 7 ON 7 receivers: 1 = WR1 (left), 2 = WR2 (right), 3 = RB (checkdown)
	var setups := [
		{"slot": "WR1", "key": 1, "start": Vector2(los - 0.5, mid - 14.0), "routes": ["go", "slant", "out", "post", "curl", "comeback"]},
		{"slot": "WR2", "key": 2, "start": Vector2(los - 0.5, mid + 14.0), "routes": ["go", "slant", "out", "post", "curl", "comeback"]},
		{"slot": "RB", "key": 3, "start": Vector2(los - 4.5, mid + 2.5), "routes": ["flat", "wheel", "check"]},
		{"slot": "TE", "key": 4, "start": Vector2(los - 0.5, mid - 5.5), "routes": ["seam", "drag", "curl", "out"]},
	]
	if drill:
		setups = [{"slot": "WR1", "key": 1, "start": Vector2(los - 0.5, mid - 10.0), "routes": ["slant"]}]
	for st in setups:
		var pid: String = lineup[st["slot"]]
		var info := player_info(pid)
		var lv := mate_level(pid)
		var start: Vector2 = st["start"]
		var rname: String = (st["routes"] as Array).pick_random()
		var side := 1.0 if start.y > mid else -1.0
		var inward := -side
		var route := []
		var pts: Array = ROUTES[rname]
		for i in pts.size():
			var o: Vector2 = pts[i]
			var dx := o.x
			if i == pts.size() - 1 and rname in ["go", "post", "seam", "wheel"]:
				dx += 1.5 * rank("deep_shot") + (4.0 if has_perk("bomb_squad") else 0.0)
			# flat/wheel offsets are written toward the sideline (negative = outward)
			var dy := o.y * inward if not (rname in ["flat", "wheel"]) else -o.y * side
			route.append(Vector2(start.x + dx, clampf(start.y + dy, 1.5, FIELD_W - 1.5)))
		var base_spd := 7.0
		match SLOT_POS[st["slot"]]:
			"TE":
				base_spd = 6.3
			"RB":
				base_spd = 6.8
		var tag := Label3D.new()
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.text = "%d" % int(st["key"])
		tag.font_size = 90
		tag.pixel_size = 0.012
		tag.outline_size = 24
		tag.modulate = Color(1.0, 0.85, 0.2)
		figures_root.add_child(tag)
		var r := {"id": pid, "name": info["name"], "slot": st["slot"], "key": st["key"],
			"fig": make_lineman(HOME_JERSEY, HOME_HELMET, int(info["num"]), null, 0.9, 0.98) if st["slot"] == "TE" else make_skill(HOME_JERSEY, HOME_HELMET, int(info["num"])),
			"pos": start, "vel": Vector2.ZERO, "route": route, "wi": 0, "route_name": rname,
			"spd": (base_spd + lv * 0.15) * (1.0 + 0.04 * rank("pre_snap")) * (1.1 if has_perk("bomb_squad") else 1.0), "lv": lv, "tag": tag}
		receivers.append(r)

	if drill:
		var cb := make_def("CB", Vector2(los + 6.0, mid - 10.0), 6.7 + d * 0.03, d, oc, helm, 24)
		cb["cover"] = receivers[0]
		cb["cushion"] = 2.5
		cb["delay"] = 0.5
		defenders.append(cb)
	else:
		# Pass rush: 4 linemen on your tackles and guards; the center picks up a blitzing Mike
		var hold_base := lerpf(3.1, 1.9, cov_skill)   # weak leagues give you all day, great ones don't
		var line_slots := ["LT", "LG", "C", "RG", "RT"]
		var line_offs := [-5.2, -2.6, 0.0, 2.6, 5.2]
		var dl_offs := {"LT": -3.9, "LG": -1.3, "RG": 1.3, "RT": 3.9}
		var n := 0
		var mike := make_def("LB", Vector2(los + 4.5, mid + 0.5), 6.2 + d * 0.026, d, oc, helm, 55)
		mike["delay"] = 0.6   # he reads, then blitzes up the middle
		for i in 5:
			var slot: String = line_slots[i]
			var lid: String = lineup[slot]
			var lv := mate_level(lid)
			var ol := {"pos": Vector2(los - 0.3, mid + float(line_offs[i])), "fig": make_lineman(HOME_JERSEY, HOME_HELMET, int(player_info(lid)["num"])),
				"vel": Vector2.ZERO, "face": Vector2(1, 0), "state": "locked"}
			var target: Dictionary = mike
			if dl_offs.has(slot):
				target = make_def("DL", Vector2(los + 1.0, mid + float(dl_offs[slot])), 5.6 + d * 0.022, d, oc, helm, nums[n])
				n += 1
				defenders.append(target)
			lock_block(ol, target, randf_range(hold_base - 0.4, hold_base + 0.6) + (lv - 1) * 0.25)
			ol["give"] = float(ol["give"]) * maxf(1.0 - (lv - 1) * 0.07, 0.3)
			linemen.append(ol)
		defenders.append(mike)
		# Fullback stays in to block
		var fb_id: String = lineup["FB"]
		linemen.append({"pos": Vector2(los - 3.2, mid - 1.5), "fig": make_lineman(HOME_JERSEY, HOME_HELMET, int(player_info(fb_id)["num"]), null, 0.88, 0.96),
			"vel": Vector2.ZERO, "face": Vector2(1, 0), "state": "seek"})   # picks up whoever comes free
		# Coverage: corners on the wideouts, linebackers on your back and tight end, two safeties over the top
		var cb1 := make_def("CB", Vector2(los + 6.0, mid - 14.0), 6.8 + d * 0.03, d, oc, helm, 24)
		cb1["cover"] = receivers[0]
		cb1["cushion"] = 1.5
		var cb2 := make_def("CB", Vector2(los + 6.0, mid + 14.0), 6.8 + d * 0.03, d, oc, helm, 21)
		cb2["cover"] = receivers[1]
		cb2["cushion"] = 1.5
		var lb1 := make_def("LB", Vector2(los + 5.0, mid + 3.0), 6.2 + d * 0.026, d, oc, helm, 52)
		lb1["cover"] = receivers[2]
		lb1["cushion"] = 1.0
		var s1 := make_def("S", Vector2(los + 14.0, mid - 7.0), 6.8 + d * 0.03, d, oc, helm, 33)
		s1["cover"] = receivers[0]
		s1["cushion"] = 6.0
		var s2 := make_def("S", Vector2(los + 14.0, mid + 7.0), 6.8 + d * 0.03, d, oc, helm, 29)
		s2["cover"] = receivers[1]
		s2["cushion"] = 6.5
		for x in [cb1, cb2, lb1, s1, s2]:
			defenders.append(x)
		if receivers.size() >= 4:
			var lb2 := make_def("LB", Vector2(los + 4.5, mid - 4.0), 6.2 + d * 0.026, d, oc, helm, 58)
			lb2["cover"] = receivers[3]
			lb2["cushion"] = 1.0
			defenders.append(lb2)

	pass_state = "qb_pocket"
	(rb_fig["root"] as Node3D).rotation.y = 0.0
	for df in defenders:
		((df["fig"] as Dictionary)["root"] as Node3D).rotation.y = PI
	sync_figures(0.0)


func update_receivers(delta: float) -> void:
	for r in receivers:
		var rp: Vector2 = r["pos"]
		var target := rp
		var spd: float = float(r["spd"]) * (0.0 if play_time < 0.15 else 1.0)
		if pass_state == "ball_ctrl" and rp.distance_to(bc_pos) < 5.0:
			target = bc_pos + bc_dir * 1.5   # it's close: go get it (otherwise keep running your route)
		elif r.has("chase"):
			target = r["chase"]
			spd *= 1.1
		else:
			var route: Array = r["route"]
			var wi: int = r["wi"]
			if wi < route.size():
				target = route[wi]
				if rp.distance_to(target) < 0.5:
					r["wi"] = wi + 1
					if wi + 1 < route.size():
						# He made his cut: whoever's on him bites for a moment
						for d in defenders:
							if d.has("cover") and is_same(d["cover"], r):
								d["stumble"] = lerpf(0.55, 0.15, cov_skill)
			elif String(r.get("route_name", "")) == "screen":
				spd *= 0.3   # screen back: sit and wait for the ball
			else:
				# Route's done: keep working to get open for the QB (scramble drill)
				target = improv_target(r, delta)
				spd *= 0.85
		var np := rp.move_toward(target, spd * delta)
		r["vel"] = (np - rp) / maxf(delta, 0.0001)
		r["pos"] = np


func receiver_with_key(key: int) -> Dictionary:
	for r in receivers:
		if int(r["key"]) == key:
			return r
	return {}


func qb_throw(key: int) -> void:
	if not rb_fig.is_empty() and rb_fig.get("hero", false) and hero_anims.has("throw"):
		var thrower := rb_fig
		thrower["force"] = "throw"
		get_tree().create_timer(1.1).timeout.connect(func(): thrower.erase("force"))
	var r := receiver_with_key(key)
	if r.is_empty():
		return
	give_ball({})   # it's in the air now
	var arm := stat_val("arm")
	var acc := stat_val("accuracy")
	var ball_speed := pass_speed(throw_power)
	var rp: Vector2 = r["pos"]
	var flight := maxf(pos.distance_to(rp) / ball_speed, 0.35)
	var land := rp + (r["vel"] as Vector2) * flight
	if tp_land != Vector2.INF:
		# Throw Pick: you chose the spot, so the ball goes there (accuracy still wobbles it a bit)
		land = tp_land
		flight = maxf(pos.distance_to(land) / ball_speed, 0.35)
		tp_land = Vector2.INF
	var err := maxf(0.15, 2.4 - acc * 0.022)
	err *= 1.0 - 0.15 * rank("placement")
	err *= lerpf(0.85, 1.15, throw_power)   # touch passes are easier to place
	if has_perk("sniper") or god_mode:
		err = 0.0
	var miss := Vector2.from_angle(randf() * TAU) * err * randf()
	land += miss
	perfect_pass = miss.length() < 0.3 and pos.distance_to(rp) > 7.0
	play_sfx("spiral", 0.05, -6.0)
	if throw_power > 0.8:
		play_sfx("whoosh", 0.05, -4.0)
	throw_arc = lerpf(clampf(flight * 3.6, 3.0, 9.0), clampf(flight * 0.8, 0.4, 1.6), throw_power)
	land.y = clampf(land.y, 0.8, FIELD_W - 0.8)
	land.x = minf(land.x, FIELD_LEN - 0.5)
	ball_to = land
	ball_time = flight
	ball_t = 0.0
	ball_from = Vector3(pos.x, 2.2, pos.y)
	throw_target = r
	r["chase"] = land
	pass_state = "qb_air"
	vel = Vector2.ZERO
	ball_node.visible = true
	target_ring.visible = true
	target_ring.position = Vector3(land.x, 0.06, land.y)
	if throw_power < 0.3:
		popup(pos, "LOB!", Color(0.6, 0.9, 1.0))
	elif throw_power > 0.75:
		popup(pos, "BULLET!", Color(1.0, 0.6, 0.25))
	else:
		popup(pos, "THROW!", Color.WHITE)


func resolve_qb_catch() -> void:
	target_ring.visible = false
	ball_node.visible = false
	var r := throw_target
	release_catch_pose(r)
	var rp: Vector2 = r["pos"]
	if rp.distance_to(ball_to) > 1.8 and not god_mode:
		popup(ball_to, "OFF TARGET!", Color(1, 0.6, 0.6))
		pass_state = "done"
		end_play("incomplete")
		return
	var acc := stat_val("accuracy")
	var vis := stat_val("vision")
	var lv: int = r["lv"]
	var catch_c := 0.76 + vis * 0.0015 + (lv - 1) * 0.02
	catch_c += 0.02 * rank("touch") + 0.03 * rank("pinpoint")
	catch_c += 0.15 if has_perk("sniper") else 0.0
	catch_c += 0.15 if perfect_pass else 0.0
	catch_c += lerpf(0.06, -0.06, throw_power)   # bullets sting the hands
	# Is a defender there with him?
	var contest_r := lerpf(1.3, 2.1, cov_skill)
	var nearest: Dictionary = {}
	var nd := contest_r
	for d in defenders:
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		var dd := (d["pos"] as Vector2).distance_to(ball_to)
		if dd < nd:
			nd = dd
			nearest = d
	var close := clampf(1.0 - nd / contest_r, 0.0, 1.0) if not nearest.is_empty() else 0.0
	catch_c -= lerpf(0.08, 0.2, cov_skill) * close   # hands in his face
	if not nearest.is_empty() and not god_mode:
		var int_c := (0.04 + lerpf(0.1, 0.28, cov_skill) * close) * maxf(0.3, 1.0 - acc * 0.004)
		int_c *= 1.0 - 0.15 * rank("back_shoulder")
		int_c *= lerpf(1.3, 0.6, throw_power)   # lobs hang up for defenders, bullets get there first
		if has_perk("heavens_arrow") or perfect_pass:
			int_c = 0.0
		if randf() < int_c:
			popup(ball_to, "INTERCEPTED!", Color(1, 0.3, 0.3))
			impact(0.1)
			pass_state = "done"
			end_play("int")
			return
		if randf() < (0.08 + lerpf(0.25, 0.48, cov_skill) * close) * maxf(0.35, 1.0 - acc * 0.003) * lerpf(0.7, 1.1, throw_power):
			popup(ball_to, "BROKEN UP!", Color(1, 0.5, 0.5))
			pass_state = "done"
			end_play("incomplete")
			return
	if god_mode or randf() < catch_c:
		catch_by_receiver(r)
	else:
		popup(rp, "DROPPED!", Color(1, 0.5, 0.5))
		pass_state = "done"
		end_play("incomplete")


## The receiver caught it: you now control him with the normal running moves.
func catch_by_receiver(r: Dictionary) -> void:
	qb_completed = true
	caught_by = r["id"]
	if ball_to.x - los >= 15.0:
		qb_long = true
	# Your QB stays behind as a bystander
	qb_fig = rb_fig
	qb_pos = pos
	rb_fig = r["fig"]
	give_ball(rb_fig)
	pos = r["pos"]
	vel = r["vel"]
	var lv: int = r["lv"]
	match SLOT_POS[r["slot"]]:
		"TE":
			carrier_override = {"speed": 10 + lv * 4, "agility": 10 + lv * 3, "power": 25 + lv * 5, "break_tackle": 25 + lv * 5}
		"RB":
			carrier_override = {"speed": 18 + lv * 5, "agility": 22 + lv * 5, "power": 15 + lv * 4, "break_tackle": 18 + lv * 4}
		_:
			carrier_override = {"speed": 22 + lv * 6, "agility": 25 + lv * 5, "power": 6 + lv * 2, "break_tackle": 10 + lv * 3}
	receivers.erase(r)
	(r["tag"] as Label3D).queue_free()
	if ring_node:
		ring_node.reparent(rb_fig["root"], false)
	pass_state = "caught"
	ult_add(12.0)
	play_sfx("catch", 0.1, -2.0)
	perfect_catch()
	# Defenders who broke on the ball overrun it: you get a step to make a move
	catch_grace = 0.6
	juke_cd = 0.0
	spin_cd = 0.0
	truck_cd = 0.0
	for d in defenders:
		var dd := (d["pos"] as Vector2).distance_to(pos)
		if dd < 2.5 and float(d["stun"]) <= 0.0:
			d["stun"] = 0.45 if dd < 1.2 else 0.25
	ai_carrier = true   # the receiver runs it himself; you just watch
	anime_banner("CAUGHT! %s IS OFF AND RUNNING!" % String(r["name"]).to_upper(), Color(0.5, 1.0, 0.6))
	popup(pos, "CAUGHT!  %s" % r["name"], Color(1.0, 0.9, 0.3))
	impact(0.05)
	if ball_to.x - los >= 15.0:
		anime_banner("BIG PLAY!", Color(1.0, 0.85, 0.2))


# ================================================================== UI helpers

func flat_box(bg: Color, border: Color, bw: int = 2, radius: int = 12, margin: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


func mk_label(text: String, size: int, c: Color = Color.WHITE, outline: int = 4) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", outline)
	return l


func mk_bar(c: Color, sz: Vector2) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = sz
	b.add_theme_stylebox_override("background", flat_box(Color(0.1, 0.1, 0.15, 0.9), Color(0, 0, 0, 0.6), 1, 4, 0))
	b.add_theme_stylebox_override("fill", flat_box(c, c.lightened(0.3), 0, 4, 0))
	return b


func clear_children(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


# ================================================================== stats HUD

func build_hud(layer: CanvasLayer) -> void:
	hud_panel = PanelContainer.new()
	hud_panel.position = Vector2(12, 12)
	hud_panel.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.04, 0.1, 0.84), Color(1.0, 0.8, 0.25, 0.7), 2, 14, 12))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	hud_panel.add_child(v)
	hud_title = mk_label("", 21, GOLD_TXT, 5)
	hud_title.add_theme_font_override("font", head_font)
	v.add_child(hud_title)
	hud_sub = mk_label("", 14, Color(0.75, 0.82, 1.0))
	v.add_child(hud_sub)
	var xr := HBoxContainer.new()
	hud_xp = mk_bar(Color(1.0, 0.78, 0.2), Vector2(230, 10))
	hud_xp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xr.add_child(hud_xp)
	hud_xp_lbl = mk_label("", 13, Color(1.0, 0.9, 0.6))
	xr.add_child(hud_xp_lbl)
	v.add_child(xr)
	hud_res = mk_label("", 15)
	v.add_child(hud_res)
	for i in 4:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var nm := mk_label("", 14)
		nm.custom_minimum_size = Vector2(112, 0)
		var bar := mk_bar(Color.WHITE, Vector2(130, 11))
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var val := mk_label("", 14)
		row.add_child(nm)
		row.add_child(bar)
		row.add_child(val)
		v.add_child(row)
		hud_rows.append({"name": nm, "bar": bar, "val": val})
	hud_pts = mk_label("", 14, Color(0.5, 1.0, 0.6))
	v.add_child(hud_pts)
	hud_panel.visible = false
	layer.add_child(hud_panel)


func update_hud() -> void:
	if state == "menu":
		hud_panel.visible = false
		return
	hud_panel.visible = true
	hud_title.text = "%s   ·   LV %d" % ["QUARTERBACK" if career_pos == "QB" else "RUNNING BACK", level]
	hud_sub.text = "Season %d/%d   ·   %s   ·   %s   ·   %d-%d" % [season, MAX_SEASONS, LEAGUES[league_idx]["name"],
		("Week %d/%d" % [week + 1, GAMES_PER_SEASON]) if playoff_stage == "" else "PLAYOFFS", my_w(), my_l()]
	if not in_camp and drill_kind == "" and state in ["pre_snap", "play", "after_play"]:
		hud_sub.text = "LEGENDS %d - %d %s   ·   %s   ·   Drive %d/%d   ·   %s" % [home_score, away_score,
			opponent_name().split(" ")[1].to_upper(), period_name(), drive_num, DRIVES_PER_GAME, down_and_dist()]
	hud_xp.max_value = xp_to_next()
	hud_xp.value = xp
	hud_xp_lbl.text = "  XP %d / %d" % [xp, xp_to_next()]
	hud_res.text = "Gold %d      Energy %d/%d" % [gold, energy, MAX_ENERGY]
	var ks := stat_keys()
	for i in ks.size():
		var k: String = ks[i]
		var row: Dictionary = hud_rows[i]
		var base := int(stats[k])
		var gb := int(gear_bonus(k))
		(row["name"] as Label).text = "[%d] %s" % [i + 1, STAT_NAMES[k]]
		var bar: ProgressBar = row["bar"]
		bar.max_value = maxf(99.0, float(base + gb))
		bar.value = base + gb
		var fill := bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill:
			fill.bg_color = STAT_COLORS.get(k, Color.WHITE)
		(row["val"] as Label).text = "%d%s" % [base, ("  +%d gear" % gb) if gb > 0 else ""]
	var extra := []
	if points > 0:
		extra.append("Stat points: %d  (press P)" % points)
	if tree_points > 0:
		extra.append("Skill points: %d  (press T)" % tree_points)
	if prep_bonus > 0.0:
		extra.append("Practice boost: +%d%% next game" % int(prep_bonus * 100.0))
	if god_mode:
		extra.append("GOD MODE ON (G)")
	if not saved_stats.is_empty():
		extra.append("999 STATS ON (9)")
	hud_pts.text = "\n".join(PackedStringArray(extra))
	hud_pts.visible = extra.size() > 0


# ================================================================== skill tree (cards)

func build_tree_ui(layer: CanvasLayer) -> void:
	tree_dim = ColorRect.new()
	tree_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	tree_dim.color = Color(0, 0, 0, 0.6)
	tree_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tree_dim.hide()
	layer.add_child(tree_dim)
	tree_panel = PanelContainer.new()
	tree_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.98), GOLD, 2, 8, 12))
	tree_panel.hide()
	layer.add_child(tree_panel)


func rank(id: String) -> int:
	return int(perks.get(id, 0))


func path_nodes(b: int) -> Array:
	return (skill_tree()[b] as Dictionary)["nodes"]


func node_by_id(b: int, id: String) -> Dictionary:
	for nd in path_nodes(b):
		if nd["id"] == id:
			return nd
	return {}


## Can this skill take another rank right now? (parent has a rank, not maxed)
func node_open(b: int, nd: Dictionary) -> bool:
	if rank(nd["id"]) >= int(nd["max"]):
		return false
	return String(nd["req"]) == "" or rank(nd["req"]) > 0


func ranks_in_path(b: int) -> int:
	var n := 0
	for nd in path_nodes(b):
		n += rank(nd["id"])
	return n


func max_in_path(b: int) -> int:
	var n := 0
	for nd in path_nodes(b):
		n += int(nd["max"])
	return n


func first_open_node(b: int) -> int:
	var arr := path_nodes(b)
	for i in arr.size():
		if node_open(b, arr[i]):
			return i
	return 0


func open_tree() -> void:
	tree_return_state = state
	state = "tree"
	center.hide()
	dialog_label.hide()
	moves_label.hide()
	tree_sel_b = clampi(tree_sel_b, 0, skill_tree().size() - 1)
	tree_sel_n = first_open_node(tree_sel_b)
	refresh_tree()
	tree_dim.show()
	tree_panel.show()


func close_tree() -> void:
	tree_panel.hide()
	tree_dim.hide()
	state = tree_return_state
	if state == "after_play" or state == "game_over":
		refresh_center()
	elif state == "pre_snap":
		center.show()


func top_bar(title: String, sub: String) -> PanelContainer:
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 6, 10))
	var tb := HBoxContainer.new()
	tb.add_theme_constant_override("separation", 18)
	top.add_child(tb)
	tb.add_child(badge(44))
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.add_child(hdr(title, 26, GOLD_TXT))
	tv.add_child(hdr(sub, 13, Color(0.8, 0.84, 0.92)))
	tb.add_child(tv)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb.add_child(sp)
	for txt in ["LV. %d" % level, "XP %d / %d" % [xp, xp_to_next()],
			"SEASON %d   %s" % [season, ("WEEK %d" % (week + 1)) if playoff_stage == "" else "PLAYOFFS"]]:
		var l := hdr(txt, 19, Color(0.95, 0.95, 1.0))
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tb.add_child(l)
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(2, 30)
		bar.color = GOLD_DIM
		tb.add_child(bar)
	return top


## The "PLAYER PROFILE" card: portrait, level, attributes (used by the skill tree and the build screen).
func profile_panel(show_gear: bool) -> PanelContainer:
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 14))
	left.custom_minimum_size = Vector2(300, 0)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	left.add_child(lv)
	lv.add_child(hdr("PLAYER PROFILE", 16, GOLD_TXT))
	var pc := CenterContainer.new()
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", flat_box(Color(0.05, 0.08, 0.15), GOLD, 2, 6, 3))
	var face := TextureRect.new()
	face.texture = face_tex("you")
	face.custom_minimum_size = Vector2(140, 140)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(face)
	pc.add_child(frame)
	lv.add_child(pc)
	lv.add_child(hdr("JOSH  #%d" % JOSH_NUM, 26, Color.WHITE))
	lv.add_child(hdr("QUARTERBACK" if career_pos == "QB" else "RUNNING BACK", 15, GOLD_TXT))
	var lr := HBoxContainer.new()
	var ll := hdr("LV. %d" % level, 15, Color.WHITE)
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lr.add_child(ll)
	lr.add_child(hdr("%d / %d XP" % [xp, xp_to_next()], 14, Color(0.85, 0.88, 0.95)))
	lv.add_child(lr)
	var xb := mk_bar(GOLD, Vector2(270, 9))
	xb.max_value = xp_to_next()
	xb.value = xp
	lv.add_child(xb)
	lv.add_child(hdr("ATTRIBUTES", 15, GOLD_TXT))
	for k in stat_keys():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", flat_box(STAT_COLORS.get(k, Color.WHITE), Color(0, 0, 0, 0), 0, 5, 0))
		row.add_child(dot)
		var nm := mk_label(STAT_NAMES[k], 15, Color(0.9, 0.92, 0.97), 2)
		nm.custom_minimum_size = Vector2(104, 0)
		row.add_child(nm)
		var v := int(stat_val(k))
		var vl := hdr(str(v), 15, Color.WHITE)
		vl.custom_minimum_size = Vector2(34, 0)
		row.add_child(vl)
		var sb := seg_bar(float(v), 99.0, STAT_COLORS.get(k, Color.WHITE))
		sb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(sb)
		lv.add_child(row)
	if show_gear:
		lv.add_child(hdr("GEAR", 15, GOLD_TXT))
		for slot in ["Helmet", "Pads", "Gloves", "Cleats"]:
			var g := gear_by_id(equipped.get(slot, ""))
			var gr := HBoxContainer.new()
			var sl := mk_label(slot, 14, Color(0.7, 0.75, 0.85), 2)
			sl.custom_minimum_size = Vector2(70, 0)
			gr.add_child(sl)
			var gc := Color.html(RARITY_COLORS.get(g.get("rarity", ""), "#666a75")) if not g.is_empty() else Color(0.45, 0.48, 0.55)
			gr.add_child(mk_label(String(g.get("name", "nothing equipped")), 14, gc, 2))
			lv.add_child(gr)
	return left


func bottom_points(label: String, n: int) -> PanelContainer:
	var pts := PanelContainer.new()
	pts.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 6, 10))
	pts.custom_minimum_size = Vector2(300, 0)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 14)
	ph.add_child(badge(52))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	pv.add_child(hdr(label, 14, Color(0.85, 0.88, 0.95)))
	pv.add_child(hdr(str(n), 34, Color.WHITE))
	ph.add_child(pv)
	pts.add_child(ph)
	return pts


## Branching skill tree with ranks: profile | graph | selected skill.
## Arrow keys / WASD move to the nearest skill in that direction (GL-034).
## Up/down: the row above/below in this path. Left/right: the next skill on this row,
## or into the next path when you're at the edge.
func tree_move(dx: int, dy: int) -> void:
	var nodes := path_nodes(tree_sel_b)
	if nodes.is_empty():
		return
	var cur: Dictionary = nodes[clampi(tree_sel_n, 0, nodes.size() - 1)]
	var row := int(cur["row"])
	var col := float(cur["col"])
	var best := -1
	var best_d := 999.0
	for i in nodes.size():
		var nd: Dictionary = nodes[i]
		var r := int(nd["row"])
		var c := float(nd["col"])
		if dy != 0 and r == row + dy:
			var d := absf(c - col)
			if d < best_d:
				best_d = d
				best = i
		elif dx != 0 and r == row and signf(c - col) == float(dx):
			var d2 := absf(c - col)
			if d2 < best_d:
				best_d = d2
				best = i
	if best >= 0:
		tree_sel_n = best
	elif dx != 0:
		var nb := skill_tree().size()
		tree_sel_b = (tree_sel_b + dx + nb) % nb
		# land on the same row in the new path if it has one
		var nn := path_nodes(tree_sel_b)
		tree_sel_n = first_open_node(tree_sel_b)
		var bd := 999.0
		for i in nn.size():
			var nd2: Dictionary = nn[i]
			if int(nd2["row"]) == row:
				var d3 := absf(float(nd2["col"]) + float(dx) * 2.0)   # enter from the near side
				if d3 < bd:
					bd = d3
					tree_sel_n = i
	refresh_tree()


func refresh_tree() -> void:
	clear_children(tree_panel)
	var tree := skill_tree()
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	tree_panel.add_child(root)
	root.add_child(top_bar("GRIDIRON LEGENDS", "SKILL TREE"))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	body.add_child(profile_panel(false))

	# ---------- graph
	var mid := PanelContainer.new()
	mid.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 12))
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	mid.add_child(mv)
	mv.add_child(hdr("SKILL TREE", 17, GOLD_TXT))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	for b in tree.size():
		var br: Dictionary = tree[b]
		var colc := Color.html(br["color"])
		var on := b == tree_sel_b
		var tab := PanelContainer.new()
		tab.add_theme_stylebox_override("panel", flat_box(Color(0.08, 0.12, 0.2) if on else Color(0.03, 0.05, 0.09),
			colc if on else Color(0.2, 0.25, 0.35), 2 if on else 1, 6, 8))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var th := HBoxContainer.new()
		th.alignment = BoxContainer.ALIGNMENT_CENTER
		th.add_theme_constant_override("separation", 8)
		var cd := Panel.new()
		cd.custom_minimum_size = Vector2(14, 14)
		cd.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cd.add_theme_stylebox_override("panel", flat_box(colc, Color(0, 0, 0, 0), 0, 7, 0))
		th.add_child(cd)
		th.add_child(hdr("%s  %d/%d" % [br["name"], ranks_in_path(b), max_in_path(b)], 14, Color.WHITE if on else Color(0.7, 0.75, 0.85)))
		tab.add_child(th)
		tabs.add_child(tab)
	mv.add_child(tabs)

	var gw := maxf(600.0, 136.0 * float(tree.size()))   # 5 paths for RBs (KI added)
	var graph := Control.new()
	graph.custom_minimum_size = Vector2(gw, 440)
	mv.add_child(graph)
	var colw := gw / float(tree.size())
	var hub := Vector2(gw * 0.5, 16.0)
	var row_y := func(r: int) -> float: return 56.0 + r * 82.0
	var node_xy := func(b: int, nd: Dictionary) -> Vector2:
		return Vector2(colw * (b + 0.5) + float(nd["col"]) * colw * 0.27, row_y.call(int(nd["row"])))
	# Lines
	for b in tree.size():
		for nd in path_nodes(b):
			var c: Vector2 = node_xy.call(b, nd)
			var col := BLUE_LINE.darkened(0.35)
			if rank(nd["id"]) > 0:
				col = GOLD
			elif node_open(b, nd):
				col = GOLD_DIM
			if String(nd["req"]) == "":
				add_line(graph, [hub, Vector2(hub.x, 34.0), Vector2(c.x, 34.0), c], col)
			else:
				var p: Vector2 = node_xy.call(b, node_by_id(b, nd["req"]))
				var my := (p.y + c.y) * 0.5
				add_line(graph, [p, Vector2(p.x, my), Vector2(c.x, my), c], col)
	var hubn := node_circle(26.0, GOLD, Color(1.0, 0.9, 0.5), 3)
	hubn.position = hub - Vector2(13, 13)
	graph.add_child(hubn)
	# Nodes
	for b in tree.size():
		var br2: Dictionary = tree[b]
		var colc2 := Color.html(br2["color"])
		var arr := path_nodes(b)
		for i in arr.size():
			var nd: Dictionary = arr[i]
			var rk := rank(nd["id"])
			var mx := int(nd["max"])
			var opened := node_open(b, nd)
			var locked := rk == 0 and not opened
			var c: Vector2 = node_xy.call(b, nd)
			var ult := mx == 1 and String(nd["name"]) == String(nd["name"]).to_upper()
			var r := 22.0 if ult else 19.0
			if b == tree_sel_b and i == tree_sel_n:
				var glow := node_circle(r * 2.0 + 14.0, Color(0, 0, 0, 0), Color(0.45, 0.85, 1.0), 3)
				glow.position = c - Vector2(r + 7, r + 7)
				graph.add_child(glow)
			var fill := Color(0.06, 0.09, 0.16)
			var border := Color(0.3, 0.38, 0.52)
			if rk >= mx:
				fill = Color(0.86, 0.66, 0.24)
				border = Color(1.0, 0.88, 0.45)
			elif rk > 0:
				fill = Color(0.3, 0.22, 0.08)
				border = GOLD
			elif opened:
				border = colc2
			var n := node_circle(r * 2.0, fill, border, 3 if not locked else 2)
			n.position = c - Vector2(r, r)
			graph.add_child(n)
			if locked:
				var lk := lock_icon(Color(0.6, 0.68, 0.82))
				lk.position = c - Vector2(9, 11)
				graph.add_child(lk)
			else:
				var inner := hdr("U" if ult else str(rk), 16, Color(0.08, 0.06, 0.02) if rk >= mx else (GOLD_TXT if rk > 0 else colc2))
				inner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				inner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				inner.position = c - Vector2(r, r)
				inner.size = Vector2(r * 2.0, r * 2.0)
				graph.add_child(inner)
			# Name under the node, wrapped to fit (GL-035); rank to the right so lines don't cross it
			var nm := mk_label(String(nd["name"]), 12, Color.WHITE if not locked else Color(0.6, 0.64, 0.72), 3)
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nm.position = c + Vector2(-46, r + 1)
			nm.size = Vector2(92, 32)
			graph.add_child(nm)
			var rkl := hdr("%d/%d" % [rk, mx], 11, GOLD_TXT if rk > 0 else Color(0.55, 0.6, 0.7))
			rkl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			rkl.position = c + Vector2(r + 3, -8)
			rkl.size = Vector2(34, 14)
			graph.add_child(rkl)
	body.add_child(mid)

	# ---------- selected skill
	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 14))
	right.custom_minimum_size = Vector2(320, 0)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right.add_child(rv)
	var sbr: Dictionary = tree[tree_sel_b]
	var scol := Color.html(sbr["color"])
	var sarr := path_nodes(tree_sel_b)
	tree_sel_n = clampi(tree_sel_n, 0, sarr.size() - 1)
	var snd: Dictionary = sarr[tree_sel_n]
	var srk := rank(snd["id"])
	var smx := int(snd["max"])
	var sopen := node_open(tree_sel_b, snd)
	rv.add_child(hdr("SELECTED SKILL", 16, GOLD_TXT))
	var title := hdr(String(snd["name"]).to_upper(), 24, Color.WHITE)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(290, 0)
	rv.add_child(title)
	rv.add_child(hdr("%s PATH  ·  TIER %d" % [sbr["name"], int(snd["row"]) + 1], 14, scol))
	var db := PanelContainer.new()
	db.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 4, 12))
	var dl := mk_label(String(snd["desc"]), 16, Color(0.9, 0.92, 0.97), 2)
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.custom_minimum_size = Vector2(266, 44)
	db.add_child(dl)
	rv.add_child(db)
	var rk2 := PanelContainer.new()
	rk2.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 4, 12))
	var rkv := VBoxContainer.new()
	rkv.add_theme_constant_override("separation", 4)
	rkv.add_child(hdr("CURRENT RANK", 13, Color(0.75, 0.8, 0.9)))
	var rkh := HBoxContainer.new()
	rkh.add_theme_constant_override("separation", 12)
	rkh.add_child(hdr("%d / %d" % [srk, smx], 30, GOLD_TXT))
	var dia := HBoxContainer.new()
	dia.add_theme_constant_override("separation", 10)
	dia.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for i in smx:
		dia.add_child(diamond(GOLD if i < srk else Color(0, 0, 0, 0), GOLD))
	rkh.add_child(dia)
	rkv.add_child(rkh)
	var ch := HBoxContainer.new()
	var cl := hdr("UPGRADE COST", 14, Color(0.85, 0.88, 0.95))
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch.add_child(cl)
	ch.add_child(hdr("1 SKILL POINT", 14, GOLD_TXT))
	rkv.add_child(ch)
	rk2.add_child(rkv)
	rv.add_child(rk2)
	if srk < smx:
		rv.add_child(hdr("NEXT RANK BONUS (RANK %d)" % (srk + 1), 14, GOLD_TXT))
		var nb := mk_label("+  " + String(snd["per"]), 16, Color(0.55, 0.85, 1.0), 2)
		rv.add_child(nb)
	var status := ""
	var stc := Color(0.6, 0.66, 0.78)
	if srk >= smx:
		status = "MAXED OUT"
		stc = Color(0.5, 1.0, 0.6)
	elif not sopen:
		status = "LOCKED — needs 1 rank in %s" % node_by_id(tree_sel_b, snd["req"]).get("name", "?")
	elif tree_points <= 0:
		status = "NEED A SKILL POINT — LEVEL UP!"
		stc = GOLD_TXT
	else:
		status = "READY TO UPGRADE"
		stc = GOLD_TXT
	var stl := hdr(status, 13, stc)
	stl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stl.custom_minimum_size = Vector2(290, 0)
	rv.add_child(stl)
	rv.add_child(gold_button("UPGRADE SKILL   [ENTER]" if srk < smx else "MAXED", sopen and tree_points > 0, Vector2(290, 50)))
	body.add_child(right)

	# ---------- bottom bar
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 10)
	bot.add_child(bottom_points("AVAILABLE SKILL POINTS", tree_points))
	var rs := dark_button("RESPEC   [R]", "RESET ALL SKILLS, GET POINTS BACK", Vector2(330, 70))
	rs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot.add_child(rs)
	bot.add_child(gold_button("DONE   [T]", true, Vector2(330, 70)))
	root.add_child(bot)
	var hint := mk_label("ARROWS / WASD  move     Q / E  switch path     ENTER  rank up     1-%d  quick-upgrade a path" % tree.size(), 13, Color(0.6, 0.66, 0.78), 2)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)
	tree_panel.reset_size()


func upgrade_node(b: int, i: int) -> bool:
	if tree_points <= 0:
		return false
	var nd: Dictionary = path_nodes(b)[i]
	if not node_open(b, nd):
		return false
	perks[nd["id"]] = rank(nd["id"]) + 1
	tree_points -= 1
	var br: Dictionary = skill_tree()[b]
	anime_banner("%s  RANK %d!" % [String(nd["name"]).to_upper(), rank(nd["id"])], Color.html(br["color"]))
	return true


## Quick key: rank up the first open skill in a path.
func buy_perk(branch: int) -> void:
	if branch < 0 or branch >= skill_tree().size():
		return
	tree_sel_b = branch
	tree_sel_n = first_open_node(branch)
	upgrade_node(tree_sel_b, tree_sel_n)
	refresh_tree()
	update_hud()


func buy_selected() -> void:
	upgrade_node(tree_sel_b, tree_sel_n)
	refresh_tree()
	update_hud()


func respec() -> void:
	var refund := 0
	for b in skill_tree().size():
		for nd in path_nodes(b):
			refund += rank(nd["id"])
			perks.erase(nd["id"])
	if refund > 0:
		tree_points += refund
		anime_banner("SKILLS RESET  +%d POINTS" % refund, Color(0.45, 0.85, 1.0))
	tree_sel_n = 0
	refresh_tree()
	update_hud()


# ================================================================== player build screen (P)

const STAT_DESC = DataSkills.STAT_DESC   # data/skills.gd


func build_build_ui(layer: CanvasLayer) -> void:
	build_panel = PanelContainer.new()
	build_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.98), GOLD, 2, 8, 12))
	build_panel.hide()
	layer.add_child(build_panel)


func open_build() -> void:
	build_return_state = state
	state = "build"
	center.hide()
	dialog_label.hide()
	moves_label.hide()
	refresh_build()
	tree_dim.show()
	build_panel.show()


func close_build() -> void:
	build_panel.hide()
	tree_dim.hide()
	state = build_return_state
	if state == "after_play" or state == "game_over":
		refresh_center()
	elif state == "pre_snap":
		center.show()


func refresh_build() -> void:
	clear_children(build_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	build_panel.add_child(root)
	root.add_child(top_bar("GRIDIRON LEGENDS", "PLAYER BUILD"))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	body.add_child(profile_panel(true))
	var mid := PanelContainer.new()
	mid.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 14))
	mid.custom_minimum_size = Vector2(900, 0)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	mid.add_child(mv)
	mv.add_child(hdr("ATTRIBUTES", 17, GOLD_TXT))
	var ks := stat_keys()
	build_sel = clampi(build_sel, 0, ks.size() - 1)
	for i in ks.size():
		var k: String = ks[i]
		var colc: Color = STAT_COLORS.get(k, Color.WHITE)
		var sel := i == build_sel
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", flat_box(Color(0.08, 0.12, 0.22) if sel else Color(0.03, 0.05, 0.09),
			GOLD if sel else Color(0.2, 0.25, 0.35), 3 if sel else 1, 8, 12))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(16, 16)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", flat_box(colc, Color(0, 0, 0, 0), 0, 8, 0))
		h.add_child(dot)
		var nv := VBoxContainer.new()
		nv.custom_minimum_size = Vector2(330, 0)
		nv.add_theme_constant_override("separation", 2)
		nv.add_child(hdr("[%d]  %s" % [i + 1, String(STAT_NAMES[k]).to_upper()], 20, Color.WHITE))
		var ds := mk_label(STAT_DESC.get(k, ""), 14, Color(0.72, 0.77, 0.86), 2)
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(330, 0)
		nv.add_child(ds)
		h.add_child(nv)
		var base := int(stats[k])
		var gb := int(gear_bonus(k))
		var bv := VBoxContainer.new()
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_child(seg_bar(float(base + gb), 99.0, colc, 20))
		bv.add_child(mk_label("%d base%s" % [base, ("   +%d from gear" % gb) if gb > 0 else ""], 13, Color(0.7, 0.75, 0.85), 2))
		h.add_child(bv)
		var vl := hdr(str(base + gb), 34, colc)
		vl.custom_minimum_size = Vector2(70, 0)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(vl)
		var plus := gold_button("+1", points > 0 and sel, Vector2(64, 50))
		plus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(plus)
		card.add_child(h)
		mv.add_child(card)
	body.add_child(mid)
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 10)
	bot.add_child(bottom_points("AVAILABLE STAT POINTS", points))
	var info := dark_button("+4 STAT POINTS EVERY LEVEL", "MORE FROM THE TRAINING HALL IN TOWN", Vector2(330, 70))
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot.add_child(info)
	bot.add_child(gold_button("DONE   [P]", true, Vector2(330, 70)))
	root.add_child(bot)
	var hint := mk_label("W/S  pick an attribute     ENTER or D  add a point     1-4  quick-add", 13, Color(0.6, 0.66, 0.78), 2)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)
	build_panel.reset_size()


# ================================================================== team stats screen (K)

func build_stats_ui(layer: CanvasLayer) -> void:
	stats_panel = PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.98), GOLD, 2, 8, 12))
	stats_panel.hide()
	layer.add_child(stats_panel)


func open_stats() -> void:
	stats_return_state = state
	state = "stats"
	center.hide()
	dialog_label.hide()
	moves_label.hide()
	refresh_stats()
	tree_dim.show()
	stats_panel.show()


func close_stats() -> void:
	stats_panel.hide()
	tree_dim.hide()
	state = stats_return_state
	if state == "after_play" or state == "game_over":
		refresh_center()
	elif state == "pre_snap":
		center.show()


func cell(text: String, w: float, c: Color, size: int = 15, head: bool = false, align_right: bool = false) -> Label:
	var l := hdr(text, size, c) if head else mk_label(text, size, c, 2)
	l.custom_minimum_size = Vector2(w, 0)
	l.clip_text = true
	if align_right:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


func table_row(cells: Array, bg: Color, border: Color, bw: int = 0) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", flat_box(bg, border, bw, 4, 6))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	for c in cells:
		h.add_child(c)
	pc.add_child(h)
	return pc


func refresh_stats() -> void:
	clear_children(stats_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	stats_panel.add_child(root)
	root.add_child(top_bar("GRIDIRON LEGENDS", "TEAM STATS"))
	# Tabs
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	var names := ["THIS GAME", "SEASON %d" % season, "CAREER", "STANDINGS", "LEADERS", "HISTORY"]
	for i in 6:
		var on := i == stats_tab
		var tab := PanelContainer.new()
		tab.add_theme_stylebox_override("panel", flat_box(Color(0.3, 0.22, 0.06) if on else Color(0.03, 0.05, 0.09),
			GOLD if on else Color(0.2, 0.25, 0.35), 2 if on else 1, 6, 8))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tl := hdr("[%d] %s" % [i + 1, names[i]], 14, Color.WHITE if on else Color(0.7, 0.75, 0.85))
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.add_child(tl)
		tabs.add_child(tab)
	root.add_child(tabs)
	var body := PanelContainer.new()
	body.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 14))
	body.custom_minimum_size = Vector2(1140, 0)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 8)
	body.add_child(bv)
	root.add_child(body)
	if stats_tab == 3:
		fill_standings(bv)
	elif stats_tab == 4:
		fill_leaders(bv)
	elif stats_tab == 5:
		fill_history(bv)
	else:
		fill_player_stats(bv)
	var hint := mk_label("1-6  switch tab        K or ESC  close", 13, Color(0.6, 0.66, 0.78), 2)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)
	stats_panel.reset_size()


func fill_player_stats(bv: VBoxContainer) -> void:
	var src: Dictionary = [game_stats, season_stats, career_stats][stats_tab]
	if stats_tab == 0 and not in_camp and not league_teams.is_empty():
		var sc := hdr("LEGENDS  %d   —   %d  %s" % [home_score, away_score, opponent_name().to_upper()], 22, Color.WHITE)
		sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(sc)
	# Leader cards
	bv.add_child(hdr("TEAM LEADERS", 16, GOLD_TXT))
	var leaders := HBoxContainer.new()
	leaders.add_theme_constant_override("separation", 10)
	for spec in [["PASSING", "pass_yds", "pass_att"], ["RUSHING", "rush_yds", "rush_att"], ["RECEIVING", "rec_yds", "rec"]]:
		var best := ""
		var best_v := -99999
		for id in src:
			var d: Dictionary = src[id]
			if int(d.get(spec[2], 0)) > 0 and int(d.get(spec[1], 0)) > best_v:
				best_v = int(d.get(spec[1], 0))
				best = id
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 6, 10))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", flat_box(Color(0.05, 0.08, 0.15), GOLD, 2, 4, 2))
		var face := TextureRect.new()
		face.custom_minimum_size = Vector2(64, 64)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if best != "":
			face.texture = face_tex(best)
		frame.add_child(face)
		h.add_child(frame)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.add_child(hdr("%s LEADER" % spec[0], 13, GOLD_TXT))
		if best == "":
			v.add_child(hdr("—", 22, Color(0.6, 0.64, 0.72)))
		else:
			var d2: Dictionary = src[best]
			v.add_child(hdr(pname(best), 19, Color.WHITE))
			var line := ""
			match spec[0]:
				"PASSING":
					line = "%d/%d  ·  %d YDS  ·  %d TD" % [int(d2.get("pass_cmp", 0)), int(d2.get("pass_att", 0)), int(d2.get("pass_yds", 0)), int(d2.get("pass_td", 0))]
				"RUSHING":
					line = "%d CAR  ·  %d YDS  ·  %d TD" % [int(d2.get("rush_att", 0)), int(d2.get("rush_yds", 0)), int(d2.get("rush_td", 0))]
				_:
					line = "%d REC  ·  %d YDS  ·  %d TD" % [int(d2.get("rec", 0)), int(d2.get("rec_yds", 0)), int(d2.get("rec_td", 0))]
			v.add_child(hdr(line, 14, Color(0.55, 0.85, 1.0)))
		h.add_child(v)
		card.add_child(h)
		leaders.add_child(card)
	bv.add_child(leaders)
	# Table
	bv.add_child(hdr("PLAYER STATS", 16, GOLD_TXT))
	var widths := [230.0, 50.0, 60.0, 60.0, 90.0, 50.0, 50.0, 60.0, 90.0, 60.0, 90.0, 70.0]
	var heads := ["PLAYER", "POS", "CMP", "ATT", "PASS YDS", "TD", "INT", "CAR", "RUSH YDS", "REC", "REC YDS", "TOT TD"]
	var hc := []
	for i in heads.size():
		hc.append(cell(heads[i], widths[i], GOLD_TXT, 13, true, i > 1))
	bv.add_child(table_row(hc, Color(0.06, 0.08, 0.13), GOLD_DIM, 1))
	var ids := src.keys()
	ids.sort_custom(func(a, b): return total_yards(src[a]) > total_yards(src[b]))
	if ids.is_empty():
		var none := mk_label("No stats yet. Play some games!", 16, Color(0.65, 0.7, 0.8), 2)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(none)
	var shown := 0
	for id in ids:
		if shown >= 12:
			break
		shown += 1
		var d: Dictionary = src[id]
		var you: bool = id == "you"
		var tot := int(d.get("pass_td", 0)) + int(d.get("rush_td", 0)) + int(d.get("rec_td", 0))
		var vals := [pname(id), String(player_info(id)["pos"]), d.get("pass_cmp", 0), d.get("pass_att", 0), d.get("pass_yds", 0),
			d.get("pass_td", 0), d.get("pass_int", 0), d.get("rush_att", 0), d.get("rush_yds", 0), d.get("rec", 0), d.get("rec_yds", 0), tot]
		var cs := []
		for i in vals.size():
			cs.append(cell(str(vals[i]), widths[i], GOLD_TXT if you else Color(0.92, 0.94, 0.98), 15, i == 0 and you, i > 1))
		var bg := Color(0.2, 0.15, 0.05) if you else (Color(0.05, 0.075, 0.13) if shown % 2 == 0 else Color(0.035, 0.055, 0.1))
		bv.add_child(table_row(cs, bg, GOLD if you else Color(0, 0, 0, 0), 1 if you else 0))


func fill_standings(bv: VBoxContainer) -> void:
	if league_teams.is_empty():
		bv.add_child(hdr("The league starts after training camp.", 18, Color(0.7, 0.75, 0.85)))
		return
	var h := hdr("%s   ·   SEASON %d   ·   %s" % [String(LEAGUES[league_idx]["name"]).to_upper(), season,
		("WEEK %d OF %d" % [mini(week + 1, GAMES_PER_SEASON), GAMES_PER_SEASON]) if playoff_stage == "" else "PLAYOFFS"], 20, Color.WHITE)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(h)
	var widths := [50.0, 330.0, 60.0, 60.0, 70.0, 70.0, 80.0, 330.0]
	var heads := ["#", "TEAM", "W", "L", "PF", "PA", "DIFF", "STAR PLAYER"]
	var hc := []
	for i in heads.size():
		hc.append(cell(heads[i], widths[i], GOLD_TXT, 13, true, i >= 2 and i <= 6))
	bv.add_child(table_row(hc, Color(0.06, 0.08, 0.13), GOLD_DIM, 1))
	var order := standings_order()
	for r in order.size():
		var tm: Dictionary = league_teams[order[r]]
		var you: bool = tm["you"]
		var diff := int(tm["pf"]) - int(tm["pa"])
		var vals := [str(r + 1), String(tm["name"]) + ("  (YOU)" if you else ""), str(tm["w"]), str(tm["l"]), str(tm["pf"]), str(tm["pa"]),
			("+%d" % diff) if diff > 0 else str(diff), "" if you else "%s  (%s)" % [tm["star"], tm["star_role"]]]
		var cs := []
		for i in vals.size():
			var col := Color(0.92, 0.94, 0.98)
			if i == 0 and r < 3:
				col = Color(0.5, 1.0, 0.6)
			if you:
				col = GOLD_TXT
			if i == 7:
				col = Color(1.0, 0.8, 0.35) if not you else col
			cs.append(cell(vals[i], widths[i], col, 15, i <= 1, i >= 2 and i <= 6))
		var bg := Color(0.2, 0.15, 0.05) if you else (Color(0.05, 0.075, 0.13) if r % 2 == 0 else Color(0.035, 0.055, 0.1))
		bv.add_child(table_row(cs, bg, GOLD if you else Color(0, 0, 0, 0), 1 if you else 0))
		if r == 2:
			var line := ColorRect.new()
			line.custom_minimum_size = Vector2(0, 2)
			line.color = Color(0.5, 1.0, 0.6, 0.8)
			bv.add_child(line)
	var foot := mk_label("Top 3 make the playoffs (green line).  #1 gets a bye to the championship, #2 plays #3.  Make the playoffs to move up a league.", 14, Color(0.7, 0.8, 0.75), 2)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(foot)


# ================================================================== menu art helpers

func setup_theme() -> void:
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	sf.font_weight = 600
	ui_font = sf
	var th := Theme.new()
	th.default_font = sf
	th.default_font_size = 16
	get_tree().root.theme = th
	head_font = FontVariation.new()
	head_font.base_font = sf
	head_font.spacing_glyph = 2
	head_font.variation_embolden = 0.5


## Uppercase-style header label in the bold, letter-spaced font.
func hdr(text: String, size: int, c: Color) -> Label:
	var l := mk_label(text, size, c, 3)
	l.add_theme_font_override("font", head_font)
	return l


func seg_bar(value: float, maxv: float, col: Color, segs: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	var filled := clampf(value / maxv, 0.0, 1.0) * segs
	for i in segs:
		var c := ColorRect.new()
		c.custom_minimum_size = Vector2(9, 11)
		c.color = col if float(i) + 0.5 <= maxf(filled, 0.6) else Color(0.12, 0.15, 0.22)
		h.add_child(c)
	return h


func node_circle(d: float, fill: Color, border: Color, bw: int) -> Panel:
	var p := Panel.new()
	p.size = Vector2(d, d)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", flat_box(fill, border, bw, int(d), 0))
	return p


func add_line(parent: Control, pts: Array, col: Color) -> void:
	var ln := Line2D.new()
	for pt in pts:
		ln.add_point(pt)
	ln.width = 3.0
	ln.default_color = col
	ln.joint_mode = Line2D.LINE_JOINT_ROUND
	parent.add_child(ln)


func lock_icon(col: Color) -> Control:
	var c := Control.new()
	c.size = Vector2(18, 22)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shackle := Panel.new()
	shackle.position = Vector2(3, 0)
	shackle.size = Vector2(12, 12)
	var ss := flat_box(Color(0, 0, 0, 0), col, 2, 6, 0)
	shackle.add_theme_stylebox_override("panel", ss)
	c.add_child(shackle)
	var body := ColorRect.new()
	body.position = Vector2(0, 9)
	body.size = Vector2(18, 13)
	body.color = col
	c.add_child(body)
	return c


func diamond(fill: Color, border: Color) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(16, 16)
	var p := Panel.new()
	p.size = Vector2(12, 12)
	p.position = Vector2(8, -0.5)
	p.rotation = PI * 0.25
	p.add_theme_stylebox_override("panel", flat_box(fill, border, 2, 1, 0))
	c.add_child(p)
	return c


## Round gold badge with a diamond, like a team crest.
func badge(d: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(d, d)
	var outer := node_circle(d, Color(0.08, 0.1, 0.16), GOLD, 3)
	c.add_child(outer)
	var dm := Panel.new()
	var s := d * 0.36
	dm.size = Vector2(s, s)
	dm.pivot_offset = Vector2(s, s) * 0.5
	dm.position = Vector2(d, d) * 0.5 - Vector2(s, s) * 0.5
	dm.rotation = PI * 0.25
	dm.add_theme_stylebox_override("panel", flat_box(GOLD, Color(1.0, 0.9, 0.55), 2, 2, 0))
	c.add_child(dm)
	return c


func gold_button(text: String, enabled: bool, sz: Vector2) -> PanelContainer:
	var b := PanelContainer.new()
	b.custom_minimum_size = sz
	var bg := Color(0.78, 0.58, 0.2) if enabled else Color(0.18, 0.17, 0.15)
	b.add_theme_stylebox_override("panel", flat_box(bg, Color(1.0, 0.86, 0.45) if enabled else Color(0.35, 0.32, 0.25), 2, 8, 10))
	var l := hdr(text, 19, Color(0.08, 0.05, 0.01) if enabled else Color(0.55, 0.52, 0.45))
	l.add_theme_constant_override("outline_size", 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	return b


func dark_button(text: String, sub: String, sz: Vector2) -> PanelContainer:
	var b := PanelContainer.new()
	b.custom_minimum_size = sz
	b.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), Color(0.45, 0.5, 0.6), 1, 8, 10))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	var l := hdr(text, 20, Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var s := hdr(sub, 12, Color(0.65, 0.7, 0.8))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	b.add_child(v)
	return b


# ================================================================== depth chart

func ovr(id: String) -> int:
	if id == "you":
		var tot := 0.0
		for k in stat_keys():
			tot += minf(stat_val(k), 99.0)
		return clampi(int(40.0 + tot / 4.0 * 0.6), 40, 99)
	var keys := pos_stats(String(player_info(id).get("pos", "OL")))
	var tot := 0
	for k in keys:
		tot += mate_stat(id, String(k[0]))
	return clampi(tot / maxi(keys.size(), 1), 1, 99)


func depth_entries(gi: int) -> Array:
	var g: Dictionary = DEPTH_GROUPS[gi]
	var out := []
	for slot in g["slots"]:
		out.append({"id": lineup.get(slot, ""), "slot": slot})
	var starters := lineup.values()
	var backups := []
	for r in roster:
		if r["pos"] == g["pos"] and not starters.has(r["id"]):
			backups.append(r["id"])
	backups.sort_custom(func(a, b): return ovr(a) > ovr(b))
	for b in backups:
		out.append({"id": b, "slot": ""})
	return out


func build_team_ui(layer: CanvasLayer) -> void:
	# Madden-style depth chart: title, position bar, column header, featured player, rows, footer
	team_panel = PanelContainer.new()
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.015, 0.025, 0.06, 0.97)
	psb.border_color = Color(0.2, 0.26, 0.4)
	psb.set_border_width_all(1)
	psb.set_corner_radius_all(4)
	psb.set_content_margin_all(22)
	team_panel.add_theme_stylebox_override("panel", psb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	team_panel.add_child(v)
	team_head = mk_label("DEPTH CHART", 30, Color.WHITE, 6)
	team_head.add_theme_font_override("font", head_font)
	v.add_child(team_head)
	var rule := ColorRect.new()
	rule.color = Color(0.7, 0.12, 0.14)
	rule.custom_minimum_size = Vector2(0, 2)
	v.add_child(rule)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	v.add_child(gap)
	team_left = VBoxContainer.new()    # position bar + column header + featured card
	team_left.add_theme_constant_override("separation", 0)
	v.add_child(team_left)
	team_right = VBoxContainer.new()   # the rows
	team_right.add_theme_constant_override("separation", 2)
	v.add_child(team_right)
	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0, 12)
	v.add_child(gap2)
	team_info = RichTextLabel.new()
	team_info.bbcode_enabled = true
	team_info.fit_content = true
	team_info.scroll_active = false
	team_info.custom_minimum_size = Vector2(TEAM_W, 0)
	team_info.add_theme_font_size_override("normal_font_size", 15)
	v.add_child(team_info)
	var hint := mk_label("◄ A / D ►  position     W / S  player     ENTER  pick, then ENTER on another to swap     U  upgrade     M  back", 14, Color(0.62, 0.68, 0.8))
	v.add_child(hint)
	team_panel.hide()
	layer.add_child(team_panel)


const TEAM_W := 960.0
const TEAM_COLS := [["DEPTH", 80.0], ["NAME", 250.0], ["POS", 64.0], ["LV", 64.0], ["OVR", 78.0]]   # then 4 stat columns
const TEAM_STAT_W := 106.0


## One table cell.
func team_cell(txt: String, w: float, size: int, col: Color, center_it := true, font: Font = null) -> Label:
	var l := mk_label(txt, size, col, 3)
	l.custom_minimum_size = Vector2(w, 0)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if center_it:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if font:
		l.add_theme_font_override("font", font)
	return l


func rating_col(v: int) -> Color:
	if v >= 85:
		return Color(0.45, 1.0, 0.55)
	if v >= 70:
		return Color(1.0, 0.86, 0.35)
	return Color(0.92, 0.94, 1.0)


func open_team() -> void:
	team_return_state = state
	state = "team"
	team_msg = ""
	team_mark = -1
	center.hide()
	dialog_label.hide()
	if book_panel:
		book_panel.visible = false   # the playbook goes away while you're in the depth chart
	if tip_panel:
		tip_panel.hide()
	refresh_team()
	team_panel.show()
	team_panel.move_to_front()


func close_team() -> void:
	team_panel.hide()
	state = team_return_state
	if book_panel and book_open:
		book_panel.visible = true
	if state == "after_play" or state == "game_over":
		refresh_center()
	elif state == "pre_snap":
		center.show()
	refresh_tags()


func slot_effect(slot: String) -> String:
	match SLOT_POS.get(slot, ""):
		"OL":
			return "Linemen: higher OVR = blocks held longer and less pushback. Pass Block matters most on throws, Run Block on runs."
		"FB":
			return "Fullback: lead-blocks a linebacker on run plays; a higher OVR makes the block last longer."
		"QB":
			return "Quarterback: runs the offense (you, in a QB career). Accuracy and Arm decide how well he throws in sims."
		"WR", "TE":
			return "Receivers: higher OVR = sharper routes, surer hands and better running after the catch."
		"RB":
			return "Halfback: catches checkdowns and runs after the catch (QB career)."
		"DL", "LB", "CB", "S":
			return "Defense: plays the other team's drives. A higher team defense means fewer points allowed, plus sacks and picks."
	return ""


func refresh_team() -> void:
	var g: Dictionary = DEPTH_GROUPS[team_group]
	var keys := pos_stats(String(g["pos"]))
	clear_children(team_left)
	clear_children(team_right)
	# ---- position bar:  [◄ A]  HEARTHFIELD LEGENDS      Wide Receivers  WR  [D ►]
	var bar := PanelContainer.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.09, 0.1, 0.13)
	bsb.border_color = Color(0.3, 0.32, 0.38)
	bsb.border_width_bottom = 1
	bsb.content_margin_left = 10
	bsb.content_margin_right = 10
	bsb.content_margin_top = 6
	bsb.content_margin_bottom = 6
	bar.add_theme_stylebox_override("panel", bsb)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 12)
	bar.add_child(bh)
	bh.add_child(team_cell("◄ A", 50, 14, Color(0.7, 0.74, 0.85)))
	var tn := team_cell("HEARTHFIELD LEGENDS", 400, 22, Color.WHITE, false, italic_font)
	bh.add_child(tn)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(spacer)
	bh.add_child(team_cell(String(g["name"]).to_upper(), 240, 16, Color(0.75, 0.8, 0.92), false))
	bh.add_child(team_cell(String(g["label"]), 48, 24, GOLD_TXT, true, italic_font))
	bh.add_child(team_cell("D ►", 50, 14, Color(0.7, 0.74, 0.85)))
	team_left.add_child(bar)
	# ---- column header
	var hdr_pc := PanelContainer.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.62, 0.64, 0.68)
	hsb.content_margin_top = 4
	hsb.content_margin_bottom = 4
	hdr_pc.add_theme_stylebox_override("panel", hsb)
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 0)
	hdr_pc.add_child(hh)
	for c in TEAM_COLS:
		var hl := team_cell(String(c[0]), float(c[1]), 15, Color(0.08, 0.09, 0.12), String(c[0]) != "NAME", head_font)
		hl.remove_theme_constant_override("outline_size")
		hh.add_child(hl)
	for k in keys:
		var kl := team_cell(String(k[1]), TEAM_STAT_W, 15, Color(0.08, 0.09, 0.12), true, head_font)
		kl.remove_theme_constant_override("outline_size")
		hh.add_child(kl)
	team_left.add_child(hdr_pc)

	var entries := depth_entries(team_group)
	team_card = clampi(team_card, 0, entries.size() - 1)
	# ---- featured player (the one you're on), gold banner like Madden's
	var fe: Dictionary = entries[team_card]
	var fid: String = fe["id"]
	var finfo := player_info(fid)
	var feat := PanelContainer.new()
	var gtex := GradientTexture2D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0.95, 0.78, 0.25))
	grad.set_color(1, Color(0.12, 0.13, 0.17))
	gtex.gradient = grad
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(1, 0)
	gtex.width = 256
	gtex.height = 8
	var fsb := StyleBoxTexture.new()
	fsb.texture = gtex
	fsb.content_margin_left = 14
	fsb.content_margin_right = 14
	fsb.content_margin_top = 8
	fsb.content_margin_bottom = 8
	feat.add_theme_stylebox_override("panel", fsb)
	var fh := HBoxContainer.new()
	fh.add_theme_constant_override("separation", 16)
	feat.add_child(fh)
	var badge := PanelContainer.new()
	var bgs := StyleBoxFlat.new()
	bgs.bg_color = Color(0.97, 0.97, 0.95)
	bgs.set_corner_radius_all(48)
	bgs.border_color = HOME_JERSEY
	bgs.set_border_width_all(4)
	bgs.set_content_margin_all(6)
	badge.add_theme_stylebox_override("panel", bgs)
	var em := team_cell("L", 70, 46, HOME_JERSEY, true, italic_font)
	em.custom_minimum_size = Vector2(70, 70)
	em.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(em)
	fh.add_child(badge)
	var face := TextureRect.new()
	face.texture = face_tex(fid)
	face.custom_minimum_size = Vector2(92, 92)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fh.add_child(face)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 2)
	fv.alignment = BoxContainer.ALIGNMENT_CENTER
	fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fh.add_child(fv)
	var big := mk_label(String(finfo["name"]).to_upper(), 34, Color.WHITE, 8)
	big.add_theme_font_override("font", head_font)
	fv.add_child(big)
	var lvl_f: int = level if fid == "you" else mate_lvl(fid)
	var meta := RichTextLabel.new()
	meta.bbcode_enabled = true
	meta.fit_content = true
	meta.scroll_active = false
	meta.custom_minimum_size = Vector2(520, 0)
	meta.add_theme_font_size_override("normal_font_size", 16)
	meta.text = "[color=#7fd0ff]%s[/color] #%d     [color=#7fd0ff]LV[/color] %d     [color=#7fd0ff]OVR[/color] %d     [color=#7fd0ff]%s[/color]%s" % [
		String(finfo["pos"]), int(finfo["num"]), lvl_f, ovr(fid), "STARTER" if fe["slot"] != "" else "BACKUP",
		("   ·   " + String(fe["slot"])) if fe["slot"] != "" else ""]
	fv.add_child(meta)
	# stat bars for the featured player
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 14)
	for k in keys:
		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 1)
		var val := mate_stat(fid, String(k[0]))
		sv.add_child(mk_label("%s  %d" % [String(k[2]).to_upper(), val], 11, Color(0.85, 0.88, 0.95), 3))
		var pb := ui_bar(rating_col(val), 120, 6)
		pb.max_value = 99
		pb.value = val
		sv.add_child(pb)
		sh.add_child(sv)
	fv.add_child(sh)
	team_left.add_child(feat)

	# ---- rows
	var depth_n := 1
	for ei in entries.size():
		var e: Dictionary = entries[ei]
		var pid: String = e["id"]
		var info := player_info(pid)
		var starter: bool = e["slot"] != ""
		var focused := ei == team_card
		var marked := ei == team_mark
		var row := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.62, 0.07, 0.09) if focused else (Color(0.07, 0.1, 0.18) if starter else Color(0.045, 0.055, 0.09))
		if marked:
			rsb.border_color = Color(0.3, 1.0, 1.0)
			rsb.set_border_width_all(2)
		rsb.content_margin_top = 7
		rsb.content_margin_bottom = 7
		row.add_theme_stylebox_override("panel", rsb)
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 0)
		row.add_child(rh)
		var dim := Color(1, 1, 1) if (starter or focused) else Color(0.62, 0.65, 0.72)
		var depth_txt := String(e["slot"]) if (starter and (g["slots"] as Array).size() > 1) else str(depth_n)
		depth_n += 1
		var dc := team_cell(depth_txt, float(TEAM_COLS[0][1]), 20, (GOLD_TXT if starter else Color(0.55, 0.58, 0.66)) if not focused else Color.WHITE, true, italic_font)
		rh.add_child(dc)
		var nm := String(info["name"])
		var parts := nm.split(" ")
		var short := (parts[0].left(1) + "." + parts[parts.size() - 1]) if parts.size() > 1 and pid != "you" else nm
		var nl := team_cell(short + ("  (YOU)" if pid == "you" else ""), float(TEAM_COLS[1][1]), 19, Color.WHITE * dim, false, italic_font)
		nl.clip_text = true
		rh.add_child(nl)
		rh.add_child(team_cell(String(info["pos"]), float(TEAM_COLS[2][1]), 17, Color.WHITE * dim, true, italic_font))
		var lv: int = level if pid == "you" else mate_lvl(pid)
		rh.add_child(team_cell(str(lv), float(TEAM_COLS[3][1]), 17, Color.WHITE * dim, true, italic_font))
		var ov := ovr(pid)
		rh.add_child(team_cell(str(ov), float(TEAM_COLS[4][1]), 20, rating_col(ov) * dim if not focused else Color.WHITE, true, italic_font))
		for k in keys:
			var val := mate_stat(pid, String(k[0]))
			rh.add_child(team_cell(str(val), TEAM_STAT_W, 18, rating_col(val) * dim if not focused else Color.WHITE, true, italic_font))
		team_right.add_child(row)

	# ---- footer info
	var t := "[color=#cfe6ff]%s[/color]\n" % slot_effect(g["slots"][0])
	if fid == "you":
		t += "That's you. Level up by playing, training and practicing."
	else:
		var lv2 := mate_lvl(fid)
		if lv2 >= MAX_MATE_LEVEL:
			t += "[color=#7dff7d]%s is maxed out at level 99.[/color]" % finfo["name"]
		else:
			t += "[U] Upgrade %s to Lv %d for [color=#ffd84a]%d gold[/color]  (you have %d)     Starters also gain levels every game." % [finfo["name"], lv2 + 1, mate_cost(lv2), gold]
	if team_mark >= 0:
		t += "\n[color=#5fe8ff]Picked %s. Choose who to swap with and press Enter (Enter again on him to cancel).[/color]" % player_info(entries[mini(team_mark, entries.size() - 1)]["id"])["name"]
	if team_msg != "":
		t += "\n[color=#ffd84a]%s[/color]" % team_msg
	team_info.text = t
	team_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	team_panel.position = (vp - team_panel.size) * 0.5


func team_select() -> void:
	var entries := depth_entries(team_group)
	if team_mark < 0:
		team_mark = team_card
		team_msg = ""
		refresh_team()
		return
	if team_mark == team_card:
		team_mark = -1
		refresh_team()
		return
	var a: Dictionary = entries[team_mark]
	var b: Dictionary = entries[team_card]
	team_mark = -1
	if a["id"] == "you" or b["id"] == "you":
		team_msg = "You always start at your own position!"
	elif a["slot"] != "" and b["slot"] != "":
		lineup[a["slot"]] = b["id"]
		lineup[b["slot"]] = a["id"]
		team_msg = "Swapped %s and %s." % [player_info(a["id"])["name"], player_info(b["id"])["name"]]
	elif a["slot"] != "":
		lineup[a["slot"]] = b["id"]
		team_msg = "%s is now the starting %s." % [player_info(b["id"])["name"], a["slot"]]
	elif b["slot"] != "":
		lineup[b["slot"]] = a["id"]
		team_msg = "%s is now the starting %s." % [player_info(a["id"])["name"], b["slot"]]
	else:
		team_msg = "Both of those players are backups. Swap one with a starter."
	refresh_team()


func team_upgrade() -> void:
	var entries := depth_entries(team_group)
	var pid: String = entries[clampi(team_card, 0, entries.size() - 1)]["id"]
	if pid == "you":
		team_msg = "Level yourself up by playing, training and practicing!"
	else:
		var lv := mate_lvl(pid)
		var cost := mate_cost(lv)
		if lv >= MAX_MATE_LEVEL:
			team_msg = "Already maxed out."
		elif gold < cost:
			team_msg = "Not enough gold (need %d). Work a shift at the Golden Mug!" % cost
		else:
			gold -= cost
			mate_lv[pid] = lv + 1
			team_msg = "%s upgraded to Lv %d!" % [player_info(pid)["name"], lv + 1]
			anime_banner("UPGRADE!", Color(0.5, 0.8, 1.0))
	update_hud()
	refresh_team()


## Procedural face portrait, unique and repeatable for each player id.
func face_tex(id: String) -> ImageTexture:
	if id == "you":
		return hero_face_tex()
	if PORTRAITS.has(id):
		return portrait_tex(id)
	if _faces.has(id):
		return _faces[id]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id + "face")
	var S := 64
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		img.fill_rect(Rect2i(0, y, S, 1), Color(0.14, 0.24, 0.48).lerp(Color(0.04, 0.07, 0.16), float(y) / S))
	var skins := [Color(0.98, 0.84, 0.7), Color(0.9, 0.7, 0.52), Color(0.78, 0.56, 0.38), Color(0.6, 0.4, 0.26), Color(0.42, 0.28, 0.18), Color(0.3, 0.2, 0.13)]
	var hairs := [Color(0.08, 0.06, 0.05), Color(0.25, 0.15, 0.08), Color(0.55, 0.35, 0.15), Color(0.85, 0.7, 0.35), Color(0.6, 0.2, 0.1), Color(0.7, 0.7, 0.72)]
	var skin: Color = skins[rng.randi_range(0, skins.size() - 1)]
	var hair: Color = hairs[rng.randi_range(0, hairs.size() - 1)]
	var style := rng.randi_range(0, 4)
	var beard := rng.randf() < 0.35
	var head_w := rng.randi_range(15, 18)
	# Jersey + neck
	_ellipse(img, Vector2(32, 68), Vector2(29, 15), HOME_JERSEY, false)
	_ellipse(img, Vector2(32, 54), Vector2(9, 3), HOME_HELMET, false)
	img.fill_rect(Rect2i(26, 44, 12, 10), skin.darkened(0.18))
	if style == 3:   # afro
		_ellipse(img, Vector2(32, 26), Vector2(head_w + 5, 19), hair, false)
	# Ears + head
	_ellipse(img, Vector2(32 - head_w, 33), Vector2(3, 5), skin.darkened(0.1), false)
	_ellipse(img, Vector2(32 + head_w, 33), Vector2(3, 5), skin.darkened(0.1), false)
	_ellipse(img, Vector2(32, 32), Vector2(head_w, 20), skin, true)
	# Hair on top
	var cap_y: int = [0, 19, 23, 17, 0][style]
	for y in range(8, cap_y):
		for x in range(32 - head_w, 32 + head_w + 1):
			var dx := float(x - 32) / (head_w + 1)
			var dy := float(y - 31) / 21.0
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, hair)
	if style == 4:   # mohawk
		img.fill_rect(Rect2i(29, 8, 6, 14), hair)
	if style == 2:   # longer sides
		img.fill_rect(Rect2i(32 - head_w, 18, 3, 16), hair)
		img.fill_rect(Rect2i(30 + head_w, 18, 3, 16), hair)
	# Beard
	if beard:
		for y in range(40, 53):
			for x in range(32 - head_w, 32 + head_w + 1):
				var dx2 := float(x - 32) / head_w
				var dy2 := float(y - 32) / 20.0
				if dx2 * dx2 + dy2 * dy2 <= 1.0:
					img.set_pixel(x, y, hair.darkened(0.1))
	# Brows, eyes, nose, mouth
	var brow := hair.darkened(0.35)
	img.fill_rect(Rect2i(22, 25, 8, 2), brow)
	img.fill_rect(Rect2i(34, 25, 8, 2), brow)
	img.fill_rect(Rect2i(23, 29, 6, 4), Color(0.97, 0.97, 0.97))
	img.fill_rect(Rect2i(35, 29, 6, 4), Color(0.97, 0.97, 0.97))
	var eye: Color = [Color(0.25, 0.15, 0.08), Color(0.2, 0.4, 0.7), Color(0.25, 0.5, 0.3)][rng.randi_range(0, 2)]
	img.fill_rect(Rect2i(25, 29, 3, 4), eye)
	img.fill_rect(Rect2i(37, 29, 3, 4), eye)
	img.fill_rect(Rect2i(31, 32, 2, 7), skin.darkened(0.22))
	img.fill_rect(Rect2i(29, 38, 6, 2), skin.darkened(0.28))
	var mouth_w := rng.randi_range(8, 12)
	img.fill_rect(Rect2i(32 - mouth_w / 2, 44, mouth_w, 2), Color(0.5, 0.16, 0.14))
	if rng.randf() < 0.5:   # smile corners
		img.set_pixel(32 - mouth_w / 2 - 1, 43, Color(0.5, 0.16, 0.14))
		img.set_pixel(32 + mouth_w / 2, 43, Color(0.5, 0.16, 0.14))
	var tex := ImageTexture.create_from_image(img)
	_faces[id] = tex
	return tex


func _ellipse(img: Image, c: Vector2, r: Vector2, col: Color, shade: bool) -> void:
	for y in range(maxi(0, int(c.y - r.y)), mini(img.get_height(), int(c.y + r.y) + 1)):
		for x in range(maxi(0, int(c.x - r.x)), mini(img.get_width(), int(c.x + r.x) + 1)):
			var dx := (x - c.x) / r.x
			var dy := (y - c.y) / r.y
			var d2 := dx * dx + dy * dy
			if d2 <= 1.0:
				var cc := col
				if shade:
					# light from the upper left
					cc = col.darkened(clampf((dx + dy * 0.6) * 0.18 + d2 * 0.12, 0.0, 0.35))
				img.set_pixel(x, y, cc)


# ================================================================== gear shop

func build_shop_ui(layer: CanvasLayer) -> void:
	shop_panel = PanelContainer.new()
	shop_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.98), GOLD, 2, 8, 12))
	shop_panel.hide()
	layer.add_child(shop_panel)


func open_shop() -> void:
	shop_return_state = state
	state = "shop"
	shop_msg = "\"Welcome, rookie! Best gear in Hearthfield. Bonuses stack with your stats.\""
	moves_label.hide()
	refresh_shop()
	tree_dim.show()
	shop_panel.show()


func close_shop() -> void:
	shop_panel.hide()
	tree_dim.hide()
	state = shop_return_state


func gear_bonus_text(g: Dictionary) -> String:
	var parts := []
	var b: Dictionary = g["bonus"]
	for k in stat_keys():
		if b.has(k):
			parts.append("+%d %s" % [int(b[k]), STAT_NAMES[k]])
	return ", ".join(PackedStringArray(parts))


## Gear shop: same frame as the Build and Skill Tree screens. One tab per slot; the selected item's
## slot is the open tab, so W/S still walks the whole list and A/D jumps between slots.
func refresh_shop() -> void:
	clear_children(shop_panel)
	var slist := shop_list()
	if slist.is_empty():
		return
	shop_sel = clampi(shop_sel, 0, slist.size() - 1)
	var cur: Dictionary = slist[shop_sel]
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	shop_panel.add_child(root)
	root.add_child(top_bar("GRIDIRON LEGENDS", "GEAR SHOP"))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	body.add_child(profile_panel(true))
	var mid := PanelContainer.new()
	mid.add_theme_stylebox_override("panel", flat_box(NAVY, GOLD_DIM, 1, 6, 14))
	mid.custom_minimum_size = Vector2(900, 0)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	mid.add_child(mv)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	for s in SLOT_ORDER:
		var on := String(s) == String(cur["slot"])
		var tab := PanelContainer.new()
		tab.add_theme_stylebox_override("panel", flat_box(Color(0.1, 0.16, 0.3) if on else Color(0.03, 0.05, 0.09),
			GOLD if on else Color(0.2, 0.25, 0.35), 2 if on else 1, 6, 8))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 0)
		tv.add_child(hdr(String(s).to_upper(), 16, GOLD_TXT if on else Color(0.8, 0.84, 0.92)))
		var wearing := String(gear_by_id(equipped.get(s, "")).get("name", "nothing"))
		tv.add_child(mk_label("Wearing: " + wearing, 12, Color(0.65, 0.7, 0.8), 2))
		tab.add_child(tv)
		var first := first_shop_index(String(s))
		tab.mouse_filter = Control.MOUSE_FILTER_STOP
		tab.gui_input.connect(func(ev: InputEvent) -> void:
			if is_left_click(ev) and first >= 0:
				shop_sel = first
				shop_msg = ""
				refresh_shop.call_deferred())   # deferred: this rebuilds the panel the click came from
		tabs.add_child(tab)
	mv.add_child(tabs)
	for i in slist.size():
		if slist[i]["slot"] == cur["slot"]:
			mv.add_child(shop_card(slist[i], i))
	var sb := set_bonus()
	if sb > 0.0:
		mv.add_child(hdr("SET BONUS ACTIVE: +%d%% TO ALL STATS" % int(sb * 100), 15, Color(0.78, 0.49, 1.0)))
	var note := mk_label("Loot drops after wins and boss fights. Wear 2-4 pieces of one set (Titan, Phantom, Storm) for a set bonus.", 13, Color(0.6, 0.66, 0.78), 2)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(860, 0)
	mv.add_child(note)
	body.add_child(mid)
	# Bottom row: gold, the shopkeeper's line, done
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 10)
	bot.add_child(bottom_points("GOLD", gold))
	var talk := PanelContainer.new()
	talk.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), Color(0.45, 0.5, 0.6), 1, 8, 12))
	talk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tl := mk_label(shop_msg if shop_msg != "" else shop_hint(cur), 16, Color(1.0, 0.91, 0.63), 2)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tl.custom_minimum_size = Vector2(500, 46)
	talk.add_child(tl)
	bot.add_child(talk)
	var done := gold_button("DONE   [ESC]", true, Vector2(300, 70))
	done.mouse_filter = Control.MOUSE_FILTER_STOP
	done.gui_input.connect(func(ev: InputEvent) -> void:
		if is_left_click(ev):
			close_shop())
	bot.add_child(done)
	root.add_child(bot)
	var hint := mk_label("W/S  browse     A/D  switch slot     ENTER  buy / equip / take off     X  sell loot     ESC  leave     or click", 13, Color(0.6, 0.66, 0.78), 2)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)
	shop_panel.reset_size()
	shop_panel.reset_size.call_deferred()   # again once the wrapped labels have their real width


func shop_card(g: Dictionary, i: int) -> PanelContainer:
	var sel := i == shop_sel
	var rc := Color.html(RARITY_COLORS.get(g["rarity"], "#ffffff"))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", flat_box(Color(0.08, 0.12, 0.22) if sel else Color(0.03, 0.05, 0.09),
		GOLD if sel else Color(0.2, 0.25, 0.35), 3 if sel else 1, 8, 10))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var stripe := ColorRect.new()
	stripe.custom_minimum_size = Vector2(6, 0)
	stripe.color = rc
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(stripe)
	var nv := VBoxContainer.new()
	nv.custom_minimum_size = Vector2(330, 0)
	nv.add_theme_constant_override("separation", 0)
	nv.add_child(hdr(String(g["name"]), 19, rc))
	var tag := String(g["rarity"]).to_upper()
	if g.get("loot", false):
		tag += "  ·  LOOT" + (("  ·  %s SET" % String(g["set"]).to_upper()) if g.has("set") else "")
	nv.add_child(mk_label(tag, 12, Color(0.65, 0.7, 0.8), 2))
	h.add_child(nv)
	var bl := hdr(gear_bonus_text(g), 16, Color.WHITE)
	bl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(bl)
	var st: PanelContainer
	if equipped.get(g["slot"], "") == g["id"]:
		st = pill("EQUIPPED", Color(0.12, 0.4, 0.18), Color(0.6, 1.0, 0.6))
	elif owned_gear.has(g["id"]):
		st = pill("OWNED", Color(0.1, 0.22, 0.4), Color(0.65, 0.85, 1.0))
	else:
		st = gold_button("%d GOLD" % int(g["price"]), gold >= int(g["price"]), Vector2(150, 44))
	st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(st)
	card.add_child(h)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if not is_left_click(ev):
			return
		if shop_sel == i:
			shop_action.call_deferred()   # second click on the selected item buys / equips / takes it off
		else:
			shop_sel = i
			shop_msg = ""
			refresh_shop.call_deferred())
	return card


func pill(text: String, bg: Color, fg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(150, 44)
	p.add_theme_stylebox_override("panel", flat_box(bg, fg.darkened(0.3), 1, 8, 8))
	var l := hdr(text, 17, fg)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


## What Enter (or a second click) will do to the selected item.
func shop_hint(g: Dictionary) -> String:
	if equipped.get(g["slot"], "") == g["id"]:
		return "ENTER takes off the %s." % g["name"]
	if owned_gear.has(g["id"]):
		return "ENTER equips the %s." % g["name"]
	if gold >= int(g["price"]):
		return "ENTER buys and equips the %s for %d gold." % [g["name"], int(g["price"])]
	return "You need %d more gold for the %s." % [int(g["price"]) - gold, g["name"]]


func first_shop_index(slot: String) -> int:
	var slist := shop_list()
	for i in slist.size():
		if slist[i]["slot"] == slot:
			return i
	return -1


func shop_jump(d: int) -> void:
	var slist := shop_list()
	if slist.is_empty():
		return
	var si := SLOT_ORDER.find(slist[shop_sel]["slot"])
	for step in range(1, SLOT_ORDER.size() + 1):
		var first := first_shop_index(String(SLOT_ORDER[(si + d * step + SLOT_ORDER.size() * 4) % SLOT_ORDER.size()]))
		if first >= 0:
			shop_sel = first
			shop_msg = ""
			refresh_shop()
			return


func is_left_click(ev: InputEvent) -> bool:
	var mb := ev as InputEventMouseButton
	return mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT


func shop_action() -> void:
	var g: Dictionary = shop_list()[shop_sel]
	var slot: String = g["slot"]
	if equipped.get(slot, "") == g["id"]:
		equipped.erase(slot)
		shop_msg = "Took off the %s." % g["name"]
	elif owned_gear.has(g["id"]):
		equipped[slot] = g["id"]
		shop_msg = "Equipped the %s." % g["name"]
	elif gold >= int(g["price"]):
		gold -= int(g["price"])
		owned_gear[g["id"]] = true
		equipped[slot] = g["id"]
		shop_msg = "Bought and equipped the %s!" % g["name"]
		anime_banner("NEW GEAR!", Color.html(RARITY_COLORS.get(g["rarity"], "#ffffff")))
	else:
		shop_msg = "\"Come back with %d more gold, friend.\"" % (int(g["price"]) - gold)
	update_hud()
	refresh_shop()


# ================================================================== recruiting quests

func recruit_progress(q: Dictionary) -> int:
	match q["type"]:
		"game_yards":
			return best_game_yards
		"broken":
			return career_broken
		"wins":
			return game_wins
		"tds":
			return career_tds
		"level":
			return level
	return 0


## Josh's career total for a stat (from the game box scores).
func hero_total(key: String) -> int:
	var d: Dictionary = career_stats.get("you", {})
	return int(d.get(key, 0))


## How far you are toward a free agent's achievement.
func fa_progress(q: Dictionary) -> int:
	match String(q.get("type", "")):
		"yds":
			return hero_total("pass_yds") + hero_total("rush_yds")
		"tds":
			return maxi(hero_total("pass_td") + hero_total("rush_td"), career_tds)
		"wins":
			return game_wins
		"level":
			return level
		"broken":
			return career_broken
		"best_game":
			return best_game_yards
	return 0


func fa_goal_text(q: Dictionary) -> String:
	var g := String(q.get("goal", ""))
	if String(q.get("type", "")) in ["yds", "best_game"]:
		g = g.replace("Gain ", "Throw or run for " if career_pos == "QB" else "Run for ")
	return g


func recruit_ready(q: Dictionary) -> bool:
	return not signed.has(q["id"]) and fa_progress(q) >= int(q.get("target", 1))


func ready_recruits() -> int:
	var n := 0
	for q in FREE_AGENTS:
		if recruit_ready(q):
			n += 1
	return n


func check_recruits() -> void:
	for q in FREE_AGENTS:
		if recruit_ready(q) and not recruit_announced.has(q["id"]):
			recruit_announced[q["id"]] = true
			anime_banner("GOAL HIT! %s WANTS TO SIGN" % String(q["name"]).to_upper(), Color(1.0, 0.85, 0.3))


func show_scout(extra: String) -> void:
	show_scout_screen(extra)


func sign_recruit(i: int) -> void:
	scout_act(i)


# ================================================================== simulated game + stats

func add_stat(id: String, key: String, n: int) -> void:
	if id == "":
		return
	if not game_stats.has(id):
		game_stats[id] = {}
	var d: Dictionary = game_stats[id]
	d[key] = int(d.get(key, 0)) + n


## Your snap goes in the box score.
func record_snap(reason: String, yards: int, td: bool) -> void:
	var tdn := 1 if td else 0
	if not in_camp:
		tb("home", "plays", 1)
		match reason:
			"sack":
				credit_def("away", "sack")
				tb("home", "pass_yds", yards)
			"int":
				credit_def("away", "int")
				tb("home", "to", 1)
			"fumble":
				credit_def("away", "tkl")
				tb("home", "to", 1)
			"incomplete", "td", "out":
				pass
			_:
				credit_def("away", "tkl")
		if reason not in ["sack", "incomplete", "int"]:
			tb("home", "pass_yds" if (career_pos == "QB" and caught_by != "") else "rush_yds", yards)
	if career_pos == "RB":
		add_stat("you", "rush_att", 1)
		add_stat("you", "rush_yds", yards)
		add_stat("you", "rush_td", tdn)
		return
	# QB career
	if caught_by != "":
		add_stat("you", "pass_att", 1)
		add_stat("you", "pass_cmp", 1)
		add_stat("you", "pass_yds", yards)
		add_stat("you", "pass_td", tdn)
		add_stat(caught_by, "rec", 1)
		add_stat(caught_by, "rec_yds", yards)
		add_stat(caught_by, "rec_td", tdn)
	elif reason == "incomplete" or reason == "int":
		add_stat("you", "pass_att", 1)
		if reason == "int":
			add_stat("you", "pass_int", 1)
	elif reason != "sack":
		add_stat("you", "rush_att", 1)
		add_stat("you", "rush_yds", yards)
		add_stat("you", "rush_td", tdn)


func pname(id: String) -> String:
	return "You" if id == "you" else String(player_info(id)["name"])


## Simulates a run of plays for your offense; returns the description of the last one.
func sim_plays(n: int, ends_in_td: bool) -> String:
	var desc := ""
	for i in n:
		var last := i == n - 1
		var is_pass := randf() < 0.5
		var td := last and ends_in_td
		if not is_pass:
			var rb: String = lineup["RB"]
			var y := randi_range(-1, 7)
			if rb == "you":
				y += int(stat_val("speed") / 25.0)
			else:
				y += mate_level(rb) / 2
			add_stat(rb, "rush_att", 1)
			add_stat(rb, "rush_yds", y)
			if td:
				add_stat(rb, "rush_td", 1)
				desc = "%s %d-yd TD run" % [pname(rb), maxi(y, 1)]
		else:
			var qb: String = lineup["QB"]
			var targets := [["WR1", 0.35], ["WR2", 0.3], ["TE", 0.2], ["RB", 0.15]]
			var roll := randf()
			var tgt: String = lineup["WR1"]
			for t in targets:
				roll -= float(t[1])
				if roll <= 0.0:
					tgt = lineup[t[0]]
					break
			if tgt == qb:
				tgt = lineup["WR1"]
			var comp_c := 0.6 + mate_level(qb) * 0.02
			var arm_bonus := 0
			if qb == "you":
				comp_c = minf(0.88, 0.55 + stat_val("accuracy") * 0.004)
				arm_bonus = int(stat_val("arm") / 20.0)
			add_stat(qb, "pass_att", 1)
			if td or randf() < comp_c:
				var y2 := randi_range(4, 18) + arm_bonus + (level if tgt == "you" else mate_level(tgt))
				add_stat(qb, "pass_cmp", 1)
				add_stat(qb, "pass_yds", y2)
				add_stat(tgt, "rec", 1)
				add_stat(tgt, "rec_yds", y2)
				if td:
					add_stat(qb, "pass_td", 1)
					add_stat(tgt, "rec_td", 1)
					desc = "%s %d-yd TD pass to %s" % [pname(qb), y2, pname(tgt)]
	return desc


## Everything between your snaps: the rest of your drive, then the other team's possession.
func sim_between(final_snap: bool) -> void:
	sim_lines = []
	var lp := last_play
	var opp := opponent_name().split(" ")[1]
	var team_off := 0.0
	for slot in ["LT", "LG", "C", "RG", "RT", "QB", "WR1", "WR2", "TE"]:
		var pid: String = lineup[slot]
		team_off += float(level if pid == "you" else mate_level(pid))
	team_off /= 9.0
	if lp.get("td", false):
		sim_lines.append("Extra point is good.")
	elif lp.get("reason", "") in ["int", "fumble"]:
		sim_lines.append("Turnover. The %s take over." % opp)
	else:
		var spot: float = float(lp.get("spot", 30.0))
		var r := randf()
		if lp.get("goal_met", false):
			var p_td := clampf(0.3 + team_off * 0.03 + (spot - 50.0) * 0.004 + (0.15 if has_perk("leader") else 0.0), 0.15, 0.85)
			if r < p_td:
				var d := sim_plays(randi_range(2, 6), true)
				home_score += 7
				sim_lines.append("Your drive kept rolling: %s." % d)
			elif r < p_td + 0.3:
				sim_plays(randi_range(2, 5), false)
				home_score += 3
				sim_lines.append("Your drive stalled in range: field goal is good.")
			else:
				sim_plays(randi_range(2, 4), false)
				sim_lines.append("Your drive stalled. Punt.")
		else:
			if spot >= 70.0 and r < 0.7:
				home_score += 3
				sim_lines.append("Field goal is good.")
			else:
				sim_lines.append("Punt.")
	if final_snap:
		return
	# Their possession
	var r2 := randf()
	var p_opp_td := clampf(0.2 + opp_rating() * 0.003 - team_off * 0.01, 0.08, 0.5)   # +0.04 for their star
	if r2 < p_opp_td:
		away_score += 7
		sim_lines.append("The %s answered with a touchdown." % opp)
	elif r2 < p_opp_td + 0.17:
		away_score += 3
		sim_lines.append("The %s kicked a field goal." % opp)
	else:
		sim_lines.append("Your defense forced a %s punt." % opp)
	# Your offense runs a few plays before the next snap you play
	sim_plays(randi_range(1, 3), false)


func merge_stats() -> void:
	for id in game_stats:
		for tbl in [season_stats, career_stats]:
			if not tbl.has(id):
				tbl[id] = {}
			var dst: Dictionary = tbl[id]
			var src: Dictionary = game_stats[id]
			for k in src:
				dst[k] = int(dst.get(k, 0)) + int(src[k])


func best_in(stat_key: String, need_key: String) -> String:
	var best := ""
	var best_v := -99999
	for id in game_stats:
		var d: Dictionary = game_stats[id]
		if int(d.get(need_key, 0)) > 0 and int(d.get(stat_key, 0)) > best_v:
			best_v = int(d.get(stat_key, 0))
			best = id
	return best


func box_lines() -> String:
	var t := ""
	var bp := best_in("pass_yds", "pass_att")
	var br := best_in("rush_yds", "rush_att")
	var bc := best_in("rec_yds", "rec")
	if bp != "":
		var d1: Dictionary = game_stats[bp]
		t += "Passing:  %s  %d/%d, %d yds, %d TD, %d INT\n" % [pname(bp), int(d1.get("pass_cmp", 0)), int(d1.get("pass_att", 0)),
			int(d1.get("pass_yds", 0)), int(d1.get("pass_td", 0)), int(d1.get("pass_int", 0))]
	if br != "":
		var d2: Dictionary = game_stats[br]
		t += "Rushing:  %s  %d car, %d yds, %d TD\n" % [pname(br), int(d2.get("rush_att", 0)), int(d2.get("rush_yds", 0)), int(d2.get("rush_td", 0))]
	if bc != "":
		var d3: Dictionary = game_stats[bc]
		t += "Receiving:  %s  %d rec, %d yds, %d TD\n" % [pname(bc), int(d3.get("rec", 0)), int(d3.get("rec_yds", 0)), int(d3.get("rec_td", 0))]
	return t


# ================================================================== stats screen (K)

func total_yards(d: Dictionary) -> int:
	return int(d.get("pass_yds", 0)) + int(d.get("rush_yds", 0)) + int(d.get("rec_yds", 0))



# ================================================================== leagues, standings, playoffs, stars

var playoff_note := ""


func init_season() -> void:
	var lg: Dictionary = LEAGUES[league_idx]
	league_teams = [{"name": "Hearthfield Legends", "color": HOME_JERSEY, "rating": 0.0, "w": 0, "l": 0, "pf": 0, "pa": 0,
		"you": true, "star": "", "star_role": "", "star_num": 0}]
	for nm in lg["teams"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(String(nm) + str(season))
		var col := Color.from_hsv(rng.randf(), rng.randf_range(0.5, 0.85), rng.randf_range(0.45, 0.9))
		var star := "%s %s" % [STAR_FIRST[rng.randi_range(0, STAR_FIRST.size() - 1)], STAR_LAST[rng.randi_range(0, STAR_LAST.size() - 1)]]
		var tm := {"name": nm, "color": col,
			"rating": float(lg["base"]) + rng.randf_range(-5.0, 8.0) + float(season - 1),
			"w": 0, "l": 0, "pf": 0, "pa": 0, "you": false, "star": star,
			"star_role": STAR_ROLES[rng.randi_range(0, STAR_ROLES.size() - 1)], "star_num": rng.randi_range(20, 99), "style": ""}
		if TEAM_INFO.has(nm):
			var ti: Dictionary = TEAM_INFO[nm]
			tm["color"] = ti["col"]
			tm["rating"] = float(lg["base"]) + float(ti["off"]) + rng.randf_range(-1.5, 1.5) + float(season - 1)
			tm["star"] = ti["star"]
			tm["star_role"] = ti["role"]
			tm["star_num"] = ti["num"]
			tm["style"] = ti["style"]
		league_teams.append(tm)
	# Round robin: everyone plays everyone once (team 0 is you)
	schedule = []
	var others := []
	for i in range(1, 10):
		others.append(i)
	for r in 9:
		var arr := [0]
		arr.append_array(others)
		var rnd := []
		for i in 5:
			rnd.append([arr[i], arr[9 - i]])
		schedule.append(rnd)
		others.push_front(others.pop_back())
	week = 0
	game_num = 1
	playoff_stage = ""
	playoff_note = ""
	made_playoffs = false
	opp_team_idx = my_opponent(0)
	season_champion = -1
	your_finish = ""
	make_league_players()
	assign_rival()


func my_opponent(wk: int) -> int:
	for pair in schedule[wk]:
		if int(pair[0]) == 0:
			return int(pair[1])
		if int(pair[1]) == 0:
			return int(pair[0])
	return 1


func my_w() -> int:
	return 0 if league_teams.is_empty() else int((league_teams[0] as Dictionary)["w"])


func my_l() -> int:
	return 0 if league_teams.is_empty() else int((league_teams[0] as Dictionary)["l"])


## Team indices, best first: most wins, then point difference.
func standings_order() -> Array:
	var idx := []
	for i in league_teams.size():
		idx.append(i)
	idx.sort_custom(func(a, b):
		var ta: Dictionary = league_teams[a]
		var tb: Dictionary = league_teams[b]
		if int(ta["w"]) != int(tb["w"]):
			return int(ta["w"]) > int(tb["w"])
		return int(ta["pf"]) - int(ta["pa"]) > int(tb["pf"]) - int(tb["pa"]))
	return idx


## Simulates a game between two other teams. Returns the winner's index.
func sim_match(a: int, b: int, record: bool = false) -> int:
	var ra := float((league_teams[a] as Dictionary)["rating"])
	var rb := float((league_teams[b] as Dictionary)["rating"])
	var p := 1.0 / (1.0 + exp(-(ra - rb) / 8.0))
	var a_wins := randf() < p
	var ws := randi_range(17, 38)
	var ls := randi_range(3, ws - 3)
	var w := a if a_wins else b
	var l := b if a_wins else a
	if record:
		var tw: Dictionary = league_teams[w]
		var tl: Dictionary = league_teams[l]
		tw["w"] = int(tw["w"]) + 1
		tl["l"] = int(tl["l"]) + 1
		tw["pf"] = int(tw["pf"]) + ws
		tw["pa"] = int(tw["pa"]) + ls
		tl["pf"] = int(tl["pf"]) + ls
		tl["pa"] = int(tl["pa"]) + ws
		sim_team_stats(w, ws)
		sim_team_stats(l, ls)
	return w


func record_week_result(won: bool) -> void:
	if league_teams.is_empty():
		return
	var me: Dictionary = league_teams[0]
	var op: Dictionary = league_teams[opp_team_idx]
	match playoff_stage:
		"":
			if won:
				me["w"] = int(me["w"]) + 1
				op["l"] = int(op["l"]) + 1
			else:
				me["l"] = int(me["l"]) + 1
				op["w"] = int(op["w"]) + 1
			me["pf"] = int(me["pf"]) + home_score
			me["pa"] = int(me["pa"]) + away_score
			op["pf"] = int(op["pf"]) + away_score
			op["pa"] = int(op["pa"]) + home_score
			sim_team_stats(opp_team_idx, away_score)
			# The rest of the league plays this week too
			for pair in schedule[week]:
				if int(pair[0]) != 0 and int(pair[1]) != 0:
					sim_match(int(pair[0]), int(pair[1]), true)
		"semi":
			if won:
				playoff_stage = "semi_won"
			else:
				playoff_stage = "out"
				playoff_note = "Lost in the semifinal to the %s." % op["name"]
				your_finish = "Lost semifinal"
				season_champion = sim_match(opp_team_idx, int(standings_order()[0]))
		"final":
			if won:
				playoff_note = "%s CHAMPIONS!" % String(LEAGUES[league_idx]["name"]).to_upper()
				anime_banner("CHAMPIONS!", Color(1.0, 0.85, 0.2))
				season_champion = 0
				your_finish = "CHAMPIONS"
			else:
				playoff_note = "Lost the championship to the %s." % op["name"]
				season_champion = opp_team_idx
				your_finish = "Lost championship"
			playoff_stage = "done"


func week_summary(_won: bool) -> String:
	match playoff_stage:
		"":
			var rank := standings_order().find(0) + 1
			var t := "Record: %d-%d   ·   #%d in the %s  (top 3 make the playoffs)\n" % [my_w(), my_l(), rank, LEAGUES[league_idx]["name"]]
			if week == GAMES_PER_SEASON - 1:
				t += "That was the last regular-season game!\n"
			return t
		"semi_won":
			return "SEMIFINAL WON! The championship game is next.\n"
	return playoff_note + "\n"


# ================================================================== STAR CUTAWAYS + STAR MOVES

const STAR_MOVES := {
	"clone": {"name": "CLONE", "desc": "For 3 plays, two copies of him join the defense."},
	"speed": {"name": "SUPER SPEED", "desc": "For 3 plays he moves at lightning speed."},
	"fireball": {"name": "FIREBALL", "desc": "For 3 plays he hurls fireballs at you. Get hit and you're slowed."},
	"fumble": {"name": "BALL HAWK", "desc": "Every time HE tackles you, you fumble. Avoid him!"},
}
# Who has what: by the week you play them (week 3 = CLONE), playoff teams by team number.
const STAR_MOVE_ROT := ["speed", "fireball", "clone", "fumble"]
var pending_move := ""        # an active move about to start: show its cutaway first
var fireballs: Array = []     # [{pos, vel, node, life}]
var fireball_cd := 0.0
var fumble_now := false
var move_plays := 0          # plays left with clones on the field
var move_used_drive := -1


## The opponent star's special move ("" = none). Every star has one.
func opp_star_move() -> String:
	if in_camp or league_teams.is_empty() or drill_kind != "" or lab_mode:
		return ""
	# No SUPER SPEED stars in the Iron League (for now)
	var rot: Array = STAR_MOVE_ROT if league_idx > 0 else ["fireball", "clone", "fumble"]
	if playoff_stage == "" and schedule.size() > 0:
		for w in GAMES_PER_SEASON:
			if my_opponent(w) == opp_team_idx:
				return String(rot[w % rot.size()])
	return String(rot[opp_team_idx % rot.size()])


## Called every snap after the star is placed: trigger the move, and put the clones on the field.
func star_move_snap() -> void:
	pending_clones = []
	pending_move = ""
	clear_fireballs()
	var mv := opp_star_move()
	if mv == "" or mv == "fumble" or defenders.is_empty():
		return   # BALL HAWK is always on: it's checked when he tackles you
	var fresh := false
	if move_plays <= 0 and drive_play == 0 and move_used_drive != drive_num:
		move_plays = 3
		move_used_drive = drive_num
		fresh = true
		pending_move = mv
	if move_plays > 0:
		match mv:
			"clone":
				spawn_clones(fresh)
			"speed":
				for d in defenders:
					if d.get("star", false):
						d["spd"] = float(d["spd"]) * 1.7
						d["speedster"] = true
						d["delay"] = 0.0
				popup(los_star_pos(), "SUPER SPEED! (%d left)" % move_plays, Color(1.0, 0.95, 0.3), 3.0)
			"fireball":
				fireball_cd = 1.2
				popup(los_star_pos(), "FIREBALL! (%d left)" % move_plays, Color(1.0, 0.5, 0.15), 3.0)
		move_plays -= 1


func los_star_pos() -> Vector2:
	for d in defenders:
		if d.get("star", false):
			return d["pos"]
	return Vector2(los + 5.0, FIELD_W * 0.5)


## During a play: speedsters leave a streak, fireball throwers throw.
func update_star_moves(delta: float) -> void:
	if state != "play":
		return
	for d in defenders:
		if d.get("speedster", false) and (d["vel"] as Vector2).length() > 2.0 and fmod(play_time, 0.08) < delta:
			dust(d["pos"], 2, 0.5, 0.3)
	var mv := opp_star_move()
	if mv == "fireball" and move_used_drive == drive_num and fireball_cd >= 0.0:
		fireball_cd -= delta
		var star: Dictionary = {}
		for d in defenders:
			if d.get("star", false):
				star = d
		if fireball_cd <= 0.0 and not star.is_empty() and float(star["stun"]) <= 0.0 and (star["pos"] as Vector2).distance_to(pos) < 26.0:
			fireball_cd = 2.2
			throw_fireball(star["pos"])
	for i in range(fireballs.size() - 1, -1, -1):
		var f: Dictionary = fireballs[i]
		f["pos"] = (f["pos"] as Vector2) + (f["vel"] as Vector2) * delta
		f["life"] = float(f["life"]) - delta
		var nd: Node3D = f["node"]
		var fp: Vector2 = f["pos"]
		nd.position = Vector3(fp.x, 1.2, fp.y)
		if fmod(play_time, 0.05) < delta:
			dust(fp, 1, 0.3, 0.2)
		if fp.distance_to(pos) < 0.95:
			slow_timer = maxf(slow_timer, 1.1)
			popup(pos, "BURNED!", Color(1.0, 0.45, 0.1))
			flash_rect.color = Color(1.0, 0.45, 0.1, 0.4)
			cam_shake = 0.35
			play_sfx("smack", 0.1, -3.0)
			nd.queue_free()
			fireballs.remove_at(i)
		elif float(f["life"]) <= 0.0:
			nd.queue_free()
			fireballs.remove_at(i)


func throw_fireball(from: Vector2) -> void:
	var lead := pos + vel * 0.6
	var dir := (lead - from).normalized()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.45, 0.1)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.5, 0.1)
	m.emission_energy_multiplier = 4.0
	var sm := SphereMesh.new()
	sm.radius = 0.35
	sm.height = 0.7
	var root := Node3D.new()
	add_child(root)
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = m
	root.add_child(mi)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.55, 0.2)
	lt.light_energy = 2.5
	lt.omni_range = 4.0
	root.add_child(lt)
	root.position = Vector3(from.x, 1.2, from.y)
	fireballs.append({"pos": from, "vel": dir * 13.0, "node": root, "life": 2.5})
	play_sfx("whoosh", 0.1, -4.0)


func clear_fireballs() -> void:
	for f in fireballs:
		if is_instance_valid(f["node"]):
			(f["node"] as Node3D).queue_free()
	fireballs = []


var cutaway_lock := false
var cutaway_skip: Callable = Callable()
var pending_clones: Array = []   # clones waiting for the cutaway to reveal them


## After the pre-game star intro: if he's about to use his move, show that next.
func after_star_intro() -> void:
	if pending_move != "":
		star_cutaway(true, Callable(self, "after_star_move"))
	else:
		show_play_call()


func skip_cutaway() -> void:
	if cutaway_skip.is_valid():
		var cb := cutaway_skip
		cutaway_skip = Callable()
		cb.call()


## The clones split off the star and run to their spots.
func reveal_clones() -> void:
	cutaway_lock = false
	if pending_clones.is_empty():
		return
	var star: Dictionary = {}
	for d in defenders:
		if d.get("star", false):
			star = d
	var from: Vector2 = star["pos"] if not star.is_empty() else (pending_clones[0] as Dictionary)["pos"]
	for c in pending_clones:
		var cd: Dictionary = c
		var to: Vector2 = cd["pos"]
		cd["pos"] = from
		((cd["fig"] as Dictionary)["root"] as Node3D).visible = true
		var mv := func(t: float) -> void:
			cd["pos"] = from.lerp(to, t)
		var tw := create_tween()
		tw.tween_method(mv, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	dust(from, 16, 1.6)
	flash_rect.color = Color(0.8, 0.5, 1.0, 0.45)
	cam_shake = 0.3
	pending_clones = []


func spawn_clones(fresh: bool = false) -> void:
	var star: Dictionary = {}
	for d in defenders:
		if d.get("star", false):
			star = d
	if star.is_empty():
		return
	var team: Dictionary = league_teams[opp_team_idx]
	var sp: Vector2 = star["pos"]
	var mid := FIELD_W * 0.5
	var spots := [Vector2(los + 5.5, clampf(sp.y - 5.0, 3.0, FIELD_W - 3.0)), Vector2(los + 5.5, clampf(sp.y + 5.0, 3.0, FIELD_W - 3.0))]
	if absf(sp.y - mid) > 8.0:
		spots = [Vector2(los + 4.5, mid - 2.5), Vector2(los + 4.5, mid + 2.5)]
	for k in 2:
		var c := make_def(String(star["role"]), spots[k], float(star["spd"]), opp_rating(), opp_color(), opp_color().darkened(0.45), int(team["star_num"]))
		c["tackle"] = float(star["tackle"])
		c["read"] = float(star["read"])
		c["clone"] = true
		c["delay"] = randf_range(0.1, 0.3)
		var root: Node3D = (c["fig"] as Dictionary)["root"]
		root.scale = Vector3.ONE * 1.15
		root.rotation.y = PI
		var tag := Label3D.new()
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.text = "CLONE"
		small_tag(tag)
		tag.modulate = Color(0.8, 0.45, 1.0)
		tag.position = Vector3(0, 2.75, 0)
		root.add_child(tag)
		var rm := StandardMaterial3D.new()
		rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rm.albedo_color = Color(0.7, 0.35, 1.0)
		var tor := TorusMesh.new()
		tor.inner_radius = 0.75
		tor.outer_radius = 0.95
		var ring := add_mesh(root, tor, rm, Vector3(0, 0.04, 0))
		ring.scale = Vector3(1, 0.12, 1)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		defenders.append(c)
		if fresh:
			root.visible = false   # revealed by the cutaway
			pending_clones.append(c)
		else:
			dust(spots[k], 8, 1.2)
	popup(sp, "CLONES! (%d more play%s)" % [move_plays - 1, "" if move_plays - 1 == 1 else "s"] if move_plays > 1 else "CLONES! (last play)", Color(0.85, 0.5, 1.0), 3.2)


## Anime cutaway for the other team's star: before kickoff (intro) or when he uses his move.
const STAR_TAUNTS := [
	"Hearthfield? I've seen scarier teams at a bake sale. I'm gonna run through your whole line.",
	"Tell your quarterback to say goodbye to his ribs. Tonight he's mine.",
	"Disgraced star, washed-up team. I'll have you crying before halftime.",
	"Every snap, I'm coming. You won't get one clean play off. Not one.",
	"Your blockers are made of paper. I'm gonna fold them in half.",
	"I've read your playbook. All of it. Nothing in there can stop me.",
	"You came back from a ban for THIS? I'm about to end your comeback in one hit.",
	"The Legends? Ha. After tonight they'll call you the Leftovers.",
	"I've been waiting all week for this. Your highlight reel ends tonight.",
	"Run left, run right, run home to Hearthfield. You won't get past me.",
	"They say you were a star once. Once.",
	"My grandma tackles harder than your whole offensive line blocks.",
	"Every yard you get tonight, you're paying for in bruises.",
	"I don't play football. I hunt quarterbacks and running backs.",
	"Your coach should've kept you suspended. It would've been kinder.",
	"Tell Hearthfield to warm up the ice baths. They'll need them.",
	"I'm the last thing you'll see before the turf.",
	"I watched your film. I laughed the whole time.",
	"Somebody tell your fans to leave at halftime and beat the traffic.",
	"You want a comeback story? This is the chapter where you lose.",
]
const STAR_MOVE_LINES := {
	"clone": ["Why stop at one of me? Let's make it THREE.", "Double trouble? Try TRIPLE.", "Which one of us is real? Doesn't matter. We all hit hard."],
	"speed": ["Blink and you'll miss me. Actually, don't bother blinking.", "You're fast? Cute. Watch THIS.", "I'll be in your backfield before the ball's snapped."],
	"fireball": ["Hope you brought a fire extinguisher!", "Let's turn up the heat!", "Run all you want. Fire is faster."],
	"fumble": ["That ball is MINE.", "When I hit you, the ball comes with me.", "Hold on tight. It won't help."],
}


func star_cutaway(is_move: bool, after: Callable = Callable()) -> void:
	if league_teams.is_empty():
		if after.is_valid():
			after.call()
		return
	var team: Dictionary = league_teams[opp_team_idx]
	var mv := opp_star_move()
	for c in cutin.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	cutin.size = vp
	cutin.modulate.a = 1.0
	cutin.get_parent().move_child(cutin, -1)   # on top of the playbook and everything else
	if book_panel:
		book_panel.visible = false
	var oc: Color = team["color"]
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.05, 0.6)
	dim.size = vp
	cutin.add_child(dim)
	var band := ColorRect.new()
	band.color = oc.darkened(0.55)
	band.size = Vector2(vp.x * 1.5, vp.y * 0.42)
	band.position = Vector2(-vp.x * 0.25, vp.y * 0.3)
	band.rotation = -0.08
	cutin.add_child(band)
	var strip := ColorRect.new()
	strip.color = ({"clone": Color(0.7, 0.35, 1.0), "speed": Color(1.0, 0.95, 0.3), "fireball": Color(1.0, 0.45, 0.1), "fumble": Color(0.9, 0.2, 0.2)}.get(mv, Color(0.7, 0.35, 1.0)) as Color) if is_move else oc.lightened(0.25)
	strip.size = Vector2(vp.x * 1.5, 10)
	strip.position = Vector2(0, 0)
	band.add_child(strip)
	var strip2 := strip.duplicate() as ColorRect
	strip2.position = Vector2(0, vp.y * 0.42 - 10)
	band.add_child(strip2)
	var face := TextureRect.new()
	face.texture = face_tex("star_" + String(team["star"]))
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var fs := vp.y * 0.36
	face.size = Vector2(fs, fs)
	face.position = Vector2(vp.x * 0.14, vp.y * 0.33)
	cutin.add_child(face)
	var tag := slant(Color(0.2, 0.12, 0.02, 0.95), Color(0.05, 0.03, 0.0, 0.95), Vector2(380, 44), false, 14.0, GOLD, 3.0)
	tag.position = Vector2(vp.x * 0.42, vp.y * 0.33)
	tag.rotation = -0.08
	cutin.add_child(tag)
	var tl := ui_label(("SPECIAL MOVE  ›››" if is_move else "STAR PLAYER  ·  " + String(team["name"]).to_upper()), 20, GOLD_TXT, italic_font, 6)
	tl.position = Vector2(20, 8)
	tag.add_child(tl)
	var big_txt := String(STAR_MOVES[mv]["name"]) + "!" if (is_move and mv != "") else String(team["star"]).to_upper()
	var big := ui_label(big_txt, 84 if is_move else 64, Color(0.85, 0.55, 1.0) if is_move else Color(0.96, 0.97, 1.0), italic_font, 18)
	big.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.2))
	big.position = Vector2(vp.x * 0.42, vp.y * 0.41)
	big.rotation = -0.08
	cutin.add_child(big)
	var sub_txt := ""
	if is_move:
		sub_txt = "%s  ·  %s" % [String(team["star"]), String(STAR_MOVES[mv]["desc"])]
	else:
		sub_txt = "#%d  ·  %s" % [int(team["star_num"]), String(team["star_role"])]
		if mv != "":
			sub_txt += "     SPECIAL MOVE: %s  —  %s" % [String(STAR_MOVES[mv]["name"]), String(STAR_MOVES[mv]["desc"])]
	var sub := ui_label(sub_txt, 20, Color(0.92, 0.94, 1.0), italic_font, 6)
	sub.position = Vector2(vp.x * 0.43, vp.y * 0.56)
	sub.rotation = -0.08
	cutin.add_child(sub)
	# His trash talk, in a speech bubble
	var mlines: Array = STAR_MOVE_LINES.get(mv, [""])
	var line := String(mlines.pick_random()) if is_move else String(STAR_TAUNTS[absi(hash(String(team["star"]) + str(season) + str(week))) % STAR_TAUNTS.size()])
	var bubble := PanelContainer.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.98, 0.97, 0.93)
	bsb.border_color = Color(0.7, 0.35, 1.0) if is_move else oc.lightened(0.2)
	bsb.set_border_width_all(3)
	bsb.set_corner_radius_all(12)
	bsb.set_content_margin_all(14)
	bubble.add_theme_stylebox_override("panel", bsb)
	var bl := Label.new()
	bl.text = "\"%s\"" % line
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size = Vector2(minf(560.0, vp.x * 0.42), 0)
	bl.add_theme_font_size_override("font_size", 20)
	bl.add_theme_color_override("font_color", Color(0.1, 0.08, 0.14))
	if italic_font:
		bl.add_theme_font_override("font", italic_font)
	bubble.add_child(bl)
	bubble.position = Vector2(vp.x * 0.42, vp.y * 0.66)
	cutin.add_child(bubble)
	# The clone move: two copies peel off him on the cutaway
	var copies: Array = []
	if is_move and mv == "clone":
		for side in [-1.0, 1.0]:
			var cp := TextureRect.new()
			cp.texture = face.texture
			cp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			cp.size = Vector2(fs * 0.8, fs * 0.8)
			cp.modulate = Color(0.75, 0.5, 1.0, 0.0)
			cp.set_meta("side", side)
			cutin.add_child(cp)
			cutin.move_child(cp, face.get_index())   # behind the real one
			copies.append(cp)
	cutin.show()
	band.position.x = -vp.x * 1.8
	face.position.x = -fs * 1.2
	for l in [big, tag, sub, bubble]:
		(l as Control).modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(band, "position:x", -vp.x * 0.25, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(face, "position:x", vp.x * 0.14, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.05)
	for i in 4:
		var l: Control = [tag, big, sub, bubble][i]
		tw.tween_property(l, "modulate:a", 1.0, 0.12).set_delay(0.16 + i * 0.12)
	for cp in copies:
		var c2: TextureRect = cp
		var sd: float = c2.get_meta("side")
		var home := Vector2(vp.x * 0.14 + fs * 0.1, vp.y * 0.36)
		c2.position = home
		tw.tween_property(c2, "modulate:a", 0.85, 0.15).set_delay(0.45)
		tw.tween_property(c2, "position", home + Vector2(sd * fs * 0.62, -fs * 0.06), 0.35).set_delay(0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var hold := 2.6 if is_move else 3.4
	tw.chain().tween_interval(hold)
	tw.chain().tween_property(cutin, "modulate:a", 0.0, 0.25)
	var done := {"v": false}
	var finish := func() -> void:
		if done["v"]:
			return
		done["v"] = true
		cutaway_skip = Callable()
		if tw.is_valid():
			tw.kill()
		cutin.hide()
		cutin.modulate.a = 1.0
		if after.is_valid():
			after.call()
		elif is_move:
			cutaway_lock = false
		else:
			cutaway_lock = false
	cutaway_skip = finish
	tw.chain().tween_callback(finish)
	play_sfx("roar", 0.0, -6.0)
	flash_rect.color = Color(0.8, 0.5, 1.0, 0.5) if is_move else Color(1, 1, 1, 0.4)


## Every opponent has one star defender who is far better than the rest.
func apply_star() -> void:
	if in_camp or league_teams.is_empty() or defenders.is_empty():
		return
	var team: Dictionary = league_teams[opp_team_idx]
	var target: Dictionary = {}
	for d in defenders:
		if d["role"] == team["star_role"]:
			target = d
			break
	if target.is_empty():
		target = defenders[defenders.size() - 1]
	target["star"] = true
	target["tackle"] = float(target["tackle"]) + 35.0
	target["read"] = float(target["read"]) + 35.0
	target["spd"] = float(target["spd"]) + 1.3
	var root: Node3D = (target["fig"] as Dictionary)["root"]
	root.scale = Vector3.ONE * 1.15
	var tag := Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.text = "★ %s" % team["star"]
	small_tag(tag)
	tag.modulate = Color(1.0, 0.82, 0.2)
	tag.position = Vector3(0, 2.75, 0)
	root.add_child(tag)
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(1.0, 0.75, 0.15)
	var tor := TorusMesh.new()
	tor.inner_radius = 0.75
	tor.outer_radius = 0.95
	var ring := add_mesh(root, tor, rm, Vector3(0, 0.04, 0))
	ring.scale = Vector3(1, 0.12, 1)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_extras(target)



## World-space name tags: a fixed, small size on screen however close the camera gets.
func small_tag(t: Label3D) -> void:
	t.fixed_size = true
	t.font_size = 40
	t.pixel_size = 0.0009
	t.outline_size = 10


func opp_style() -> String:
	if in_camp or league_teams.is_empty():
		return ""
	return String((league_teams[opp_team_idx] as Dictionary).get("style", ""))


## Silver League (and up) teams play a certain way. Applied on top of their rating.
func apply_team_style() -> void:
	var st := opp_style()
	if st == "" or defenders.is_empty():
		return
	for d in defenders:
		var role := String(d["role"])
		match st:
			"brutes":
				d["tackle"] = float(d["tackle"]) + 15.0
			"ballhawk":
				if role == "CB" or role == "S":
					d["read"] = float(d["read"]) + 15.0
					d["spd"] = float(d["spd"]) + 0.3
			"speed":
				d["spd"] = float(d["spd"]) + 0.55
			"blitz":
				if role == "DL" or role == "LB":
					d["delay"] = 0.05
					d["spd"] = float(d["spd"]) + 0.4
			"swarm":
				d["read"] = float(d["read"]) + 12.0
				d["spd"] = float(d["spd"]) + 0.25


func style_line() -> String:
	var st := opp_style()
	if st == "" or not TEAM_STYLES.has(st):
		return ""
	return "STYLE: %s — %s\n" % [TEAM_STYLES[st]["name"], TEAM_STYLES[st]["desc"]]


# ================================================================== league stats, leaders, history

const GEN_FIRST = DataLeagues.GEN_FIRST   # data/leagues.gd
const GEN_LAST = DataLeagues.GEN_LAST   # data/leagues.gd

var league_players := {}   # id -> {name, pos, team}
var league_stats := {}     # id -> season stats for players on other teams
var history: Array = []    # one entry per finished season
var season_champion := -1
var your_finish := ""


## Gives every other team a QB, RB and two WRs with names, for the league stat pages.
func make_league_players() -> void:
	league_players = {}
	league_stats = {}
	for i in range(1, league_teams.size()):
		var tm: Dictionary = league_teams[i]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(String(tm["name"]) + "roster" + str(season))
		var ids := []
		var k := 0
		for pos in ["QB", "RB", "WR", "WR"]:
			var id := "L%d_%d_%d" % [league_idx, i, k]
			k += 1
			league_players[id] = {"name": "%s %s" % [GEN_FIRST[rng.randi_range(0, GEN_FIRST.size() - 1)], GEN_LAST[rng.randi_range(0, GEN_LAST.size() - 1)]],
				"pos": pos, "team": i}
			ids.append(id)
		tm["players"] = ids


func lstat(id: String, key: String, n: int) -> void:
	if not league_stats.has(id):
		league_stats[id] = {}
	var d: Dictionary = league_stats[id]
	d[key] = int(d.get(key, 0)) + n


## A simulated box score for another team that scored pts points.
func sim_team_stats(ti: int, pts: int) -> void:
	if ti <= 0 or ti >= league_teams.size():
		return
	var pl: Array = (league_teams[ti] as Dictionary).get("players", [])
	if pl.size() < 4:
		return
	var tds := pts / 7
	var pass_td := 0
	var rush_td := 0
	for i in tds:
		if randf() < 0.6:
			pass_td += 1
		else:
			rush_td += 1
	var att := randi_range(24, 38)
	var cmp := int(att * randf_range(0.55, 0.72))
	var pass_yds := randi_range(130, 250) + pts * 3
	var car := randi_range(15, 26)
	var rush_yds := randi_range(50, 140) + pts
	lstat(pl[0], "pass_att", att)
	lstat(pl[0], "pass_cmp", cmp)
	lstat(pl[0], "pass_yds", pass_yds)
	lstat(pl[0], "pass_td", pass_td)
	lstat(pl[0], "pass_int", randi_range(0, 2))
	lstat(pl[1], "rush_att", car)
	lstat(pl[1], "rush_yds", rush_yds)
	lstat(pl[1], "rush_td", rush_td)
	var shares := [[pl[2], 0.45], [pl[3], 0.35], [pl[1], 0.2]]
	var left_c := cmp
	var left_y := pass_yds
	for si in shares.size():
		var sh: Array = shares[si]
		var c := left_c if si == shares.size() - 1 else int(cmp * float(sh[1]))
		var y := left_y if si == shares.size() - 1 else int(pass_yds * float(sh[1]))
		left_c -= c
		left_y -= y
		lstat(sh[0], "rec", c)
		lstat(sh[0], "rec_yds", y)
	for i in pass_td:
		lstat([pl[2], pl[2], pl[3], pl[1]].pick_random(), "rec_td", 1)


## Every player in the league this season: your team plus everyone else.
func all_league_entries() -> Array:
	var out := []
	for id in season_stats:
		out.append({"id": id, "name": pname(id), "team": "LEGENDS", "you": true, "d": season_stats[id]})
	for id in league_stats:
		var lp: Dictionary = league_players.get(id, {})
		if lp.is_empty():
			continue
		var tn := String((league_teams[int(lp["team"])] as Dictionary)["name"]).split(" ")
		out.append({"id": id, "name": lp["name"], "team": tn[tn.size() - 1].to_upper(), "you": false, "d": league_stats[id]})
	return out


func top_in(stat: String, n: int) -> Array:
	var arr := all_league_entries().filter(func(e): return int((e["d"] as Dictionary).get(stat, 0)) > 0)
	arr.sort_custom(func(a, b): return int((a["d"] as Dictionary).get(stat, 0)) > int((b["d"] as Dictionary).get(stat, 0)))
	return arr.slice(0, n)


func mvp_score(d: Dictionary) -> int:
	var yds := int(d.get("pass_yds", 0)) * 0.6 + int(d.get("rush_yds", 0)) + int(d.get("rec_yds", 0))
	var td := int(d.get("pass_td", 0)) + int(d.get("rush_td", 0)) + int(d.get("rec_td", 0))
	return int(yds) + td * 25 - int(d.get("pass_int", 0)) * 20


func season_mvp() -> Dictionary:
	var best: Dictionary = {}
	var bs := -1
	for e in all_league_entries():
		var sc := mvp_score(e["d"])
		if sc > bs:
			bs = sc
			best = e
	return best


func add_history() -> void:
	var mvp := season_mvp()
	var champ := "—"
	if season_champion >= 0 and season_champion < league_teams.size():
		champ = String((league_teams[season_champion] as Dictionary)["name"])
	history.append({"season": season, "league": LEAGUES[league_idx]["name"], "champ": champ,
		"champ_you": season_champion == 0,
		"mvp": mvp.get("name", "—"), "mvp_team": mvp.get("team", ""), "mvp_you": mvp.get("you", false) and mvp.get("id", "") == "you",
		"record": "%d-%d" % [my_w(), my_l()], "finish": your_finish})


func fill_leaders(bv: VBoxContainer) -> void:
	var h := hdr("%s LEAGUE LEADERS   ·   SEASON %d" % [String(LEAGUES[league_idx]["name"]).to_upper().replace(" LEAGUE", ""), season], 20, Color.WHITE)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(h)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for spec in [["PASSING YARDS", "pass_yds"], ["RUSHING YARDS", "rush_yds"], ["RECEIVING YARDS", "rec_yds"], ["TOUCHDOWNS", "_td"]]:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.09), GOLD_DIM, 1, 6, 10))
		card.custom_minimum_size = Vector2(555, 0)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		v.add_child(hdr(spec[0], 15, GOLD_TXT))
		var rows := []
		if spec[1] == "_td":
			var arr := all_league_entries()
			for e in arr:
				var d: Dictionary = e["d"]
				e["v"] = int(d.get("pass_td", 0)) + int(d.get("rush_td", 0)) + int(d.get("rec_td", 0))
			arr = arr.filter(func(e): return int(e["v"]) > 0)
			arr.sort_custom(func(a, b): return int(a["v"]) > int(b["v"]))
			rows = arr.slice(0, 5)
		else:
			rows = top_in(spec[1], 5)
			for e in rows:
				e["v"] = int((e["d"] as Dictionary).get(spec[1], 0))
		if rows.is_empty():
			v.add_child(mk_label("No stats yet this season.", 14, Color(0.6, 0.65, 0.75), 2))
		for r in rows.size():
			var e: Dictionary = rows[r]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			row.add_child(cell(str(r + 1), 26, GOLD_TXT if r == 0 else Color(0.7, 0.75, 0.85), 16, true))
			var face := TextureRect.new()
			face.texture = face_tex(e["id"])
			face.custom_minimum_size = Vector2(34, 34)
			face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(face)
			var you: bool = e["you"]
			row.add_child(cell(String(e["name"]), 230, GOLD_TXT if you else Color.WHITE, 15, r == 0 or you))
			row.add_child(cell(String(e["team"]), 140, Color(0.6, 0.7, 0.85), 13))
			row.add_child(cell(str(e["v"]), 70, GOLD_TXT if r == 0 else Color.WHITE, 17, true, true))
			v.add_child(row)
		card.add_child(v)
		grid.add_child(card)
	bv.add_child(grid)


func fill_history(bv: VBoxContainer) -> void:
	var h := hdr("CHAMPIONS & AWARDS", 20, Color.WHITE)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(h)
	var widths := [80.0, 170.0, 280.0, 300.0, 90.0, 180.0]
	var heads := ["SEASON", "LEAGUE", "CHAMPION", "MVP", "YOUR W-L", "YOUR FINISH"]
	var hc := []
	for i in heads.size():
		hc.append(cell(heads[i], widths[i], GOLD_TXT, 13, true))
	bv.add_child(table_row(hc, Color(0.06, 0.08, 0.13), GOLD_DIM, 1))
	if history.is_empty():
		var none := mk_label("No finished seasons yet. Win the league to put your name in the history books!", 16, Color(0.65, 0.7, 0.8), 2)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(none)
	for i in history.size():
		var e: Dictionary = history[i]
		var cs := [cell(str(e["season"]), widths[0], Color.WHITE, 15, true),
			cell(String(e["league"]), widths[1], Color(0.75, 0.8, 0.9), 14),
			cell(("TROPHY  " if e["champ_you"] else "") + String(e["champ"]), widths[2], GOLD_TXT if e["champ_you"] else Color.WHITE, 15, e["champ_you"]),
			cell("%s (%s)" % [e["mvp"], e["mvp_team"]], widths[3], GOLD_TXT if e["mvp_you"] else Color(0.9, 0.92, 0.97), 15, e["mvp_you"]),
			cell(String(e["record"]), widths[4], Color.WHITE, 15),
			cell(String(e["finish"]), widths[5], Color(0.5, 1.0, 0.6) if e["champ_you"] else Color(0.85, 0.88, 0.95), 14)]
		var bg := Color(0.2, 0.15, 0.05) if e["champ_you"] else (Color(0.05, 0.075, 0.13) if i % 2 == 0 else Color(0.035, 0.055, 0.1))
		bv.add_child(table_row(cs, bg, GOLD if e["champ_you"] else Color(0, 0, 0, 0), 1 if e["champ_you"] else 0))
	# Career totals for you
	var you: Dictionary = career_stats.get("you", {})
	bv.add_child(hdr("YOUR CAREER", 15, GOLD_TXT))
	var line := "%d wins   ·   %d championships   ·   %d total TD   ·   %d rushing yds   ·   %d passing yds" % [game_wins,
		history.filter(func(x): return x["champ_you"]).size(),
		int(you.get("rush_td", 0)) + int(you.get("pass_td", 0)) + int(you.get("rec_td", 0)), int(you.get("rush_yds", 0)), int(you.get("pass_yds", 0))]
	bv.add_child(mk_label(line, 16, Color.WHITE, 2))



# ================================================================== SAVE / LOAD

const SAVE_PATH := "user://gridiron_career.save"
const SAVE_KEYS := ["stats", "level", "xp", "points", "gold", "mate_lv", "lineup", "roster", "career_tds",
	"career_broken", "best_game_yards", "signed", "league_idx", "league_teams", "schedule", "week", "opp_team_idx",
	"playoff_stage", "playoff_note", "season_note", "made_playoffs", "season_stats", "career_stats",
	"recruit_announced", "career_pos", "energy", "prep_bonus", "owned_gear", "equipped", "season", "game_num",
	"game_wins", "in_camp", "tree_points", "perks", "league_players", "league_stats", "history", "season_champion",
	"your_finish", "loot_items", "loot_counter", "trophies", "drill_best", "rival", "rival_team", "rival_w",
	"rival_l", "ult", "awards_done_season", "interview_done", "games_played", "park_done",
	"bonds", "bond_week", "bond_perks", "story_seen", "tips_seen", "mate_scale",
	"scouted", "scout_points", "draft_pending", "draft_class", "drafted_ids", "camp_played"]

var town_save_t := 0.0


func save_game() -> void:
	if state == "menu" or state == "career_over" or exhibition:
		return
	var data := {}
	for k in SAVE_KEYS:
		data[k] = get(k)
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(var_to_str(data))
		f.close()


func save_info() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var v = str_to_var(f.get_as_text())
	f.close()
	return v if v is Dictionary else {}


func menu_text() -> String:
	var t := "G R I D I R O N   L E G E N D S\n\nTen seasons. Level 1. Become the best in the world.\n\n"
	var sv := save_info()
	if not sv.is_empty():
		t += "[3]  CONTINUE YOUR CAREER\n%s  ·  Season %d  ·  Level %d  ·  %d wins\n\nor start a new legend:\n\n" % [
			"Quarterback" if sv.get("career_pos", "RB") == "QB" else "Running Back", int(sv.get("season", 1)),
			int(sv.get("level", 1)), int(sv.get("game_wins", 0))]
	else:
		t += ""
	t += "[1]  NEW CAREER\nA disgraced star. A one-year ban. One last shot at a legend."
	t += "\n\n[2]  PLAY NOW\nPick a league and go straight to a game on the field."
	t += "\n\n[6]  FIELD GENERAL LAB\nQB practice: freeze the play and draw your receivers' routes."
	t += "\n[7]  MAXED QB LAB  (999 arm, 999 accuracy)"
	t += "\n\n[4]  SETTINGS        [5]  EXIT GAME"
	if not sv.is_empty():
		t += "\n\n(Starting a new career overwrites your save.)"
	return t


# ================================================================== MAIN MENU (title screen)

var menu_root: Control
var menu_items: Array = []   # [{"card": SlantBox, "cb": Callable}] in on-screen order: key N picks item N
var menu_sel := 0


## What the title screen offers, top to bottom: [title, subtitle, action].
func menu_entries() -> Array:
	var out := []
	var sv := save_info()
	if not sv.is_empty():
		out.append(["CONTINUE CAREER", "%s  ·  Season %d  ·  Level %d  ·  %d wins" % [
			"Quarterback" if sv.get("career_pos", "RB") == "QB" else "Running Back", int(sv.get("season", 1)),
			int(sv.get("level", 1)), int(sv.get("game_wins", 0))], Callable(self, "continue_career")])
	out.append(["NEW CAREER", "A disgraced star. A one-year ban. One last shot at a legend." +
		("  Overwrites your save." if not sv.is_empty() else ""), Callable(self, "new_career")])
	out.append(["PLAY NOW", "Pick a league and go straight to a game on the field.", Callable(self, "show_league_pick")])
	out.append(["FIELD GENERAL LAB", "QB practice: freeze the play and draw your receivers' routes.", Callable(self, "start_lab")])
	if OS.is_debug_build():   # testing tool, like the other cheats: never in an exported game
		out.append(["MAXED QB LAB", "Debug only: 999 arm, 999 accuracy.", Callable(self, "start_lab").bind(true)])
	out.append(["SETTINGS", "", Callable(self, "open_settings")])
	out.append(["EXIT GAME", "", Callable(self, "save_and_quit")])
	return out


func show_menu_screen() -> void:
	if menu_root:
		menu_root.queue_free()
	menu_items = []
	menu_sel = 0
	var vp := get_viewport().get_visible_rect().size
	menu_root = Control.new()
	menu_root.size = vp
	menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(menu_root)
	# Dark wash from the left so the title and list read over the orbiting stadium
	var gr := Gradient.new()
	gr.set_color(0, Color(0.01, 0.02, 0.06, 0.93))
	gr.set_color(1, Color(0.01, 0.02, 0.06, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill_from = Vector2(0.3, 0.0)
	gt.fill_to = Vector2(0.85, 0.0)
	var wash := TextureRect.new()
	wash.texture = gt
	wash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode = TextureRect.STRETCH_SCALE
	wash.size = vp
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(wash)
	# Title block
	var x0 := 72.0
	var kick := ui_label("ANIME FOOTBALL RPG", 16, GOLD_TXT, head_font, 4)
	kick.position = Vector2(x0 + 4, 46)
	menu_root.add_child(kick)
	var t1 := ui_label("GRIDIRON", 84, Color.WHITE, head_font, 14)
	t1.position = Vector2(x0, 62)
	menu_root.add_child(t1)
	var t2 := ui_label("LEGENDS", 84, GOLD_TXT, head_font, 14)
	t2.position = Vector2(x0, 146)
	menu_root.add_child(t2)
	var tag := ui_label("Ten seasons. Level 1. Become the best in the world.", 18, Color(0.82, 0.88, 1.0), italic_font, 5)
	tag.position = Vector2(x0 + 4, 248)
	menu_root.add_child(tag)
	# Menu cards: the big choices stacked, Settings and Exit side by side at the bottom
	var entries := menu_entries()
	var y := 296.0
	var small_x := x0
	for i in entries.size():
		var e: Array = entries[i]
		var small := String(e[1]) == ""
		var sz := Vector2(279, 42) if small else Vector2(570, 56)
		var card := slant(Color(0.06, 0.1, 0.26, 0.94), Color(0.02, 0.04, 0.12, 0.94), sz, false, 14.0, GOLD_DIM, 2.0)
		if small:
			card.position = Vector2(small_x, y + 4)
			small_x += sz.x + 12.0
		else:
			card.position = Vector2(x0, y)
			y += sz.y + 9.0
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		menu_root.add_child(card)
		var badge := slant(GOLD, GOLD.darkened(0.3), Vector2(40, sz.y - 16.0), false, 7.0, Color(0, 0, 0, 0), 0.0)
		badge.position = Vector2(18, 8)
		card.add_child(badge)
		var bl := ui_label(str(i + 1), 20 if small else 24, Color(0.08, 0.05, 0.02), italic_font, 0)
		bl.size = badge.size
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(bl)
		var title := ui_label(String(e[0]), 18 if small else 22, Color.WHITE, head_font, 4)
		title.position = Vector2(72, 8 if small else 4)
		card.add_child(title)
		if not small:
			var sub := ui_label(String(e[1]), 14, Color(0.7, 0.8, 1.0), null, 3)
			sub.position = Vector2(72, 31)
			card.add_child(sub)
		var idx := i
		card.mouse_entered.connect(func() -> void:
			menu_sel = idx
			menu_refresh())
		card.gui_input.connect(func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				menu_pick(idx))
		menu_items.append({"card": card, "cb": e[2]})
	var hint := ui_label("Number keys, arrows + Enter, or click", 13, Color(0.7, 0.75, 0.85), null, 3)
	hint.position = Vector2(x0 + 4, vp.y - 30.0)
	menu_root.add_child(hint)
	menu_refresh()


func menu_refresh() -> void:
	for i in menu_items.size():
		var card: SlantBox = menu_items[i]["card"]
		var on := i == menu_sel
		card.c1 = Color(0.14, 0.26, 0.6, 0.97) if on else Color(0.06, 0.1, 0.26, 0.94)
		card.border = GOLD if on else GOLD_DIM
		card.glow = 1.0 if on else 0.0
		card.queue_redraw()


func menu_pick(i: int) -> void:
	if i < 0 or i >= menu_items.size():
		return
	var cb: Callable = menu_items[i]["cb"]
	cb.call()


func menu_key(k: int) -> void:
	var n := menu_items.size()
	if n == 0:
		return
	if k >= KEY_1 and k < KEY_1 + n:
		menu_pick(k - KEY_1)
	elif k == KEY_W or k == KEY_UP:
		menu_sel = (menu_sel - 1 + n) % n
		menu_refresh()
	elif k == KEY_S or k == KEY_DOWN:
		menu_sel = (menu_sel + 1) % n
		menu_refresh()
	elif k == KEY_ENTER or k == KEY_SPACE:
		menu_pick(menu_sel)
	elif k == KEY_N:
		show_league_pick()
	elif k == KEY_C:
		continue_career()


func continue_career() -> void:
	var sv := save_info()
	if sv.is_empty():
		return
	camp_played = true   # older saves had no such step
	for k in sv:
		if k in SAVE_KEYS:
			set(k, sv[k])
	convert_old_save(sv)
	los_line.visible = true
	center.hide()
	anime_banner("WELCOME BACK", Color(1.0, 0.85, 0.2))
	var e := energy
	go_to_town()
	energy = e
	update_hud()


var mate_scale := 2   # 2 = teammate levels are on the 1-99 scale


## Saves from before teammates went to 1-99 had levels 1-10: move them to the new scale.
func convert_old_save(sv: Dictionary) -> void:
	ensure_roster()
	if int(sv.get("mate_scale", 1)) >= 2:
		return
	for id in mate_lv.keys():
		mate_lv[id] = start_lv(int(mate_lv[id]))
	mate_scale = 2


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


# ================================================================== setup / reset

func features_ready() -> void:
	build_sfx()
	call_deferred("upgrade_graphics")
	start_music()
	build_stadium_extras()
	build_fx_ui()
	build_town_extras()
	build_awards_ui()


func reset_extras() -> void:
	loot_items = []
	loot_counter = 0
	trophies = []
	drill_best = {}
	ult = 0.0
	ult_timer = 0.0
	awards_done_season = 0
	make_rival()


# ================================================================== FX: dust, confetti, fireworks

var fx: Array = []        # {n, v, t, life, grav, grow, spin}
var fx_mats := {}
var step_t := 0.0
var celebrate_t := 0.0
var celebrate_kind := ""
var crowd_hype := 0.0
var crowd_mat: ShaderMaterial
var slowmo_t := 0.0


func fx_mat(c: Color, glow: bool = false) -> StandardMaterial3D:
	var key := c.to_html() + str(glow)
	if fx_mats.has(key):
		return fx_mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 4.0
	fx_mats[key] = m
	return m


func spawn_fx(mesh: Mesh, m: Material, at: Vector3, v: Vector3, life: float, grav: float, grow: float, spin: float = 0.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	add_child(mi)
	fx.append({"n": mi, "v": v, "t": 0.0, "life": life, "grav": grav, "grow": grow, "spin": spin,
		"s0": 1.0})


## Dust kicked up at a spot on the field (in yards).
func dust(at: Vector2, n: int, strength: float = 1.0, h: float = 0.0) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.25
	sm.height = 0.5
	sm.radial_segments = 6
	sm.rings = 3
	for i in n:
		var c := Color(0.78, 0.7, 0.55).lerp(Color(0.55, 0.75, 0.45), randf() * 0.4)
		var dir := Vector3(randf_range(-1, 1), randf_range(0.3, 1.0), randf_range(-1, 1)).normalized()
		spawn_fx(sm, fx_mat(c), Vector3(at.x, 0.2 + h, at.y) + dir * 0.2, dir * randf_range(1.0, 3.0) * strength,
			randf_range(0.35, 0.7), -1.0, randf_range(1.5, 2.6) * strength)


func confetti(at: Vector3, n: int) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.18, 0.12)
	var cols := [HOME_JERSEY.lightened(0.3), HOME_HELMET, Color.WHITE, Color(1.0, 0.35, 0.35), Color(0.4, 1.0, 0.6)]
	for i in n:
		var v := Vector3(randf_range(-5, 5), randf_range(6, 13), randf_range(-5, 5))
		spawn_fx(q, fx_mat(cols.pick_random()), at, v, randf_range(2.0, 3.2), 9.0, 0.0, randf_range(4, 12))


func firework(at: Vector3) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	sm.radial_segments = 6
	sm.rings = 3
	var c: Color = [Color(1.0, 0.8, 0.2), Color(0.4, 0.7, 1.0), Color(1.0, 0.35, 0.5), Color(0.5, 1.0, 0.6)].pick_random()
	for i in 40:
		var d := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
		spawn_fx(sm, fx_mat(c, true), at, d * randf_range(8.0, 13.0), randf_range(0.9, 1.5), 4.0, -0.4)


func update_fx(delta: float) -> void:
	var rd := delta / maxf(Engine.time_scale, 0.05) if slowmo_t > 0.0 else delta
	for e in fx:
		var mi: MeshInstance3D = e["n"]
		e["t"] = float(e["t"]) + rd
		var v: Vector3 = e["v"]
		v.y -= float(e["grav"]) * rd
		v *= 1.0 - minf(1.0, 1.5 * rd) if float(e["grav"]) < 0.5 else 1.0
		e["v"] = v
		mi.position += v * rd
		if mi.position.y < 0.05 and float(e["grav"]) > 0.5:
			mi.position.y = 0.05
			e["v"] = Vector3(v.x * 0.3, 0.0, v.z * 0.3)
		var k := float(e["t"]) / float(e["life"])
		var sc := maxf(0.01, (1.0 + float(e["grow"]) * k) * (1.0 - k * k))
		mi.scale = Vector3.ONE * sc
		if float(e["spin"]) != 0.0:
			mi.rotation += Vector3(1.0, 0.7, 0.3) * float(e["spin"]) * rd
		if k >= 1.0:
			mi.queue_free()
	fx = fx.filter(func(e): return float(e["t"]) < float(e["life"]))


# ================================================================== per-frame hooks

var perf_t := 0.0


func features_process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	if OS.is_debug_build():
		perf_t += real
		if perf_t >= 2.0:
			perf_t = 0.0
			print("PERF script_ms=%.1f feat_ms=%.1f fps=%d proc_ms=%.1f phys_ms=%.1f draws=%d objs=%d prims=%d nodes=%d orphan=%d vram=%dMB state=%s fx=%d kifx=%d popups=%d" % [
				perf_us / 1000.0, perf_feat_us / 1000.0, Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
				Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
				int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
				state, fx.size(), ki_fx.size(), popups.size()])
	update_tip(real)
	update_hub()
	update_star_moves(delta)
	update_shockwave()
	update_ki(delta)
	update_throw_pick()
	update_fx(delta)
	crowd_hype = maxf(crowd_hype - real * 0.25, 0.15 if state in ["play", "pre_snap", "after_play"] else 0.05)
	if crowd_mat:
		crowd_mat.set_shader_parameter("hype", crowd_hype)
	if ult_freeze:
		Engine.time_scale = 0.0   # nothing else gets to unfreeze the ultimate cutaway
	elif slowmo_t > 0.0:
		slowmo_t -= real
		if slowmo_t <= 0.0:
			Engine.time_scale = 1.0
	if state == "play":
		ult_timer = maxf(ult_timer - delta, 0.0)
		if vel.length() > 6.0 and drill_kind != "toss":
			step_t -= delta
			if step_t <= 0.0:
				step_t = 0.11
				dust(pos - vel.normalized() * 0.5, 1, 0.5)
		update_boss(delta)
		perfect_trail(delta)
		playcall_process(delta)
	if stiff_t > 0.0:
		stiff_t -= delta
		if stiff_t <= 0.0 and not rb_fig.is_empty() and rb_fig.has("stiff"):
			(rb_fig["stiff"] as StiffArm).target = 0.0
	if state in ["town", "dialog", "scout", "bonds", "notice", "event", "drillmenu"]:
		update_goku(delta)
	if state == "town":
		town_save_t += real
		if town_save_t > 15.0:
			town_save_t = 0.0
			save_game()
	update_extra_ui(real)
	update_graphics()
	update_portrait()
	update_playcall_ui()
	update_stadium(real)


func features_late(delta: float) -> void:
	if (hub_root and hub_root.visible) or state in ["locker", "gear"]:
		hud_panel.visible = false   # the map has its own career card and top bar
		controls.visible = false
		moves_label.hide()
	update_tackle_dives(delta)
	update_game_ui(delta)
	if taunt_t > 0.0:
		taunt_t -= delta / maxf(Engine.time_scale, 0.01)
		if taunt_t <= 0.0 and not rb_fig.is_empty() and String(rb_fig.get("force", "")) == "penguin":
			rb_fig.erase("force")
	if celebrate_t > 0.0:
		var real := delta / maxf(Engine.time_scale, 0.01)
		celebrate_t -= real
		if not rb_fig.is_empty() and state == "after_play":
			var root: Node3D = rb_fig["root"]
			var body: Node3D = rb_fig["body"]
			if celebrate_kind == "jump":
				body.position.y = absf(sin(celebrate_t * 7.0)) * (0.7 if rb_fig.get("hero", false) else 0.0)
			match celebrate_kind:
				"spin":
					root.rotation.y += real * 9.0
					if rb_fig.get("hero", false):
						body.position.y = absf(sin(celebrate_t * 7.0)) * 0.5
				"flex":
					body.scale = Vector3.ONE * (1.0 + 0.08 * absf(sin(celebrate_t * 6.0)))
				"spike":
					pass
				_:
					pass
		if celebrate_t <= 0.0 and not rb_fig.is_empty():
			rb_fig.erase("force")
			(rb_fig["body"] as Node3D).scale = Vector3.ONE
			(rb_fig["body"] as Node3D).position.y = 0.0


# ================================================================== touchdowns, big hits, celebrations

func on_play_end(reason: String, yards: int, td: bool) -> void:
	ult_add(maxf(yards, 0) * 0.9 + broken * 10.0 + whiffs * 8.0)
	if td:
		play_sfx("roar", 0.05, -3.0)
		ult_add(20.0)
		crowd_hype = 1.0
		Engine.time_scale = 0.3
		slowmo_t = 1.1
		confetti(Vector3(pos.x, 2.0, pos.y), 70)
		start_celebration()
		ribbon_flash = 3.0
		if night_game:
			for i in 3:
				get_tree().create_timer(0.3 + i * 0.45, true, false, true).timeout.connect(
					func(): firework(Vector3(randf_range(108, 125), randf_range(22, 30), randf_range(5, 48))))
	elif reason == "tackled" or reason == "sack":
		cam_shake = maxf(cam_shake, 0.3)
		dust(pos, 10, 1.2)
		if yards >= 10:
			crowd_hype = maxf(crowd_hype, 0.7)
	elif yards >= 10:
		crowd_hype = maxf(crowd_hype, 0.7)


func start_celebration() -> void:
	if rb_fig.is_empty():
		return
	celebrate_t = 2.6
	celebrate_kind = ["jump", "spin", "spike", "flex"].pick_random()
	if rb_fig.get("hero", false) and hero_anims.has("dance"):
		celebrate_kind = "dance"   # Josh always hits the YMCA
		celebrate_t = 4.6
		taunt_t = 0.0
	match celebrate_kind:
		"dance":
			rb_fig["force"] = "dance"
			if rb_fig.has("ball"):
				(rb_fig["ball"] as Node3D).visible = false
		"jump":
			rb_fig["force"] = "jump"
		"spin":
			rb_fig["force"] = "jump"
		"flex":
			rb_fig["force"] = "block"
		"spike":
			rb_fig["force"] = "block"
			if rb_fig.has("ball"):
				(rb_fig["ball"] as Node3D).visible = false
			var sm := SphereMesh.new()
			sm.radius = 0.16
			sm.height = 0.32
			spawn_fx(sm, mat(Color(0.5, 0.26, 0.12), 0.5), Vector3(pos.x + 0.4, 1.6, pos.y), Vector3(2.0, -9.0, 0.5), 1.6, 22.0, 0.0, 14.0)
			get_tree().create_timer(0.09, true, false, true).timeout.connect(func(): dust(pos + Vector2(0.6, 0), 8, 1.0))
	anime_banner(["SIX POINTS!", "TOUCHDOWN!", "HOUSE CALL!", "TO THE HOUSE!"].pick_random(), Color(1.0, 0.85, 0.2))


func on_broke_tackle(d: Dictionary) -> void:
	play_sfx("hit", 0.1, -1.0)
	flash_rect.color.a = 0.6
	cam_shake = maxf(cam_shake, 0.25)
	dust(d["pos"], 6, 1.0)
	ult_add(6.0)
	if not rb_fig.is_empty() and rb_fig.has("stiff"):
		var sa: StiffArm = rb_fig["stiff"]
		var dp: Vector2 = d["pos"]
		sa.dir = Vector3(dp.x - pos.x, -0.2, dp.y - pos.y).normalized()
		sa.target = 1.0
		stiff_t = 0.45
		popup(pos + Vector2(0, -1.2), "STIFF ARM!", Color(1.0, 0.75, 0.3), 3.3)
	boss_hit(d, 30, "STIFF-ARMED")


func on_tackled(d: Dictionary) -> void:
	play_sfx("hit", 0.12, -2.0)
	start_tackle_dive(d)
	if BOSS_DUELS and d.get("star", false) and boss_hp > 0:
		boss_hp = mini(boss_hp + 10, BOSS_MAX)
		popup(d["pos"], ["Too easy.", "Is that all?", "Sit down!", "My house!"].pick_random(), Color(1.0, 0.4, 0.4), 3.4)


# ================================================================== ball in hand + stiff arm

var stiff_t := 0.0
var catch_grace := 0.0


func after_spawn() -> void:
	apply_look()
	celebrate_t = 0.0
	if rb_fig.is_empty() or not rb_fig.has("skel"):
		return
	var skel: Skeleton3D = rb_fig["skel"]
	var sa := StiffArm.new()
	skel.add_child(sa)
	rb_fig["stiff"] = sa
	ball_holder = {}
	if drill_kind != "" or in_camp:
		give_ball(rb_fig)
	elif career_pos == "RB":
		give_ball(qb_fig if not qb_fig.is_empty() else rb_fig)   # QB has it until the handoff
	else:
		give_ball(rb_fig)   # you, the QB
	if false:
		var ba := BoneAttachment3D.new()
		ba.bone_name = "Hand_R"
		for bn in ["RightHand", "mixamorig_RightHand", "mixamorig:RightHand"]:
			if skel.find_bone(bn) >= 0:
				ba.bone_name = bn
				break
		skel.add_child(ba)
		var gs := skel.global_transform.basis.get_scale()
		var inner := Node3D.new()
		inner.scale = Vector3.ONE / Vector3(maxf(gs.x, 0.0001), maxf(gs.y, 0.0001), maxf(gs.z, 0.0001))
		ba.add_child(inner)
		var fb := Node3D.new()
		fb.position = Vector3(0, 0.08, 0.05)
		fb.rotation_degrees = Vector3(0, 0, 90)   # long axis along the forearm
		inner.add_child(fb)
		make_football(fb, 0.42)
		rb_fig["ball"] = inner


# ================================================================== ULTIMATE

var ult := 0.0
var ult_timer := 0.0
var ult_used_play := false   # fired the ultimate this play: gauge stays empty until the next snap
var ult_freeze := false      # the ultimate cutaway has the whole game frozen
var ult_bar: ProgressBar
var ult_label: Label
var cutin: Control
var boss_box: PanelContainer
var boss_name_lbl: Label
var boss_bar: ProgressBar


func ult_name() -> String:
	return "ZONE VISION" if career_pos == "QB" else "PHANTOM RUSH"


func ult_add(n: float) -> void:
	if drill_kind != "" or ult_timer > 0.0 or ult_used_play:
		return   # no refilling during the play you fired it
	var was := ult
	if bond_perks.has("rosa5"):
		n *= 1.15
	ult = minf(ult + n, 100.0)
	if was < 100.0 and ult >= 100.0:
		popup(pos, "ULTIMATE READY  [9]", Color(1.0, 0.85, 0.2), 3.5)


func try_ult() -> void:
	if ult < 100.0 or ult_timer > 0.0:
		return
	ult = 0.0
	ult_used_play = true
	ult_timer = 4.0 if career_pos == "QB" else 3.2
	ult_cutaway(ult_name())
	crowd_hype = 1.0
	dust(pos, 14, 1.6)


func cut_in(title: String, sub: String) -> void:
	for c in cutin.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	cutin.size = vp
	var band := ColorRect.new()
	band.color = Color(0.02, 0.03, 0.08, 0.92)
	band.size = Vector2(vp.x * 1.4, 190)
	band.position = Vector2(-vp.x * 0.2, vp.y * 0.36)
	band.rotation = -0.06
	cutin.add_child(band)
	var stripe := ColorRect.new()
	stripe.color = GOLD
	stripe.size = Vector2(vp.x * 1.4, 8)
	stripe.position = Vector2(0, 0)
	band.add_child(stripe)
	var stripe2 := stripe.duplicate() as ColorRect
	stripe2.position = Vector2(0, 182)
	band.add_child(stripe2)
	var face := TextureRect.new()
	face.texture = face_tex("you")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.size = Vector2(160, 160)
	face.position = Vector2(vp.x * 0.2 + 60, 15)
	band.add_child(face)
	var t := Label.new()
	t.text = title
	t.add_theme_font_override("font", head_font)
	t.add_theme_font_size_override("font_size", 72)
	t.add_theme_color_override("font_color", GOLD_TXT)
	t.add_theme_color_override("font_outline_color", Color(0.1, 0.02, 0.0))
	t.add_theme_constant_override("outline_size", 16)
	t.position = Vector2(vp.x * 0.2 + 250, 18)
	band.add_child(t)
	var s := Label.new()
	s.text = "ULTIMATE  ·  " + sub
	s.add_theme_font_size_override("font_size", 24)
	s.add_theme_color_override("font_color", Color.WHITE)
	s.position = Vector2(vp.x * 0.2 + 256, 118)
	band.add_child(s)
	cutin.show()
	band.position.x = -vp.x * 1.5
	Engine.time_scale = 0.05
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(band, "position:x", -vp.x * 0.2, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(face, "position:x", vp.x * 0.2 + 90, 0.6)
	tw.tween_callback(func(): Engine.time_scale = 1.0)
	tw.tween_property(band, "position:x", vp.x * 1.2, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(cutin.hide)
	flash_rect.color = Color(1.0, 0.9, 0.5, 0.7)


func build_fx_ui() -> void:
	ult_bar = ProgressBar.new()
	ult_bar.max_value = 100.0
	ult_bar.show_percentage = false
	ult_bar.custom_minimum_size = Vector2(300, 14)
	ult_bar.size = Vector2(300, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.03, 0.05, 0.1, 0.8)
	bg.border_color = GOLD_DIM
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(5)
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(5)
	ult_bar.add_theme_stylebox_override("background", bg)
	ult_bar.add_theme_stylebox_override("fill", fill)
	ui_layer.add_child(ult_bar)
	ult_label = Label.new()
	ult_label.add_theme_font_size_override("font_size", 14)
	ult_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	ult_label.add_theme_constant_override("outline_size", 6)
	ui_layer.add_child(ult_label)
	# Boss health bar
	boss_box = PanelContainer.new()
	boss_box.add_theme_stylebox_override("panel", flat_box(Color(0.08, 0.02, 0.03, 0.88), Color(0.9, 0.25, 0.2), 2, 8, 10))
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	boss_box.add_child(bv)
	boss_name_lbl = hdr("BOSS", 17, Color(1.0, 0.75, 0.6))
	boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(boss_name_lbl)
	boss_bar = ProgressBar.new()
	boss_bar.max_value = BOSS_MAX
	boss_bar.show_percentage = false
	boss_bar.custom_minimum_size = Vector2(420, 16)
	var bbg := StyleBoxFlat.new()
	bbg.bg_color = Color(0.15, 0.03, 0.03)
	bbg.set_corner_radius_all(4)
	var bfill := StyleBoxFlat.new()
	bfill.bg_color = Color(0.95, 0.2, 0.18)
	bfill.set_corner_radius_all(4)
	boss_bar.add_theme_stylebox_override("background", bbg)
	boss_bar.add_theme_stylebox_override("fill", bfill)
	bv.add_child(boss_bar)
	ui_layer.add_child(boss_box)
	boss_box.hide()
	cutin = Control.new()
	cutin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(cutin)
	cutin.hide()


func update_extra_ui(_real: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	var show_ult := state in ["pre_snap", "play"] and drill_kind == "" and not in_camp
	ult_bar.visible = show_ult
	ult_label.visible = show_ult
	if show_ult:
		ult_bar.value = ult
		ult_bar.position = Vector2((vp.x - 300.0) * 0.5, vp.y - 140.0)
		var full := ult >= 100.0
		var active := ult_timer > 0.0
		ult_label.text = ("%s ACTIVE!" % ult_name()) if active else (("ULTIMATE READY — press 9:  %s" % ult_name()) if full else "ULTIMATE  %d%%" % int(ult))
		var pulse := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.012)
		ult_label.add_theme_color_override("font_color", GOLD_TXT.lerp(Color.WHITE, pulse) if full or active else Color(0.85, 0.88, 0.95))
		ult_label.reset_size()
		ult_label.position = Vector2((vp.x - ult_label.size.x) * 0.5, vp.y - 162.0)
		if active:
			ult_bar.value = ult_timer / (4.0 if career_pos == "QB" else 3.2) * 100.0
	var show_boss := state in ["pre_snap", "play", "after_play"] and drill_kind == "" and not in_camp and boss_name != ""
	boss_box.visible = show_boss
	if show_boss:
		boss_bar.value = boss_hp
		boss_name_lbl.text = ("BOSS DEFEATED  —  %s" % boss_name) if boss_hp <= 0 else ("★ BOSS  —  %s" % boss_name)
		boss_box.reset_size()
		boss_box.position = Vector2((vp.x - boss_box.size.x) * 0.5, 52.0)


func speed_mult_extra() -> float:
	var m := 1.0
	if draw_wait > 0.0:
		return 0.0
	if ult_timer > 0.0 and career_pos == "RB":
		m *= 1.35
	if game_weather == "snow" and drill_kind == "":
		m *= 0.94
	return m


func def_speed_mult(d: Dictionary) -> float:
	var m := 1.0
	if ult_timer > 0.0 and career_pos == "QB":
		m *= 0.3
	if float(d.get("wind", 0.0)) > 0.0:
		m *= 0.15
	elif float(d.get("lunge", 0.0)) > 0.0:
		m *= 1.9
	if game_weather == "rain" and drill_kind == "":
		m *= 0.97
	return m


## Returns true if the hit was handled here (drills, ultimate).
func tackle_override(d: Dictionary) -> bool:
	if drill_kind != "":
		drill_contact(d)
		return true
	if ult_timer > 0.0 and career_pos == "RB":
		var dir := vel.normalized() if vel.length() > 0.5 else Vector2(1, 0)
		d["kb"] = dir.rotated(randf_range(-0.8, 0.8)) * 10.0
		d["stun"] = 2.0
		broken += 1
		cam_shake = 0.3
		dust(d["pos"], 6, 1.2)
		popup(d["pos"], "PHANTOM!", Color(0.7, 0.9, 1.0))
		boss_hit(d, 30, "BLASTED")
		return true
	return false


# ================================================================== BOSS DUELS (the star player)

const BOSS_MAX := 100
const BOSS_DUELS := false   # boss duels turned off
var boss_hp := 0
var boss_name := ""
var boss_beaten := false


func boss_hit(d: Dictionary, dmg: int, why: String) -> void:
	if not BOSS_DUELS:
		return
	if not d.get("star", false) or boss_hp <= 0 or in_camp or drill_kind != "":
		return
	boss_hp = maxi(boss_hp - dmg, 0)
	popup((d["pos"] as Vector2) + Vector2(0, 1.0), "%s  -%d" % [why, dmg], Color(1.0, 0.5, 0.3), 3.6)
	crowd_hype = maxf(crowd_hype, 0.8)
	if boss_hp <= 0:
		boss_beaten = true
		d["tackle"] = float(d["tackle"]) - 35.0
		d["read"] = float(d["read"]) - 35.0
		d["stun"] = maxf(float(d["stun"]), 2.5)
		impact(0.12)
		anime_banner("BOSS DEFEATED!", Color(1.0, 0.45, 0.3))
		var gained := add_xp(250)
		gold += 150
		var it := roll_loot(true)
		popup(pos, "+250 XP  +150 GOLD  ·  LOOT: %s" % it["name"], Color.html(RARITY_COLORS[it["rarity"]]), 3.8)
		if gained > 0:
			anime_banner("LEVEL UP!", Color(1.0, 0.85, 0.2))
		update_hud()


## The star's special move: a telegraphed lunge when he gets close.
func update_boss(delta: float) -> void:
	if not BOSS_DUELS:
		return
	for d in defenders:
		if not d.get("star", false):
			continue
		d["wind"] = maxf(float(d.get("wind", 0.0)) - delta, 0.0)
		var was_wind := float(d.get("wind_prev", 0.0)) > 0.0
		if was_wind and float(d["wind"]) <= 0.0:
			d["lunge"] = 0.55
			popup(d["pos"], "BLITZ DASH!", Color(1.0, 0.3, 0.25), 3.2)
		d["wind_prev"] = d["wind"]
		d["lunge"] = maxf(float(d.get("lunge", 0.0)) - delta, 0.0)
		d["boss_cd"] = maxf(float(d.get("boss_cd", 1.5)) - delta, 0.0)
		if boss_hp <= 0 or float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0 or in_camp:
			continue
		var dist := (d["pos"] as Vector2).distance_to(pos)
		if float(d["boss_cd"]) <= 0.0 and dist < 7.5 and dist > 2.0 and pass_state != "qb_air":
			d["boss_cd"] = 4.0
			d["wind"] = 0.35
			popup(d["pos"], "!", Color(1.0, 0.2, 0.2), 3.4)


func star_extras(target: Dictionary) -> void:
	var team: Dictionary = league_teams[opp_team_idx]
	if BOSS_DUELS:
		boss_name = String(team["star"])
	var tag: Label3D = null
	for c in ((target["fig"] as Dictionary)["root"] as Node3D).get_children():
		if c is Label3D:
			tag = c
	if opp_team_idx == rival_team and not rival.is_empty():
		var bump := 6.0 + season * 2.0
		target["tackle"] = float(target["tackle"]) + bump
		target["read"] = float(target["read"]) + bump
		if tag:
			tag.text = "RIVAL\n%s" % rival["name"]
			tag.modulate = Color(1.0, 0.4, 0.35)
	if BOSS_DUELS and boss_hp <= 0:
		target["tackle"] = float(target["tackle"]) - 35.0
		target["read"] = float(target["read"]) - 35.0
		target["spd"] = float(target["spd"]) - 1.3
		if tag:
			tag.text = "DEFEATED\n%s" % boss_name
			tag.modulate = Color(0.6, 0.6, 0.65)


# ================================================================== RIVAL

const RIVAL_NICK := ["The Wall", "Mad Dog", "Hammerhead", "The Reaper", "Ice", "Bulldog", "Night Train", "Viper"]
var rival: Dictionary = {}
var rival_team := -1
var rival_w := 0
var rival_l := 0
var rival_fig: Dictionary = {}
var rival_tag: Label3D



func assign_rival() -> void:
	if rival.is_empty() or league_teams.size() < 2:
		return
	rival_team = randi_range(1, league_teams.size() - 1)
	var tm: Dictionary = league_teams[rival_team]
	tm["star"] = rival["name"]
	tm["star_role"] = rival["role"]
	tm["star_num"] = rival["num"]



func is_rival_game() -> bool:
	return not in_camp and opp_team_idx == rival_team and rival_team > 0


# ================================================================== STADIUM: night, weather, crowd, boards

var night_game := false
var game_weather := "clear"
var light_towers: Array = []   # SpotLight3D
var light_panels: Array = []   # MeshInstance3D
var panel_mat: StandardMaterial3D
var rain_fx: GPUParticles3D
var snow_fx: GPUParticles3D
var score_boards: Array = []   # Label3D
var ribbon_labels: Array = []
var ribbon_mat: StandardMaterial3D
var ribbon_flash := 0.0

const CROWD_SHADER := """
shader_type spatial;
render_mode diffuse_toon;
uniform float hype = 0.2;
varying vec3 col;
varying float head;
void vertex() {
	col = COLOR.rgb;
	head = step(0.3, VERTEX.y);
	// Skin tones from light to deep brown
	vec3 skin = mix(vec3(0.96, 0.78, 0.62), vec3(0.33, 0.2, 0.12), INSTANCE_CUSTOM.z);
	if (head > 0.5) { col = skin; }
	float ph = INSTANCE_CUSTOM.x * 6.2831;
	float sp = 6.0 + INSTANCE_CUSTOM.y * 5.0;
	float jump = max(0.0, sin(TIME * sp + ph)) * (0.08 + hype * 0.55);
	// Some fans stretch up tall (arms up) when the crowd is hyped
	if (VERTEX.y > 0.0 && INSTANCE_CUSTOM.w > 0.6) { VERTEX.y += VERTEX.y * hype * 0.25 * max(0.0, sin(TIME * 2.0 + ph)); }
	VERTEX.y += jump;
	if (VERTEX.y > 0.25) { VERTEX.x += sin(TIME * 3.0 + ph) * 0.15 * hype; }
}
void fragment() {
	ALBEDO = col;
	ROUGHNESS = 0.9;
}
"""


func build_stadium_extras() -> void:
	# Crowd: thousands of fans that bounce harder when the hype goes up
	# Each fan: a body with a head on top (the shader colours the head as skin)
	var bodym := CapsuleMesh.new()
	bodym.radius = 0.25
	bodym.height = 0.85
	bodym.radial_segments = 8
	bodym.rings = 2
	var headm := SphereMesh.new()
	headm.radius = 0.17
	headm.height = 0.34
	headm.radial_segments = 8
	headm.rings = 4
	var stool := SurfaceTool.new()
	stool.append_from(bodym, 0, Transform3D(Basis.IDENTITY, Vector3(0, -0.12, 0)))
	stool.append_from(headm, 0, Transform3D(Basis.IDENTITY, Vector3(0, 0.47, 0)))
	var cap := stool.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = cap
	var spots := []
	for side_v in [-1.0, 1.0]:
		var side: float = side_v
		var base_z := -5.0 if side < 0.0 else FIELD_W + 5.0
		for tier in range(7):
			var z := base_z + side * (tier * 2.2 + 1.2)
			var y := 2.1 + tier * 1.4
			var x := -8.0
			while x < FIELD_LEN + 8.0:
				if randf() < 0.85:
					spots.append(Vector3(x + randf_range(-0.2, 0.2), y + 0.55, z + randf_range(-0.4, 0.4)))
				x += 0.85
	mm.instance_count = spots.size()
	var fan_cols := [HOME_JERSEY, HOME_JERSEY.lightened(0.2), HOME_HELMET, Color(0.9, 0.9, 0.88), Color(0.15, 0.15, 0.18),
		Color(0.75, 0.2, 0.2), Color(0.3, 0.55, 0.3), Color(0.6, 0.45, 0.3)]
	for i in spots.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, spots[i]))
		mm.set_instance_color(i, fan_cols[i % fan_cols.size()] if randf() < 0.85 else fan_cols.pick_random())
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crowd_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = CROWD_SHADER
	crowd_mat.shader = sh
	mmi.material_override = crowd_mat
	add_child(mmi)

	# Light towers (they switch on for night games)
	panel_mat = StandardMaterial3D.new()
	panel_mat.albedo_color = Color(0.9, 0.92, 1.0)
	panel_mat.emission_enabled = true
	panel_mat.emission = Color(1.0, 0.97, 0.88)
	panel_mat.emission_energy_multiplier = 0.2
	var steel := mat(Color(0.35, 0.37, 0.42), 0.5, 0.6)
	for corner in [Vector2(-6, -24), Vector2(126, -24), Vector2(-6, FIELD_W + 24), Vector2(126, FIELD_W + 24), Vector2(60, -26), Vector2(60, FIELD_W + 26)]:
		var cx: float = corner.x
		var cz: float = corner.y
		add_mesh(self, box(1.2, 34, 1.2), steel, Vector3(cx, 17, cz))
		var head := Node3D.new()
		head.position = Vector3(cx, 34.5, cz)
		add_child(head)
		head.look_at(Vector3(60, 0, FIELD_W * 0.5), Vector3.UP)
		var pnl := add_mesh(head, box(7, 3.4, 0.5), panel_mat, Vector3.ZERO)
		pnl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		light_panels.append(pnl)
		var sl := SpotLight3D.new()
		sl.spot_range = 170.0
		sl.spot_angle = 38.0
		sl.light_energy = 5.0
		sl.light_color = Color(1.0, 0.96, 0.88)
		sl.shadow_enabled = false
		sl.visible = false
		head.add_child(sl)
		light_towers.append(sl)

	# Big scoreboards behind each end zone
	var board_m := mat(Color(0.05, 0.06, 0.09), 0.6)
	for bx_v in [-18.0, FIELD_LEN + 18.0]:
		var bx: float = bx_v
		add_mesh(self, box(1.0, 9.0, 26.0), board_m, Vector3(bx, 14.0, FIELD_W * 0.5))
		add_mesh(self, box(0.8, 10.0, 0.8), steel, Vector3(bx, 5.0, FIELD_W * 0.5 - 9))
		add_mesh(self, box(0.8, 10.0, 0.8), steel, Vector3(bx, 5.0, FIELD_W * 0.5 + 9))
		var l := Label3D.new()
		l.font_size = 150
		l.pixel_size = 0.02
		l.outline_size = 0
		l.modulate = Color(1.0, 0.85, 0.3)
		l.font = head_font
		l.shaded = false
		l.rotation_degrees = Vector3(0, 90.0 if bx < 0.0 else -90.0, 0)
		l.position = Vector3(bx + (0.6 if bx < 0.0 else -0.6), 14.0, FIELD_W * 0.5)
		add_child(l)
		score_boards.append(l)

	# LED ribbon boards along both sidelines
	ribbon_mat = StandardMaterial3D.new()
	ribbon_mat.albedo_color = Color(0.02, 0.03, 0.06)
	ribbon_mat.emission_enabled = true
	ribbon_mat.emission = HOME_JERSEY
	ribbon_mat.emission_energy_multiplier = 0.6
	for z_v in [-6.4, FIELD_W + 6.4]:
		var z: float = z_v
		add_mesh(self, box(FIELD_LEN + 20, 1.0, 0.2), ribbon_mat, Vector3(FIELD_LEN * 0.5, 1.75, z))
		for i in 4:
			var rl := Label3D.new()
			rl.text = "HEARTHFIELD LEGENDS"
			rl.font_size = 80
			rl.pixel_size = 0.011
			rl.outline_size = 0
			rl.shaded = false
			rl.modulate = HOME_HELMET.lightened(0.2)
			rl.rotation_degrees = Vector3(0, 0.0 if z < 0.0 else 180.0, 0)
			rl.position = Vector3(float(i) * 35.0, 1.75, z + (0.12 if z < 0.0 else -0.12))
			add_child(rl)
			ribbon_labels.append(rl)

	# Midfield logo
	var logo := Label3D.new()
	logo.text = "GL"
	logo.font = head_font
	logo.font_size = 256
	logo.pixel_size = 0.02
	logo.outline_size = 0
	logo.modulate = Color(1.0, 0.85, 0.3, 0.95)
	logo.rotation_degrees = Vector3(-90, -90, 0)
	logo.position = Vector3(60.0, 0.025, FIELD_W * 0.5)
	add_child(logo)

	# Weather particles (follow the camera)
	rain_fx = make_precip(false)
	snow_fx = make_precip(true)


func make_precip(snow: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 2500 if snow else 5000
	p.lifetime = 4.0 if snow else 0.9
	p.visibility_aabb = AABB(Vector3(-40, -30, -40), Vector3(80, 60, 80))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(35, 1, 35)
	pm.direction = Vector3(0.1, -1, 0)
	pm.spread = 8.0 if not snow else 25.0
	pm.initial_velocity_min = 3.0 if snow else 28.0
	pm.initial_velocity_max = 5.0 if snow else 34.0
	pm.gravity = Vector3(0, -1.0, 0) if snow else Vector3(0, -20, 0)
	if snow:
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 2.0
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.12, 0.12) if snow else Vector2(0.025, 0.7)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1, 1, 1, 0.9) if snow else Color(0.75, 0.82, 0.95, 0.45)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if snow else BaseMaterial3D.BILLBOARD_FIXED_Y
	q.material = m
	p.draw_pass_1 = q
	p.emitting = false
	p.visible = false
	add_child(p)
	return p


func pick_conditions() -> void:
	night_game = playoff_stage != "" or randf() < 0.35
	var r := randf()
	game_weather = "clear"
	if r < 0.18:
		game_weather = "rain"
	elif r < 0.3 and week >= 4:
		game_weather = "snow"
	if in_camp:
		night_game = false
		game_weather = "clear"


func apply_atmosphere() -> void:
	set_town_lighting(false)
	var sky := world_env.sky.sky_material as ProceduralSkyMaterial
	for sl in light_towers:
		(sl as SpotLight3D).visible = night_game
	panel_mat.emission_energy_multiplier = 6.0 if night_game else 0.2
	ribbon_mat.emission_energy_multiplier = 2.5 if night_game else 0.8
	if night_game:
		sky.sky_top_color = Color(0.01, 0.015, 0.05)
		sky.sky_horizon_color = Color(0.06, 0.07, 0.14)
		sun.light_energy = 0.12
		sun.light_color = Color(0.6, 0.7, 1.0)
		world_env.ambient_light_energy = 0.35
		world_env.glow_intensity = 1.0
		world_env.glow_bloom = 0.15
		world_env.tonemap_exposure = 1.05
	else:
		world_env.ambient_light_energy = DAY_AMBIENT
		world_env.glow_intensity = 0.45
		world_env.glow_bloom = 0.04
		world_env.tonemap_exposure = DAY_EXPOSURE
	if game_weather == "rain" or game_weather == "snow":
		world_env.fog_enabled = true
		world_env.fog_light_color = Color(0.5, 0.55, 0.62) if not night_game else Color(0.12, 0.13, 0.18)
		world_env.fog_density = 0.012 if game_weather == "snow" else 0.007
		if not night_game:
			sky.sky_top_color = Color(0.35, 0.4, 0.48)
			sky.sky_horizon_color = Color(0.6, 0.63, 0.68)
			sun.light_energy = 0.55
	else:
		world_env.fog_enabled = false
	field_mat.roughness = 0.35 if game_weather == "rain" else 0.95
	field_mat.albedo_color = Color(0.92, 0.95, 1.0) if game_weather == "snow" else Color.WHITE
	grass_weather()
	rain_fx.visible = game_weather == "rain"
	rain_fx.emitting = game_weather == "rain"
	snow_fx.visible = game_weather == "snow"
	snow_fx.emitting = game_weather == "snow"


func atmosphere_off() -> void:
	night_game = false
	game_weather = "clear"
	for sl in light_towers:
		(sl as SpotLight3D).visible = false
	panel_mat.emission_energy_multiplier = 0.2
	world_env.fog_enabled = false
	world_env.ambient_light_energy = DAY_AMBIENT
	world_env.tonemap_exposure = DAY_EXPOSURE
	field_mat.roughness = 0.95
	field_mat.albedo_color = Color.WHITE
	grass_weather()
	rain_fx.emitting = false
	rain_fx.visible = false
	snow_fx.emitting = false
	snow_fx.visible = false


func update_stadium(real: float) -> void:
	if rain_fx.visible or snow_fx.visible:
		var cp := cam.global_position + Vector3(8, 14, 0)
		rain_fx.global_position = cp
		snow_fx.global_position = cp
	if state in ["pre_snap", "play", "after_play", "game_over"] and not league_teams.is_empty():
		var opp := String(opponent_name()).split(" ")
		var txt := "LEGENDS  %d\n%s  %d\n%s" % [home_score, opp[opp.size() - 1].to_upper(), away_score, period_name()]
		if drill_kind != "":
			txt = "PROVING\nGROUNDS"
		elif in_camp:
			txt = "TRAINING\nCAMP"
		for b in score_boards:
			(b as Label3D).text = txt
	# Scrolling ribbon boards
	for rl in ribbon_labels:
		var l: Label3D = rl
		l.position.x -= real * 6.0
		if l.position.x < -10.0:
			l.position.x += 140.0
	ribbon_flash = maxf(ribbon_flash - real, 0.0)
	if ribbon_flash > 0.0:
		ribbon_mat.emission = HOME_HELMET if int(ribbon_flash * 8.0) % 2 == 0 else Color.WHITE
		for rl in ribbon_labels:
			(rl as Label3D).text = "TOUCHDOWN LEGENDS!"
	elif ribbon_mat.emission != HOME_JERSEY:
		ribbon_mat.emission = HOME_JERSEY
		for rl in ribbon_labels:
			(rl as Label3D).text = "HEARTHFIELD LEGENDS"


func paint_logo(img: Image, px: int) -> void:
	var cx := 60 * px
	var cy := int(FIELD_W * 0.5 * px)
	var r := 6 * px
	var ring := HOME_HELMET
	var fill := HOME_JERSEY.darkened(0.1)
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var d := sqrt(float(x * x + y * y))
			if d <= r:
				var c := ring if d > r - px * 0.6 else fill
				if d > r - px * 0.9 and d <= r - px * 0.6:
					c = Color(0.97, 0.97, 0.97)   # thin white pinstripe inside the ring
				img.set_pixel(cx + x, cy + y, c)


func game_intro_extras() -> String:
	var t := ""
	if moment_idx == 0 and not in_camp:
		var cond: Array = ["NIGHT GAME under the lights" if night_game else "Day game"]
		match game_weather:
			"rain":
				cond.append("RAIN (slick field, defenders a step slower)")
			"snow":
				cond.append("SNOW (everyone runs a bit slower)")
		t += "\n" + "  ·  ".join(PackedStringArray(cond))
		if is_rival_game():
			t += "\n\nRIVALRY GAME vs %s!  (%d-%d all-time)  Bonus XP and gold if you win.\n%s" % [rival["name"], rival_w, rival_l, rival_line()]

	return t


func begin_game_extras() -> void:
	review_shown = false
	calls_good = 0
	calls_bad = 0
	calls_total = 0
	pick_conditions()
	apply_atmosphere()
	boss_hp = BOSS_MAX
	boss_beaten = false
	boss_name = ""
	if is_rival_game():
		anime_banner("RIVALRY GAME!", Color(1.0, 0.4, 0.35))


# ================================================================== LOOT

const LOOT_SETS := ["Titan", "Phantom", "Storm"]
const LOOT_ADJ := {"Common": ["Sturdy", "Plain", "Practice"], "Rare": ["Tempered", "Swift", "Gilded"],
	"Epic": ["Runed", "Thunder", "Mythril"], "Legendary": ["Godforged", "Eternal", "Celestial"]}
const LOOT_NOUN := {"Cleats": "Cleats", "Gloves": "Gloves", "Pads": "Pads", "Helmet": "Helm"}
const SLOT_ORDER := ["Cleats", "Gloves", "Pads", "Helmet"]
const STAT_PAIRS := [["speed", "mobility"], ["power", "arm"], ["break_tackle", "accuracy"], ["agility", "vision"]]
var loot_items: Array = []
var loot_counter := 0


func roll_loot(boss: bool) -> Dictionary:
	var r := randf()
	var rarity := "Common"
	if boss:
		rarity = "Legendary" if r < 0.3 else "Epic"
	elif r < 0.05:
		rarity = "Legendary"
	elif r < 0.2:
		rarity = "Epic"
	elif r < 0.5:
		rarity = "Rare"
	var slot: String = SLOT_ORDER.pick_random()
	var budget := int({"Common": 6, "Rare": 13, "Epic": 22, "Legendary": 34}[rarity] * (1.0 + 0.4 * league_idx + 0.08 * season))
	var bonus := {}
	var pairs := STAT_PAIRS.duplicate()
	pairs.shuffle()
	var n := 2 if rarity in ["Common", "Rare"] else 3
	for i in n:
		var share := budget / n + randi_range(-2, 2)
		for k in pairs[i]:
			bonus[k] = maxi(share, 1)
	loot_counter += 1
	var item := {"id": "loot_%d" % loot_counter, "slot": slot, "rarity": rarity, "price": budget * 25, "bonus": bonus,
		"name": "%s %s" % [(LOOT_ADJ[rarity] as Array).pick_random(), LOOT_NOUN[slot]], "loot": true}
	if rarity in ["Epic", "Legendary"]:
		var st: String = LOOT_SETS.pick_random()
		item["set"] = st
		item["name"] = "%s %s %s" % [(LOOT_ADJ[rarity] as Array).pick_random(), st, LOOT_NOUN[slot]]
	loot_items.append(item)
	owned_gear[item["id"]] = true
	# Keep the bag from overflowing: drop the weakest unequipped item
	while loot_items.size() > 10:
		var worst := -1
		var wv := 99999
		for i in loot_items.size():
			var it: Dictionary = loot_items[i]
			if equipped.values().has(it["id"]):
				continue
			if int(it["price"]) < wv:
				wv = int(it["price"])
				worst = i
		if worst < 0:
			break
		owned_gear.erase((loot_items[worst] as Dictionary)["id"])
		loot_items.remove_at(worst)
	return item


func shop_list() -> Array:
	var out := []
	for s in SLOT_ORDER:
		for g in GEAR:
			if g["slot"] == s:
				out.append(g)
		for g in loot_items:
			if g["slot"] == s:
				out.append(g)
	return out


func loot_by_id(id: String) -> Dictionary:
	for g in loot_items:
		if g["id"] == id:
			return g
	return {}


## Set bonus: 2 pieces of the same Epic/Legendary set = +5% to everything, 3 = +12%, 4 = +20%.
func set_bonus() -> float:
	var counts := {}
	for slot in equipped:
		var g := gear_by_id(equipped[slot])
		if g.has("set"):
			counts[g["set"]] = int(counts.get(g["set"], 0)) + 1
	var best := 0
	for k in counts:
		best = maxi(best, int(counts[k]))
	return [0.0, 0.0, 0.05, 0.12, 0.2][mini(best, 4)]


func sell_selected() -> void:
	var list := shop_list()
	if shop_sel >= list.size():
		return
	var g: Dictionary = list[shop_sel]
	if not g.get("loot", false):
		shop_msg = "\"I only buy back loot, friend. Shop gear stays yours.\""
		refresh_shop()
		return
	var val := int(g["price"]) / 3
	if equipped.get(g["slot"], "") == g["id"]:
		equipped.erase(g["slot"])
	owned_gear.erase(g["id"])
	loot_items.erase(g)
	gold += val
	shop_sel = mini(shop_sel, shop_list().size() - 1)
	shop_msg = "Sold the %s for %d gold." % [g["name"], val]
	update_hud()
	refresh_shop()


# ================================================================== after a game

func post_game_extras(won: bool) -> String:
	var t := ""
	if won and randf() < 0.2:   # loot is rare now: about 1 win in 5
		var it := roll_loot(false)
		t += "LOOT DROP:  %s  (%s)%s\n" % [it["name"], it["rarity"], ("  ·  %s set" % it["set"]) if it.has("set") else ""]
		anime_banner("LOOT: " + String(it["name"]).to_upper(), Color.html(RARITY_COLORS[it["rarity"]]))
	if boss_beaten:
		t += "BOSS DEFEATED: %s  (loot already in your bag — equip it at the Gear Shop)\n" % boss_name
	if is_rival_game():
		if won:
			rival_w += 1
			gold += 150
			add_xp(150)
			t += "RIVAL BEATEN!  +150 XP, +150 gold.  You lead %s %d-%d.\n" % [rival.get("short", ""), rival_w, rival_l] if rival_w > rival_l else "RIVAL BEATEN!  +150 XP, +150 gold.  Series: %d-%d.\n" % [rival_w, rival_l]
			anime_banner("RIVAL BEATEN!", Color(1.0, 0.45, 0.35))
		else:
			rival_l += 1
			t += "%s got the better of you. Series: %d-%d.\n" % [rival.get("name", "Your rival"), rival_w, rival_l]
	if t != "":
		t = "\n" + t
	return t


# ================================================================== TOWN EXTRAS: rival, trophies, drills, events

var trophy_root: Node3D
var trophies: Array = []
var event_cur: Dictionary = {}
var from_drill := false
var notice_return := "town"


func build_town_extras() -> void:
	trophy_root = Node3D.new()
	town_root.add_child(trophy_root)
	build_goku_town()
	rival_fig = make_figure(Color(0.55, 0.08, 0.1), Color(0.12, 0.12, 0.12), 66, town_root)
	animate_fig(rival_fig, Vector2(-13, 9), Vector2.ZERO, false, 0.0)
	(rival_fig["root"] as Node3D).rotation.y = -PI * 0.25
	rival_tag = Label3D.new()
	rival_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	small_tag(rival_tag)
	rival_tag.modulate = Color(1.0, 0.4, 0.35)
	rival_tag.position = Vector3(-13, 2.75, 9)
	town_root.add_child(rival_tag)
	town_spots.append({"kind": "rival", "name": "Rival", "pos": Vector2(999, 999)})


func on_town_arrive() -> void:
	set_music("town", -9.0, 2.0)
	var nu := hub_new_unlock()
	if not nu.is_empty() and not tips_seen.has("open_" + String(nu[1])):
		tips_seen["open_" + String(nu[1])] = true
		if String(nu[1]) != "BONDS":
			hub_sel = String(nu[1])
		popup_hub_note("NEW: " + title_case(String(nu[2])))
		var bn := String(nu[2]) + " OPEN"
		get_tree().create_timer(0.4).timeout.connect(func(): anime_banner(bn, Color(1.0, 0.6, 0.55)))
	goku_petted = false
	goku_pos = town_pos + Vector2(1.6, 1.4)
	set_controls(controls_src + "   Pet Goku: F   Bonds: B")
	town_tips()
	update_scout_alert()
	atmosphere_off()
	set_town_lighting(true)
	celebrate_t = 0.0
	refresh_trophies()
	# The rival shows up before your rivalry game
	var show_rival := false
	if not rival.is_empty() and not in_camp and playoff_stage == "" and week + 1 < GAMES_PER_SEASON:
		show_rival = my_opponent(week + 1) == rival_team
	(rival_fig["root"] as Node3D).visible = show_rival
	rival_tag.visible = show_rival
	if show_rival:
		rival_tag.text = "RIVAL\n%s" % rival["name"]
	for sp in town_spots:
		if sp["kind"] == "rival":
			sp["pos"] = Vector2(-12.2, 9.8) if show_rival else Vector2(999, 999)
	refresh_bond_npcs()
	var story := pending_story()
	if story != "" and not from_drill and not in_camp and state == "town":
		var go := func() -> void:
			if state == "town":
				start_story(story)
		get_tree().create_timer(0.8).timeout.connect(go)
	elif not from_drill and not in_camp and state == "town" and randf() < 0.45:
		get_tree().create_timer(0.6).timeout.connect(start_event)
	from_drill = false
	save_game()


func refresh_trophies() -> void:
	for c in trophy_root.get_children():
		c.queue_free()
	var gold_m := mat(Color(1.0, 0.78, 0.25), 0.25, 0.9)
	var stone := mat(Color(0.3, 0.3, 0.34), 0.8)
	for i in mini(trophies.size(), 10):
		var tr: Dictionary = trophies[i]
		var p := Vector2(10.5 + (i % 5) * 1.7, 11.6 + float(i / 5) * 1.4)
		var root := Node3D.new()
		root.position = Vector3(p.x, 0, p.y)
		trophy_root.add_child(root)
		add_mesh(root, box(1.0, 1.0, 1.0), stone, Vector3(0, 0.5, 0))
		var big: bool = String(tr["name"]).contains("CHAMP") or String(tr["name"]).contains("MVP")
		add_mesh(root, cylinder(0.1, 0.4), gold_m, Vector3(0, 1.2, 0))
		add_mesh(root, sphere(0.32 if big else 0.22), gold_m, Vector3(0, 1.6 if big else 1.5, 0))
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.text = "%s\nS%d" % [tr["name"], tr["season"]]
		l.font_size = 30
		l.pixel_size = 0.006
		l.outline_size = 8
		l.modulate = GOLD_TXT
		l.position = Vector3(0, 2.25, 0)
		root.add_child(l)


func feature_prompt(sp: Dictionary) -> String:
	match sp["kind"]:
		"drills":
			return "[E] Enter the Proving Grounds  (mini-games: 1 energy each)   ·   Energy %d/%d" % [energy, MAX_ENERGY]
		"trophy":
			return "[E] Visit the Hall of Fame  (%d trophies)" % trophies.size()
		"rival":
			return "[E] Talk to your rival, %s" % rival.get("name", "")
	return ""


func features_activity(kind: String) -> bool:
	match kind:
		"drills":
			open_drill_menu()
			return true
		"trophy":
			show_notice(hall_text())
			return true
		"rival":
			show_notice("%s  —  your rival  (series %d-%d)\n\n%s" % [rival["name"], rival_w, rival_l, rival_line()])
			set_portrait("tyler", "TYLER REED")
			return true
	return false


func show_notice(text: String) -> void:
	state = "notice"
	moves_label.hide()
	dialog_label.text = text + "\n\n[E] Close"
	dialog_label.show()
	dialog_label.reset_size()
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func hall_text() -> String:
	var t := "HALL OF FAME\n\n"
	if trophies.is_empty():
		t += "Your trophy case is empty. Win awards and championships to fill it!\n"
	for tr in trophies:
		t += "*  Season %d  —  %s\n" % [tr["season"], tr["name"]]
	t += "\nCareer: %d wins  ·  %d TDs  ·  %d broken tackles  ·  Rival series %d-%d" % [game_wins, career_tds, career_broken, rival_w, rival_l]
	if not drill_best.is_empty():
		t += "\nProving Grounds records: "
		var parts := []
		if drill_best.has("dash"):
			parts.append("40-yd dash %.2fs" % float(drill_best["dash"]))
		for k in ["gauntlet", "smash", "toss"]:
			if drill_best.has(k):
				parts.append("%s %d" % [DRILLS[k]["name"], int(drill_best[k])])
		t += "  ·  ".join(PackedStringArray(parts))
	return t


# ---------------------------------------------------------------- random events

const EVENTS = DataStory.EVENTS   # data/story.gd


func start_event() -> void:
	if state != "town":
		return
	event_cur = EVENTS.pick_random()
	state = "event"
	moves_label.hide()
	var t := "%s\n\n%s\n" % [event_cur["title"], event_cur["text"]]
	var opts: Array = event_cur["opts"]
	for i in opts.size():
		t += "\n[%d]  %s" % [i + 1, opts[i]]
	dialog_label.text = t
	dialog_label.show()
	dialog_label.reset_size()
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func resolve_event(i: int) -> void:
	var r := ""
	var money := 150 + season * 40
	match String(event_cur["id"]) + str(i):
		"press0":
			prep_bonus += 0.05
			r = "The locker room loved that. Everyone's locked in."
		"press1":
			ult = maxf(ult, 50.0)
			r = "The quote goes viral. You'd better back it up..."
		"press2":
			gold += money
			r = "A cleat company calls the next morning. +%d gold." % money
		"injury0":
			if gold >= 120:
				gold -= 120
				r = "Good as new. Money well spent."
			else:
				prep_bonus -= 0.1
				r = "You can't afford it. You'll have to play through it (-10% next game)."
		"injury1":
			energy = maxi(energy - 1, 0)
			r = "A day on the couch. The leg feels fine."
		"injury2":
			prep_bonus -= 0.1
			r = "Tough guy. It's going to sting on Sunday."
		"offer0":
			prep_bonus += 0.08
			r = "Word gets around. Your teammates would run through a wall for you now."
		"offer1":
			gold += money * 2
			r = "The front office panics and cuts you a check: +%d gold." % (money * 2)
		"offer2":
			var it := roll_loot(false)
			if it["rarity"] == "Common":
				it["rarity"] = "Rare"
			r = "The agent leaves a gift: %s (%s)." % [it["name"], it["rarity"]]
		"fans0":
			if energy > 0:
				energy -= 1
				add_xp(150)
				r = "The kids had a blast. Teaching them sharpened your own footwork. +150 XP"
			else:
				r = "You're too tired today, but you promise to come back."
		"fans1":
			gold += 80
			r = "Your hand is cramping, but +80 gold."
		"fans2":
			r = "You slip out unnoticed."
		"beef0":
			prep_bonus += 0.05
			r = "Clear the air, move on. The team is tighter than ever."
		"beef1":
			var ol: Array = ["ox", "moose", "tomas", "hammer", "tiny"]
			var who: String = ol.pick_random()
			mate_lv[who] = mini(mate_lvl(who) + 3, MAX_MATE_LEVEL)
			r = "%s is so moved he trains all night. He's now level %d!" % [player_info(who)["name"], mate_lvl(who)]
			refresh_tags()
		"beef2":
			r = "It blows over. Probably."
		_:
			r = "Okay."
	update_hud()
	show_notice("%s\n\n%s" % [event_cur["title"], r])


# ---------------------------------------------------------------- PROVING GROUNDS (mini-games)

const DRILLS = DataPlaybook.DRILLS   # data/playbook.gd
var drill_kind := ""
var drill_best := {}
var drill_hits := 0
var drill_score := 0
var drill_throws := 0
var drill_cd := 0.0
var drill_targets: Array = []   # {node, base, amp, spd, ph, pts}
var drill_ball: Dictionary = {}  # in-flight toss


func drill_list() -> Array:
	return ["dash", "gauntlet", "toss"] if career_pos == "QB" else ["dash", "gauntlet", "smash"]


func open_drill_menu() -> void:
	state = "drillmenu"
	moves_label.hide()
	var t := "PROVING GROUNDS\nMini-games cost 1 energy (you have %d). Rewards: XP and gold, bonus for a new record.\n" % energy
	var dl := drill_list()
	for i in dl.size():
		var k: String = dl[i]
		var best := "—"
		if drill_best.has(k):
			best = ("%.2fs" % float(drill_best[k])) if k == "dash" else str(drill_best[k])
		t += "\n[%d]  %s   (record: %s)\n      %s" % [i + 1, DRILLS[k]["name"], best, DRILLS[k]["desc"]]
	t += "\n\n[E] Leave"
	dialog_label.text = t
	dialog_label.show()
	dialog_label.reset_size()
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func start_drill(kind: String) -> void:
	if energy <= 0:
		show_notice("PROVING GROUNDS\n\nYou're out of energy. Play your next game to recharge.")
		return
	energy -= 1
	drill_kind = kind
	set_music("theme", -12.0, 1.5)
	dialog_label.hide()
	moves_label.hide()
	figures_root.visible = true
	set_town_lighting(false)
	atmosphere_off()
	for c in figures_root.get_children():
		c.queue_free()
	defenders.clear()
	linemen.clear()
	receivers.clear()
	drill_targets.clear()
	drill_ball = {}
	qb_fig = {}
	cur = {"q": 0, "goal": "drill", "title": DRILLS[kind]["name"], "challenge": {"id": "none", "xp": 0}, "ball": 10}
	los = 20.0
	pos = Vector2(los, FIELD_W * 0.5)
	vel = Vector2.ZERO
	rb_down = false
	juke_cd = 0.0
	juke_timer = 0.0
	slow_timer = 0.0
	spin_cd = 0.0
	spin_timer = 0.0
	truck_window = 0.0
	truck_cd = 0.0
	truck_hit = false
	burst_timer = 0.0
	pass_state = ""
	carrier_override = {}
	ball_node.visible = false
	target_ring.visible = false
	play_time = 0.0
	broken = 0
	whiffs = 0
	drill_hits = 0
	drill_score = 0
	drill_throws = 0
	drill_cd = 0.0
	rb_fig = make_hero(JOSH_NUM)
	if rb_ring_mat == null:
		rb_ring_mat = StandardMaterial3D.new()
		rb_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ring := TorusMesh.new()
	ring.inner_radius = 0.7
	ring.outer_radius = 0.85
	var rmi := add_mesh(rb_fig["root"], ring, rb_ring_mat, Vector3(0, 0.03, 0))
	rmi.scale = Vector3(1, 0.15, 1)
	ring_node = rmi
	after_spawn()
	paint_field(Color(0.45, 0.12, 0.12))
	endzone_label.text = "PROVING GROUNDS"
	los_line.visible = false
	fd_line.visible = false
	var mid := FIELD_W * 0.5
	var dc := Color(0.6, 0.12, 0.12)
	var dh := Color(0.9, 0.9, 0.9)
	match kind:
		"dash":
			fd_line.position = Vector3(los + 40.0, 0.015, mid)
			fd_line.visible = true
		"gauntlet":
			fd_line.position = Vector3(los + 45.0, 0.015, mid)
			fd_line.visible = true
			for i in 6:
				var dd := make_def(["LB", "CB", "S"].pick_random(), Vector2(los + 8.0 + i * 6.0, mid + (5.0 if i % 2 == 0 else -5.0) + randf_range(-2, 2)),
					5.8 + level * 0.05, 20.0 + level * 2.0, dc, dh, 40 + i)
				dd["delay"] = 9999.0
				defenders.append(dd)
		"smash":
			for i in 8:
				var dm := make_def("DUMMY", Vector2(los + 5.0 + i * 3.2, mid + randf_range(-5, 5)), 0.0, 5.0, Color(0.85, 0.5, 0.1), Color(0.3, 0.3, 0.3), -1)
				dm["tackle"] = 5.0
				dm["delay"] = 9999.0
				defenders.append(dm)
		"toss":
			pos = Vector2(los, mid)
			var hm := StandardMaterial3D.new()
			hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			hm.albedo_color = Color(1.0, 0.8, 0.2)
			var dists := [10.0, 20.0, 32.0]
			for i in 3:
				var node := Node3D.new()
				figures_root.add_child(node)
				var tor := TorusMesh.new()
				tor.inner_radius = 1.1 - i * 0.15
				tor.outer_radius = 1.35 - i * 0.15
				var hoop := add_mesh(node, tor, hm, Vector3(0, 2.2, 0))
				hoop.rotation_degrees = Vector3(0, 0, 90)
				add_mesh(node, cylinder(0.06, 1.6), mat(Color(0.8, 0.8, 0.85), 0.4, 0.5), Vector3(0, 0.8, 0))
				var lab := Label3D.new()
				lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				lab.text = "[%d]  %d pts" % [i + 1, i + 1]
				lab.font_size = 64
				lab.pixel_size = 0.01
				lab.outline_size = 12
				lab.position = Vector3(0, 4.0, 0)
				node.add_child(lab)
				drill_targets.append({"node": node, "x": los + float(dists[i]), "amp": 4.0 + i * 3.0, "spd": 0.8 + i * 0.35,
					"ph": randf() * TAU, "pts": i + 1})
			update_toss_targets()
	(rb_fig["root"] as Node3D).rotation.y = 0.0
	for df in defenders:
		((df["fig"] as Dictionary)["root"] as Node3D).rotation.y = PI
	sync_figures(0.0)
	state = "pre_snap"
	set_controls("Toss: keys 1-3   ·   Enter: start" if kind == "toss" else field_controls())
	update_camera(0.0, true)
	show_center("PROVING GROUNDS  ·  %s\n\n%s\n\n[Enter] Start" % [String(DRILLS[kind]["name"]).to_upper(), DRILLS[kind]["desc"]])
	update_hud()


func update_toss_targets() -> void:
	for t in drill_targets:
		var y := FIELD_W * 0.5 + sin(play_time * float(t["spd"]) + float(t["ph"])) * float(t["amp"])
		(t["node"] as Node3D).position = Vector3(float(t["x"]), 0, y)
		t["pos"] = Vector2(float(t["x"]), y)


## Runs every frame during a drill. Returns true to skip the normal running engine.
func drill_update(delta: float) -> bool:
	match drill_kind:
		"tutorial":
			tutorial_update()
			return state != "play"
		"dash":
			if pos.x >= los + 40.0:
				drill_score = 0
				end_play("drill_done")
				return true
		"gauntlet":
			for d in defenders:
				if float(d["delay"]) > 9000.0 and pos.x > (d["pos"] as Vector2).x - 9.0:
					d["delay"] = play_time
			if pos.x >= los + 45.0:
				end_play("drill_done")
				return true
		"smash":
			var left := 0
			for d in defenders:
				var kb: Vector2 = d.get("kb", Vector2.ZERO)
				if not d.get("done", false) and kb.length() > 0.5:
					d["done"] = true
					d["stun"] = 9999.0
					drill_score += 1
					dust(d["pos"], 8, 1.2)
				if not d.get("done", false):
					left += 1
			if left == 0 or play_time >= 12.0:
				end_play("drill_done")
				return true
		"toss":
			update_toss_targets()
			drill_cd = maxf(drill_cd - delta, 0.0)
			if not drill_ball.is_empty():
				drill_ball["t"] = float(drill_ball["t"]) + delta
				var k := float(drill_ball["t"]) / float(drill_ball["dur"])
				var from: Vector3 = drill_ball["from"]
				var to: Vector2 = drill_ball["to"]
				var p := from.lerp(Vector3(to.x, 2.2, to.y), minf(k, 1.0))
				p.y += sin(minf(k, 1.0) * PI) * float(drill_ball["arc"])
				ball_node.position = p
				ball_node.visible = true
				if k >= 1.0:
					var tg: Dictionary = drill_ball["target"]
					if (tg["pos"] as Vector2).distance_to(to) < 1.3:
						drill_score += int(tg["pts"])
						popup(tg["pos"], "SWISH!  +%d" % int(tg["pts"]), Color(0.5, 1.0, 0.5), 4.6)
						confetti(Vector3(to.x, 2.2, to.y), 25)
					else:
						popup(to, "miss", Color(1, 0.6, 0.6), 3.4)
					drill_ball = {}
					ball_node.visible = false
					if drill_throws >= 10:
						end_play("drill_done")
			return true
	return false


func toss_throw(i: int) -> void:
	if drill_cd > 0.0 or not drill_ball.is_empty() or drill_throws >= 10 or i >= drill_targets.size():
		return
	drill_throws += 1
	drill_cd = 0.35
	var tg: Dictionary = drill_targets[i]
	var dist := float(tg["x"]) - pos.x
	var dur := 0.45 + dist * 0.018 - stat_val("arm") * 0.0008
	dur = clampf(dur, 0.35, 1.2)
	# Lead the hoop: aim where it will be
	var t_land := play_time + dur
	var aim_y := FIELD_W * 0.5 + sin(t_land * float(tg["spd"]) + float(tg["ph"])) * float(tg["amp"])
	var err := maxf(2.6 - stat_val("accuracy") * 0.02, 0.25) * (0.6 + dist / 40.0)
	if god_mode:
		err = 0.0
	var to := Vector2(float(tg["x"]), aim_y + randf_range(-err, err))
	drill_ball = {"t": 0.0, "dur": dur, "from": Vector3(pos.x, 1.9, pos.y), "to": to, "arc": 1.0 + dist * 0.12, "target": tg}
	popup(pos, "%d / 10" % drill_throws, Color.WHITE, 3.0)


func drill_contact(d: Dictionary) -> void:
	match drill_kind:
		"smash", "tutorial":
			slow_timer = 0.5
			vel = -vel * 0.3
			d["stun"] = maxf(float(d["stun"]), 0.4)
			popup(pos, "Use TRUCK  [", Color(1, 0.7, 0.4))
		"gauntlet":
			drill_hits += 1
			d["stun"] = 1.5
			slow_timer = 0.5
			cam_shake = 0.25
			dust(pos, 6, 1.0)
			popup(pos, "HIT  %d / 3" % drill_hits, Color(1, 0.5, 0.5))
			if drill_hits >= 3:
				end_play("drill_fail")
		_:
			pass


func finish_drill(reason: String) -> void:
	if drill_kind == "tutorial":
		finish_tutorial()
		return
	state = "after_play"
	vel = Vector2.ZERO
	var dname: String = DRILLS[drill_kind]["name"]
	var t := "PROVING GROUNDS  ·  %s\n\n" % dname.to_upper()
	var xp_gain := 0
	var gold_gain := 0
	var record := false
	match drill_kind:
		"dash":
			if reason == "drill_done":
				var tm := play_time
				t += "Time: %.2f seconds\n" % tm
				xp_gain = int(clampf((9.0 - tm) * 45.0, 25.0, 320.0))
				gold_gain = xp_gain / 3
				if not drill_best.has("dash") or tm < float(drill_best["dash"]):
					record = true
					drill_best["dash"] = tm
			else:
				t += "You ran out of bounds! No time.\n"
				xp_gain = 10
		"gauntlet":
			if reason == "drill_done":
				drill_score = maxi(6 - drill_hits, 0) * 10 + whiffs * 15 + maxi(0, 20 - int(play_time * 2.0))
				t += "MADE IT!  %d juke%s, %d hit%s, %.1fs\nScore: %d\n" % [whiffs, "" if whiffs == 1 else "s", drill_hits, "" if drill_hits == 1 else "s", play_time, drill_score]
			else:
				drill_score = whiffs * 10
				t += ("Three hits and you're out." if reason == "drill_fail" else "Out of bounds!") + "\nScore: %d\n" % drill_score
			xp_gain = 30 + drill_score * 2
			gold_gain = drill_score
		"smash":
			t += "Dummies smashed: %d / 8\n" % drill_score
			xp_gain = 20 + drill_score * 25
			gold_gain = drill_score * 12
		"toss":
			t += "Points: %d  (10 throws)\n" % drill_score
			xp_gain = 30 + drill_score * 15
			gold_gain = drill_score * 8
	if drill_kind != "dash" and drill_score > int(drill_best.get(drill_kind, -1)):
		record = true
		drill_best[drill_kind] = drill_score
	if record and xp_gain > 25:
		xp_gain += 75
		t += "NEW RECORD!  (+75 bonus XP)\n"
		anime_banner("NEW RECORD!", Color(0.5, 1.0, 0.6))
	var ups := add_xp(xp_gain)
	gold += gold_gain
	t += "\n+%d XP   ·   +%d gold" % [xp_gain, gold_gain]
	if ups > 0:
		t += "\nLEVEL UP!  You're now Level %d" % level
		anime_banner("LEVEL UP!", Color(1.0, 0.85, 0.2))
	center_body = t
	refresh_center()
	update_hud()


func drill_return() -> void:
	if drill_kind == "tutorial":
		tutorial_return()
		return
	drill_kind = ""
	drill_targets.clear()
	drill_ball = {}
	for c in figures_root.get_children():
		c.queue_free()
	defenders.clear()
	rb_fig = {}
	los_line.visible = true
	from_drill = true
	var e := energy
	go_to_town()
	energy = e
	update_hud()


# ================================================================== AWARDS NIGHT

var awards_panel: PanelContainer
var awards_note := ""
var awards_done_season := 0


func build_awards_ui() -> void:
	awards_panel = PanelContainer.new()
	awards_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.98), GOLD, 2, 10, 18))
	awards_panel.hide()
	ui_layer.add_child(awards_panel)


func entry_by(stat_fn: Callable) -> Dictionary:
	var best: Dictionary = {}
	var bv := -1
	for e in all_league_entries():
		var v: int = stat_fn.call(e["d"])
		if v > bv:
			bv = v
			best = e
	if not best.is_empty():
		best["v"] = bv
	return best


func show_awards(note: String) -> void:
	awards_note = note
	awards_done_season = season
	add_history()
	state = "awards"
	center.hide()
	clear_children(awards_panel)
	var awards := []
	var mvp := season_mvp()
	awards.append(["LEAGUE MVP", mvp, "%d total yds" % (int((mvp.get("d", {}) as Dictionary).get("rush_yds", 0)) + int((mvp.get("d", {}) as Dictionary).get("rec_yds", 0)) + int((mvp.get("d", {}) as Dictionary).get("pass_yds", 0)))])
	var opoy := entry_by(func(d): return int(d.get("rush_yds", 0)) + int(d.get("rec_yds", 0)))
	awards.append(["OFFENSIVE PLAYER OF THE YEAR", opoy, "%d scrimmage yds" % int(opoy.get("v", 0))])
	var td_king := entry_by(func(d): return int(d.get("rush_td", 0)) + int(d.get("rec_td", 0)) + int(d.get("pass_td", 0)))
	awards.append(["TOUCHDOWN KING", td_king, "%d TD" % int(td_king.get("v", 0))])
	var pq := entry_by(func(d): return int(d.get("pass_yds", 0)))
	var rq := entry_by(func(d): return int(d.get("rush_yds", 0)))
	var wq := entry_by(func(d): return int(d.get("rec_yds", 0)))
	awards.append(["ALL-LEAGUE QB", pq, "%d pass yds" % int(pq.get("v", 0))])
	awards.append(["ALL-LEAGUE RB", rq, "%d rush yds" % int(rq.get("v", 0))])
	awards.append(["ALL-LEAGUE WR", wq, "%d rec yds" % int(wq.get("v", 0))])
	if season == 1:
		var you_e := {}
		for e in all_league_entries():
			if e["id"] == "you":
				you_e = e
		if not you_e.is_empty() and mvp_score(you_e["d"]) >= mvp_score(mvp.get("d", {})) * 0.3:
			awards.append(["ROOKIE OF THE YEAR", you_e, "the future is now"])
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	awards_panel.add_child(root)
	root.add_child(top_bar("AWARDS NIGHT", "SEASON %d  ·  %s" % [season, String(LEAGUES[league_idx]["name"]).to_upper()]))
	var champ := "—"
	if season_champion >= 0 and season_champion < league_teams.size():
		champ = String((league_teams[season_champion] as Dictionary)["name"])
	var ch := hdr("CHAMPIONS:  %s" % champ.to_upper(), 24, GOLD_TXT if season_champion == 0 else Color.WHITE)
	ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(ch)
	var won_list := []
	if season_champion == 0:
		won_list.append("%s CHAMPION" % String(LEAGUES[league_idx]["name"]).to_upper().replace(" LEAGUE", ""))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for a in awards:
		var e: Dictionary = a[1]
		var mine: bool = e.get("id", "") == "you"
		if mine:
			won_list.append(a[0])
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", flat_box(Color(0.22, 0.16, 0.04) if mine else Color(0.03, 0.05, 0.09), GOLD if mine else GOLD_DIM, 2 if mine else 1, 6, 10))
		card.custom_minimum_size = Vector2(540, 0)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		var face := TextureRect.new()
		face.texture = face_tex(String(e.get("id", "x")))
		face.custom_minimum_size = Vector2(56, 56)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(face)
		var v := VBoxContainer.new()
		v.add_child(hdr(a[0], 14, GOLD_TXT))
		v.add_child(hdr("%s  (%s)" % [e.get("name", "—"), e.get("team", "")], 19, GOLD_TXT if mine else Color.WHITE))
		v.add_child(mk_label(String(a[2]), 13, Color(0.7, 0.76, 0.88), 2))
		hb.add_child(v)
		card.add_child(hb)
		grid.add_child(card)
	root.add_child(grid)
	var rew := ""
	if won_list.is_empty():
		rew = "No hardware for you this year. Next season, take it all."
	else:
		var g := 250 * won_list.size()
		var x := 150 * won_list.size()
		gold += g
		add_xp(x)
		for w in won_list:
			trophies.append({"name": w, "season": season})
		rew = "YOU WON:  %s\n+%d gold  ·  +%d XP  ·  trophies added to the Hall of Fame in town" % [", ".join(PackedStringArray(won_list)), g, x]
		anime_banner("AWARD WINNER!", Color(1.0, 0.85, 0.2))
	var rl := mk_label(rew, 17, GOLD_TXT if not won_list.is_empty() else Color(0.75, 0.8, 0.9), 2)
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(rl)
	var hint := mk_label("[Enter] Continue", 14, Color(0.6, 0.66, 0.78), 2)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)
	awards_panel.show()
	awards_panel.reset_size()
	update_hud()


# ================================================================== input for the new screens

## Returns true when the key was used here.
func features_input(k: int) -> bool:
	if state == "sim_recap":
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
			close_sim_recap()
		return true
	if state == "box_score":
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
			close_box_score()
		return true
	if state == "def_show":
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE or k == KEY_ESCAPE:
			next_ds_play()
		return true
	if k == KEY_8 and try_taunt():
		return true
	if (k == KEY_MINUS or k == KEY_KP_SUBTRACT) and state in ["pre_snap", "play", "after_play"] and OS.is_debug_build():
		quick_win()
		return true
	if review_input(k):
		return true
	match state:
		"pre_snap":
			if cutaway_lock:
				if k == KEY_ENTER or k == KEY_SPACE:
					skip_cutaway()   # Enter skips the star's cutaway
				return true
			if snap_pending:
				return true   # play is called, waiting for the snap
			if k >= KEY_1 and k <= KEY_6 and cur_look != "" and book_open:
				choose_play(k - KEY_1)
				queue_snap()
				return true
		"cutscene":
			cutscene_input(k)
			return true
		"awards":
			if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
				awards_panel.hide()
				end_season(awards_note)
			return true
		"town":
			if k == KEY_F:
				pet_goku()
				return true
			if k == KEY_B:
				show_bonds()
				return true
		"notice":
			if k == KEY_E or k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_ESCAPE:
				dialog_label.hide()
				state = "town"
			return true
		"bonds":
			if k == KEY_W or k == KEY_UP:
				bond_sel = (bond_sel - 1 + BOND_ORDER.size()) % BOND_ORDER.size()
				refresh_bonds()
			elif k == KEY_S or k == KEY_DOWN:
				bond_sel = (bond_sel + 1) % BOND_ORDER.size()
				refresh_bonds()
			elif k == KEY_B or k == KEY_E or k == KEY_ESCAPE:
				close_bonds()
			return true
		"event":
			if k >= KEY_1 and k <= KEY_3:
				resolve_event(k - KEY_1)
			return true
		"drillmenu":
			var dl := drill_list()
			if k >= KEY_1 and k < KEY_1 + dl.size():
				start_drill(dl[k - KEY_1])
			elif k == KEY_E or k == KEY_ESCAPE or k == KEY_ENTER:
				dialog_label.hide()
				state = "town"
			return true
		"shop":
			if k == KEY_X:
				sell_selected()
				return true
		"play":
			if drill_kind == "toss" and k >= KEY_1 and k <= KEY_3:
				toss_throw(k - KEY_1)
				return true
			if (k == KEY_9 or k == KEY_F or k == KEY_Q) and drill_kind == "" and not in_camp:
				try_ult()
				return true
		"after_play":
			if drill_kind != "" and (k == KEY_ENTER or k == KEY_KP_ENTER):
				drill_return()
				return true
	return false


# ================================================================== HERO MODEL (your player)

const HERO_PATH := "res://models/football_player.glb"
const JOSH_PATH := "res://models/josh12.glb"   # the Meshy hero (rigged, faces +Z, number printed on the jersey)
var HERO_YAW := -90.0            # turns the hero model to face +X (downfield)
var hero_builtin_ball := false
var hero_baked_number := false   # true when the number is painted into the model's texture
var hero_template: Node3D = null
var hero_anims := {}             # run / idle / ready / walk -> animation name


## Loads your hero model. Works whether or not Godot has imported the .glb yet.
func load_glb_scene(path: String) -> Node:
	var node: Node = null
	if ResourceLoader.exists(path):
		var ps := load(path) as PackedScene
		if ps:
			node = ps.instantiate()
	if node == null and FileAccess.file_exists(path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path(path), st) == OK:
			node = doc.generate_scene(st)
	return node


func load_hero() -> void:
	var node: Node = load_glb_scene(JOSH_PATH)
	if node:
		HERO_YAW = 90.0
		hero_builtin_ball = false
		hero_baked_number = true
	else:
		node = load_glb_scene(HERO_PATH)
	if node == null:
		print("No hero model found, using the standard player model.")
		return
	hero_template = node as Node3D
	var ap := find_node_of(hero_template, "AnimationPlayer") as AnimationPlayer
	if ap == null:
		hero_template = null
		return
	for nm in ap.get_animation_list():
		var low := String(nm).to_lower()
		if low.contains("running_2"):
			continue
		if low.contains("penguin"):
			hero_anims["penguin"] = nm
			continue
		for key in ["run", "idle", "ready", "walk", "throw"]:
			if low.contains(key) and not hero_anims.has(key):
				hero_anims[key] = nm
		if low.contains("strut") and not hero_anims.has("strut"):
			hero_anims["strut"] = nm
		if low.contains("dance") and not hero_anims.has("dance"):
			hero_anims["dance"] = nm
	# No idle clip? Build one from the model's own standing pose
	if not hero_anims.has("idle") and hero_anims.has("run"):
		var idle := make_rest_anim(ap, hero_template, StringName(hero_anims["run"]))
		if idle:
			var lib := ap.get_animation_library("")
			if lib:
				lib.add_animation("Idle", idle)
				hero_anims["idle"] = "Idle"
	if not hero_anims.has("ready") and hero_anims.has("idle"):
		hero_anims["ready"] = hero_anims["idle"]
	# Meshy's throw slides him ~1.5 m across the ground: keep his hips in place
	if hero_anims.has("throw"):
		pin_root_motion(ap.get_animation(hero_anims["throw"]))
	print("Hero animations: ", ap.get_animation_list(), "  using ", hero_anims)
	if not hero_anims.has("run"):
		hero_template = null


## Where a mesh's vertices really end up in the world. A skinned mesh is drawn through
## its bones (skeleton * bone pose * bind pose), not through its own node, so rigs with a
## 0.01 armature scale (Meshy, Mixamo) would otherwise be measured 100x too small.
func skinned_xform(mesh_i: MeshInstance3D) -> Transform3D:
	var skin := mesh_i.skin
	if skin == null or skin.get_bind_count() == 0:
		return mesh_i.global_transform
	var skel := mesh_i.get_node_or_null(mesh_i.skeleton) as Skeleton3D
	if skel == null:
		return mesh_i.global_transform
	var pick := 0
	for i in skin.get_bind_count():
		if String(skin.get_bind_name(i)).to_lower().contains("hips"):
			pick = i
			break
	var bone := skin.get_bind_bone(pick)
	if bone < 0:
		bone = skel.find_bone(skin.get_bind_name(pick))
	if bone < 0:
		return mesh_i.global_transform
	return skel.global_transform * skel.get_bone_global_pose(bone) * skin.get_bind_pose(pick)


## Removes the sideways/forward drift of the hips so a clip plays on the spot.
func pin_root_motion(anim: Animation) -> void:
	if anim == null:
		return
	for t in anim.get_track_count():
		if anim.track_get_type(t) != Animation.TYPE_POSITION_3D:
			continue
		if not String(anim.track_get_path(t)).to_lower().ends_with("hips"):
			continue
		if anim.track_get_key_count(t) == 0:
			continue
		var first: Vector3 = anim.track_get_key_value(t, 0)
		for kk in anim.track_get_key_count(t):
			var v: Vector3 = anim.track_get_key_value(t, kk)
			anim.track_set_key_value(t, kk, Vector3(first.x, v.y, first.z))


## Your player: the hero model if it's there, otherwise the normal figure.
func make_hero(number: int, parent: Node3D = null) -> Dictionary:
	if hero_template == null:
		return make_figure(HOME_JERSEY, HOME_HELMET, number, parent)
	var root := Node3D.new()
	(parent if parent else figures_root).add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var model := hero_template.duplicate() as Node3D
	body.add_child(model)
	model.rotation_degrees.y = HERO_YAW
	var meshes: Array = []
	collect_meshes(model, meshes)
	var box_all := AABB()
	var first := true
	var inv := model.global_transform.affine_inverse()
	for mi in meshes:
		var mesh_i: MeshInstance3D = mi
		var bb: AABB = (inv * skinned_xform(mesh_i)) * mesh_i.get_aabb()
		box_all = bb if first else box_all.merge(bb)
		first = false
	var sc := PLAYER_HEIGHT * 1.04 / maxf(box_all.size.y, 0.001)
	model.scale = Vector3(sc, sc, sc)
	model.position.y = -box_all.position.y * sc
	# Anime ink outline on every surface, keeping the model's own colors
	for mi in meshes:
		var mesh_i: MeshInstance3D = mi
		var ms := skinned_xform(mesh_i).basis.get_scale()
		for si in mesh_i.mesh.get_surface_count():
			var m := mesh_i.get_active_material(si)
			if m is BaseMaterial3D:
				var dup := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
				if hero_builtin_ball:
					dup.vertex_color_use_as_albedo = true
				dup.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
				dup.specular_mode = BaseMaterial3D.SPECULAR_TOON
				# Meshy exports him as fully metallic: make him cloth and plastic, not chrome
				dup.metallic = 0.0
				dup.metallic_texture = null
				dup.metallic_specular = 0.2
				dup.roughness = 0.9
				dup.roughness_texture = null
				dup.emission_enabled = false
				dup.rim_enabled = true
				dup.rim = 0.1
				dup.next_pass = outline_mat(0.018 / maxf(maxf(ms.x, ms.y), 0.0001))
				mesh_i.set_surface_override_material(si, dup)
	for facing in ([] if number < 0 or hero_builtin_ball or hero_baked_number else [-90.0, 90.0]):
		var n := Label3D.new()
		n.text = str(number)
		n.font_size = 64
		n.pixel_size = 0.006
		n.outline_size = 8
		n.modulate = Color.WHITE
		n.double_sided = false
		n.rotation_degrees = Vector3(0, facing, 0)
		n.position = Vector3(0.25 * (1.0 if facing > 0 else -1.0), 1.32, 0)
		body.add_child(n)
	var ap := find_node_of(model, "AnimationPlayer") as AnimationPlayer
	for key in hero_anims:
		if ap.has_animation(hero_anims[key]) and key != "throw":
			ap.get_animation(hero_anims[key]).loop_mode = Animation.LOOP_LINEAR
	ap.play(hero_anims.get("idle", hero_anims["run"]))
	var skel := find_node_of(model, "Skeleton3D") as Skeleton3D
	return {"root": root, "body": body, "ap": ap, "anim": "idle", "t": 0.0, "skel": skel, "hero": true}



# ================================================================== OPENING CUTSCENE (the betrayal)

const LOCKER_ORIGIN := Vector3(60, -500, 26)   # far below everything, like the town
const FRIEND_NAME := "Tyler Reed"
const FRIEND_FULL := "Tyler Reed"
var cs_root: Node3D
var cs_game_root: Node3D
var cs_i := -1
var cs_t := 0.0
var cs_wait := false
var cs_dur := 0.0
var cs_actors := {}      # name -> {fig, pos, target, spd, face, game}
var cs_cam_pos := Vector3.ZERO
var cs_cam_look := Vector3.ZERO
var cs_follow := ""
var cs_overlay: ColorRect
var cs_title: Label
var cs_door: Node3D
var cs_bag: Node3D
const CS_LAST := 22


func start_intro() -> void:
	state = "cutscene"
	center.hide()
	hud_panel.visible = false
	moves_label.hide()
	set_controls("Enter: next     Esc: skip intro")
	if cs_overlay == null:
		cs_overlay = ColorRect.new()
		cs_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		cs_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cs_overlay.color = Color(0, 0, 0, 0)
		ui_layer.add_child(cs_overlay)
		cs_title = Label.new()
		cs_title.set_anchors_preset(Control.PRESET_FULL_RECT)
		cs_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cs_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cs_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cs_title.add_theme_font_override("font", head_font)
		cs_title.add_theme_font_size_override("font_size", 34)
		cs_title.add_theme_color_override("font_color", Color(0.95, 0.92, 0.85))
		cs_overlay.add_child(cs_title)
		ui_layer.move_child(dialog_label, -1)
		ui_layer.move_child(controls, -1)
	cs_choice = false
	cs_i = -1
	cs_next()


func build_locker_room() -> void:
	if cs_root:
		cs_root.queue_free()
	cs_root = Node3D.new()
	cs_root.position = LOCKER_ORIGIN
	add_child(cs_root)
	var tile := mat(Color(0.32, 0.34, 0.38), 0.6)
	var wall := mat(Color(0.55, 0.58, 0.62), 0.85)
	var steel := mat(Color(0.18, 0.28, 0.5), 0.35, 0.6)
	var wood := mat(Color(0.55, 0.38, 0.2), 0.7)
	add_mesh(cs_root, box(18, 0.2, 12), tile, Vector3(0, -0.1, 0))
	add_mesh(cs_root, box(18, 0.2, 12), wall, Vector3(0, 4.6, 0))
	add_mesh(cs_root, box(18, 4.6, 0.3), wall, Vector3(0, 2.3, -5.5))
	add_mesh(cs_root, box(18, 4.6, 0.3), wall, Vector3(0, 2.3, 5.5))
	add_mesh(cs_root, box(0.3, 4.6, 12), wall, Vector3(-8.5, 2.3, 0))
	add_mesh(cs_root, box(0.3, 4.6, 6.5), wall, Vector3(8.5, 2.3, -2.6))   # door gap at z 0.7..3
	add_mesh(cs_root, box(0.3, 4.6, 2.4), wall, Vector3(8.5, 2.3, 4.3))
	add_mesh(cs_root, box(0.3, 1.4, 2.3), wall, Vector3(8.5, 3.9, 1.85))
	# Lockers along the back wall
	var names := ["OKAFOR", "REYES", "BROOKS", "LINDQVIST", "JOSH", FRIEND_NAME.split(" ")[1].to_upper(), "CALLOWAY", "TOMAS", "KING"]
	var nums := [72, 63, 69, 66, hero_num(), 54, 44, 55, 11]
	for i in names.size():
		var x := -6.0 + i * 1.5
		add_mesh(cs_root, box(1.4, 3.0, 0.9), steel, Vector3(x, 1.5, -4.9))
		var pivot := Node3D.new()
		pivot.position = Vector3(x - 0.68, 1.55, -4.42)
		cs_root.add_child(pivot)
		var door := add_mesh(pivot, box(1.34, 2.8, 0.06), mat(Color(0.22, 0.34, 0.6), 0.35, 0.6), Vector3(0.67, 0, 0))
		for v in 4:
			add_mesh(door, box(0.8, 0.05, 0.02), mat(Color(0.08, 0.1, 0.16), 0.5), Vector3(0, 1.1 - v * 0.12, 0.04))
		var plate := Label3D.new()
		plate.text = "%s\n#%d" % [names[i], nums[i]]
		plate.font_size = 40
		plate.pixel_size = 0.006
		plate.outline_size = 6
		plate.modulate = GOLD_TXT if names[i] == "JOSH" else Color.WHITE
		plate.position = Vector3(x, 3.25, -4.4)
		cs_root.add_child(plate)
		if names[i] == "JOSH":
			cs_door = pivot
	# Benches
	for bz in [-2.6, 1.8]:
		add_mesh(cs_root, box(12, 0.12, 0.7), wood, Vector3(-0.5, 0.55, bz))
		for bx in [-6.0, -0.5, 5.0]:
			add_mesh(cs_root, box(0.15, 0.5, 0.5), steel, Vector3(bx, 0.25, bz))
	# Banner
	var ban := Label3D.new()
	ban.text = "IRONVALE TITANS\nSTATE CHAMPIONSHIP TONIGHT"
	ban.font = head_font
	ban.font_size = 90
	ban.pixel_size = 0.01
	ban.outline_size = 12
	ban.modulate = HOME_HELMET
	ban.rotation_degrees = Vector3(0, 90, 0)
	ban.position = Vector3(-8.3, 3.0, 0)
	cs_root.add_child(ban)
	# Lights
	for lx in [-5.0, 0.0, 5.0]:
		var l := OmniLight3D.new()
		l.position = Vector3(lx, 4.1, 0)
		l.omni_range = 11.0
		l.light_energy = 1.6
		l.light_color = Color(1.0, 0.93, 0.8)
		cs_root.add_child(l)
		add_mesh(cs_root, box(1.6, 0.08, 0.5), fx_mat(Color(1, 0.97, 0.88), true), Vector3(lx, 4.45, 0))
	# The bag (hidden until Tyler plants it)
	cs_bag = Node3D.new()
	cs_bag.visible = false
	cs_bag.position = Vector3(0, 0.5, -4.85)
	cs_root.add_child(cs_bag)
	add_mesh(cs_bag, box(0.9, 0.45, 0.45), mat(Color(0.08, 0.08, 0.1), 0.6), Vector3.ZERO)
	add_mesh(cs_bag, cylinder(0.08, 0.2), mat(Color(1.0, 0.55, 0.1), 0.3), Vector3(0.15, 0.33, 0.1))
	add_mesh(cs_bag, cylinder(0.085, 0.05), mat(Color.WHITE, 0.3), Vector3(0.15, 0.45, 0.1))
	# Actors
	for key in cs_actors.keys():
		if key != "bedyou":
			cs_actors.erase(key)
	add_actor("you", make_hero(hero_num(), cs_root), Vector2(-0.2, -1.6), -PI * 0.5)
	add_actor("tyler", make_figure(HOME_JERSEY, HOME_HELMET, 54, cs_root), Vector2(1.7, -1.2), PI)
	add_actor("ox", make_figure(HOME_JERSEY, HOME_HELMET, 72, cs_root), Vector2(-5.5, 1.0), 0.0)
	add_actor("hammer", make_figure(HOME_JERSEY, HOME_HELMET, 63, cs_root), Vector2(-3.8, 2.6), 0.3)
	add_actor("coach", make_figure(Color(0.15, 0.15, 0.17), Color(0.1, 0.1, 0.1), -1, cs_root), Vector2(11, 1.8), PI)
	add_actor("official", make_figure(Color(0.92, 0.92, 0.92), Color(0.1, 0.1, 0.1), -1, cs_root), Vector2(12, 2.4), PI)


func add_actor(id: String, fig: Dictionary, p: Vector2, face: float) -> void:
	cs_actors[id] = {"fig": fig, "pos": p, "target": p, "spd": 3.0, "face": face}
	animate_fig(fig, p, Vector2.ZERO, false, 0.0)
	(fig["root"] as Node3D).rotation.y = face


func cs_move(id: String, to: Vector2, spd: float = 3.2) -> void:
	var a: Dictionary = cs_actors[id]
	a["target"] = to
	a["spd"] = spd


func cs_face(id: String, toward: Vector2) -> void:
	var a: Dictionary = cs_actors[id]
	var d: Vector2 = toward - (a["pos"] as Vector2)
	a["face"] = atan2(-d.y, d.x)


func cs_cam(p: Vector3, look: Vector3, snap: bool = false) -> void:
	var base := cs_base()
	cs_cam_pos = base + p
	cs_cam_look = base + look
	if snap:
		cam.position = cs_cam_pos
		cam_look = cs_cam_look
		cam.look_at(cam_look, Vector3.UP)


func cs_say(speaker: String, text: String, pid: String = "") -> void:
	dialog_label.text = "\n%s\n\n[Enter] ▸" % text
	speaker_plate.text = speaker
	speaker_plate.visible = speaker != ""
	if head_font:
		speaker_plate.add_theme_font_override("font", head_font)
	dialog_label.show()
	dialog_label.reset_size()
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)
	cs_wait = true
	set_portrait(pid, speaker.split("  ")[0])


func cs_card(text: String, wait: bool = true) -> void:
	dialog_label.hide()
	cs_overlay.color = Color(0, 0, 0, 1)
	cs_title.text = text + ("\n\n\n[Enter]" if wait else "")
	cs_wait = wait


func cs_clear_card() -> void:
	cs_overlay.color = Color(0, 0, 0, 0)
	cs_title.text = ""


func cs_auto(sec: float) -> void:
	dialog_label.hide()
	cs_wait = false
	cs_dur = sec



func add_game_actor(id: String, fig: Dictionary, p: Vector2, face: float) -> void:
	add_actor(id, fig, p, face)


func cs_plant() -> void:
	cs_bag.visible = true
	flash_rect.color = Color(0.8, 0.05, 0.05, 0.35)
	play_sfx("hit", 0.0, -8.0)


func end_intro() -> void:
	fade_music(-9.0, 2.0)
	# One last card before the game starts
	cs_i = CS_LAST + 1
	dialog_label.hide()
	cs_card("MONDAY MORNING\n\nHearthfield Legends Training Camp.\nThe Iron League: the very bottom of the football world.\n\nLevel 1. Again.\n\nAnd somewhere out there, whoever set him up is still watching.")


func finish_intro() -> void:
	set_music("theme", -12.0, 2.5)
	cs_choice = false
	restore_adjustments()
	cs_i = 999
	Engine.time_scale = 1.0
	dialog_label.hide()
	cs_clear_card()
	if cs_root:
		cs_root.queue_free()
		cs_root = null
	if cs_game_root:
		cs_game_root.queue_free()
		cs_game_root = null
	cs_actors = {}
	if cs_bed_root:
		cs_bed_root.queue_free()
		cs_bed_root = null
	cs_dog = {}
	atmosphere_off()
	set_town_lighting(false)
	figures_root.visible = true
	ribbon_flash = 0.0
	set_controls(field_controls())
	anime_banner("YOUR LEGEND BEGINS", Color(1.0, 0.85, 0.2))
	start_tutorial()



func cutscene_camera(delta: float) -> void:
	var k := minf(1.0, delta * 3.0)
	cam.position = cam.position.lerp(cs_cam_pos, k)
	cam_look = cam_look.lerp(cs_cam_look, k)
	cam.look_at(cam_look, Vector3.UP)



# ================================================================== SOUND EFFECTS (made in code, no files needed)

var sfx_streams := {}
var sfx_players: Array = []
var sfx_next := 0
var perfect_pass := false
var trail_t := 0.0


func build_sfx() -> void:
	for kind in ["smack", "hit", "whoosh", "chime", "roar", "catch", "spiral", "buzz", "bark", "shatter", "ki", "ki_boom", "ki_charge", "ki_beam"]:
		sfx_streams[kind] = synth(kind)
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)


func play_sfx(kind: String, pitch_var: float = 0.08, vol_db: float = 0.0) -> void:
	if not sfx_streams.has(kind) or sfx_players.is_empty():
		return
	var p: AudioStreamPlayer = sfx_players[sfx_next]
	sfx_next = (sfx_next + 1) % sfx_players.size()
	p.stream = sfx_streams[kind]
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	p.volume_db = vol_db
	p.play()


func synth(kind: String) -> AudioStreamWAV:
	var rate := 22050
	var dur: float = {"smack": 0.45, "hit": 0.3, "whoosh": 0.32, "chime": 1.1, "roar": 2.4, "catch": 0.16, "spiral": 0.7, "buzz": 1.4, "bark": 0.22, "shatter": 1.1,
		"ki": 0.55, "ki_boom": 0.9, "ki_charge": 1.3, "ki_beam": 1.6}[kind]
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var lp := 0.0
	var lp2 := 0.0
	var ph := 0.0
	for i in n:
		var t := float(i) / rate
		var noise := randf_range(-1.0, 1.0)
		var s := 0.0
		match kind:
			"smack":
				# a deep, padded THUD: falling bass punch + muffled pad crunch, no harsh crack
				ph += TAU * (46.0 + 80.0 * exp(-t * 26.0)) / rate
				lp = lerpf(lp, noise, 0.1)
				lp2 = lerpf(lp2, lp, 0.25)
				s = sin(ph) * exp(-t * 8.0) * 0.95
				s += lp2 * 3.0 * exp(-t * 16.0) * minf(t / 0.004, 1.0)
				s = tanh(s * 1.1) * 0.85
			"hit":
				lp = lerpf(lp, noise, 0.35)
				s = lp * exp(-t * 26.0) * 0.6 + sin(TAU * 55.0 * t) * exp(-t * 12.0) * 0.6
			"whoosh":
				lp = lerpf(lp, noise, 0.08 + 0.25 * t / dur)
				s = lp * sin(PI * t / dur) * 1.6
			"chime":
				var notes := [880.0, 1108.7, 1318.5, 1760.0]
				for k in notes.size():
					var st := k * 0.08
					if t >= st:
						var tt := t - st
						s += (sin(TAU * notes[k] * tt) + 0.3 * sin(TAU * notes[k] * 2.0 * tt)) * exp(-tt * 4.0) * 0.22
			"roar":
				lp = lerpf(lp, noise, 0.12)
				lp2 = lerpf(lp2, lp, 0.3)
				var env := minf(t / 0.35, 1.0) * exp(-maxf(t - 0.6, 0.0) * 1.4)
				s = lp2 * env * 2.2
			"catch":
				lp = lerpf(lp, noise, 0.4)
				s = sin(TAU * 110.0 * t) * exp(-t * 28.0) * 0.8 + lp * exp(-t * 40.0) * 0.4
			"shatter":
				lp = lerpf(lp, noise, 0.3)
				s = (noise - lp) * exp(-t * 9.0) * 0.9
				for tk in [[0.0, 2900.0], [0.05, 3700.0], [0.11, 2300.0], [0.16, 4400.0], [0.24, 3100.0], [0.33, 5200.0]]:
					if t >= tk[0]:
						s += sin(TAU * tk[1] * (t - tk[0])) * exp(-(t - tk[0]) * 18.0) * 0.25
				s += sin(TAU * 70.0 * t) * exp(-t * 20.0) * 0.6
			"buzz":
				var on := 1.0 if fmod(t, 0.7) < 0.42 else 0.0
				s = signf(sin(TAU * 150.0 * t)) * 0.25 * on * (0.8 + 0.2 * sin(TAU * 9.0 * t))
			"bark":
				var f0 := 620.0 * exp(-t * 5.0) + 260.0
				lp = lerpf(lp, noise, 0.5)
				var vow := sin(TAU * f0 * t) + 0.6 * sin(TAU * f0 * 2.0 * t) + 0.3 * sin(TAU * f0 * 3.0 * t)
				s = (vow * 0.55 + lp * 0.35) * minf(t / 0.01, 1.0) * exp(-t * 14.0)
				s = tanh(s * 2.0) * 0.8
			"spiral":
				lp = lerpf(lp, noise, 0.15)
				s = lp * sin(PI * t / dur) * 0.9 * (0.6 + 0.4 * sin(TAU * 18.0 * t))
			"ki":
				# energy shot: a fast rising zap with a buzzy core and a hissy tail
				var f1 := 220.0 + 1400.0 * (1.0 - exp(-t * 9.0))
				ph += TAU * f1 / rate
				lp = lerpf(lp, noise, 0.5)
				var env2 := minf(t / 0.015, 1.0) * exp(-t * 6.0)
				s = (tanh(sin(ph) * 3.0) * 0.45 + sin(ph * 0.5) * 0.3 + lp * 0.35) * env2
			"ki_boom":
				# energy explosion: bright crack, then a deep rumble
				ph += TAU * (40.0 + 120.0 * exp(-t * 10.0)) / rate
				lp = lerpf(lp, noise, 0.2)
				lp2 = lerpf(lp2, lp, 0.2)
				s = noise * exp(-t * 40.0) * 0.7 + sin(ph) * exp(-t * 4.5) * 0.8 + lp2 * 2.2 * exp(-t * 3.0)
				s = tanh(s * 1.3) * 0.9
			"ki_charge":
				# power-up hum rising in pitch, with crackles
				var f2 := 90.0 + 260.0 * t / dur
				ph += TAU * f2 / rate
				lp = lerpf(lp, noise, 0.6)
				var crk := 0.8 if randf() < 0.004 else 0.0
				s = (sin(ph) * 0.4 + sin(ph * 2.01) * 0.25 + sin(ph * 3.0) * 0.12) * minf(t / 0.2, 1.0) + lp * 0.12 + crk
			"ki_beam":
				ph += TAU * (70.0 + 10.0 * sin(TAU * 6.0 * t)) / rate
				lp = lerpf(lp, noise, 0.25)
				lp2 = lerpf(lp2, lp, 0.3)
				var env3 := minf(t / 0.03, 1.0) * exp(-maxf(t - 0.9, 0.0) * 4.0)
				s = tanh((sin(ph) * 0.8 + lp2 * 2.5 + noise * 0.15) * 1.5) * env3 * 0.85
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


## A perfect pass: gold trail in the air, then slow-mo, a chime and bonus rewards on the catch.
func perfect_trail(delta: float) -> void:
	if not perfect_pass or pass_state != "qb_air":
		return
	trail_t -= delta
	if trail_t <= 0.0:
		trail_t = 0.02
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		sm.radial_segments = 6
		sm.rings = 3
		spawn_fx(sm, fx_mat(Color(1.0, 0.8, 0.25), true), ball_node.position, Vector3.ZERO, 0.45, 0.0, -0.6)


func perfect_catch() -> void:
	if not perfect_pass:
		return
	perfect_pass = false
	Engine.time_scale = 0.3
	slowmo_t = 0.7
	flash_rect.color = Color(1.0, 0.85, 0.3, 0.5)
	play_sfx("chime", 0.0, -2.0)
	anime_banner(["DIME!", "PERFECT PASS!", "RIGHT ON THE NUMBERS!", "LASER!"].pick_random(), Color(1.0, 0.85, 0.2))
	var ups := add_xp(25)
	ult_add(20.0)
	crowd_hype = 1.0
	confetti(Vector3(pos.x, 2.2, pos.y), 30)
	popup(pos, "PERFECT  +25 XP", Color(1.0, 0.85, 0.3), 3.6)
	if ups > 0:
		anime_banner("LEVEL UP!", Color(1.0, 0.85, 0.2))
	update_hud()


# ================================================================== MUSIC

const THEME_PATH := "res://music/theme.ogg"
var music: AudioStreamPlayer




# ================================================================== STORY PART 2: suspension, bedroom, Goku

const BEDROOM_ORIGIN := Vector3(60, -700, 26)
var cs_bed_root: Node3D
var cs_phone: Node3D
var cs_dog: Dictionary = {}
var cs_dog_pos := Vector2.ZERO
var cs_dog_target := Vector2.ZERO
var cs_buzz := 0.0


## Goku: an orange shiba with a red collar. Local +X is forward.
func make_dog(parent: Node3D) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var fur := inked(Color(0.93, 0.55, 0.2), 0.8, 0.0, 0.012)
	var cream := inked(Color(0.98, 0.92, 0.8), 0.8, 0.0, 0.012)
	var dark := mat(Color(0.05, 0.04, 0.04), 0.3)
	var torso := add_mesh(body, capsule(0.2, 0.75), fur, Vector3(0, 0.5, 0))
	torso.rotation_degrees = Vector3(0, 0, 90)
	var chest := add_mesh(body, sphere(0.17), cream, Vector3(0.22, 0.45, 0))
	chest.scale = Vector3(1.0, 0.9, 1.1)
	var head := Node3D.new()
	head.position = Vector3(0.42, 0.78, 0)
	body.add_child(head)
	add_mesh(head, sphere(0.19), fur, Vector3.ZERO)
	add_mesh(head, box(0.2, 0.12, 0.16), cream, Vector3(0.18, -0.05, 0))
	add_mesh(head, sphere(0.04), dark, Vector3(0.29, -0.01, 0))
	for side in [-1.0, 1.0]:
		add_mesh(head, sphere(0.035), dark, Vector3(0.14, 0.06, 0.09 * side))
		var ear := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.07
		cm.height = 0.16
		cm.radial_segments = 4
		ear.mesh = cm
		ear.material_override = fur
		ear.position = Vector3(-0.02, 0.2, 0.1 * side)
		ear.rotation_degrees = Vector3(12.0 * side, 0, -8)
		head.add_child(ear)
	var collar := TorusMesh.new()
	collar.inner_radius = 0.13
	collar.outer_radius = 0.17
	var cmi := add_mesh(body, collar, mat(Color(0.85, 0.1, 0.1), 0.4), Vector3(0.36, 0.62, 0))
	cmi.rotation_degrees = Vector3(0, 0, 70)
	add_mesh(body, sphere(0.035), mat(Color(1.0, 0.8, 0.2), 0.2, 0.9), Vector3(0.43, 0.52, 0))
	var tail := Node3D.new()
	tail.position = Vector3(-0.42, 0.65, 0)
	body.add_child(tail)
	var tt := TorusMesh.new()
	tt.inner_radius = 0.05
	tt.outer_radius = 0.12
	var tmi := add_mesh(tail, tt, fur, Vector3(0, 0.08, 0))
	tmi.rotation_degrees = Vector3(90, 0, 0)
	var legs := []
	for lp in [Vector2(0.25, 0.12), Vector2(0.25, -0.12), Vector2(-0.25, 0.12), Vector2(-0.25, -0.12)]:
		var hip := Node3D.new()
		hip.position = Vector3(lp.x, 0.4, lp.y)
		body.add_child(hip)
		add_mesh(hip, cylinder(0.05, 0.38), fur, Vector3(0, -0.19, 0))
		add_mesh(hip, sphere(0.055), cream, Vector3(0.02, -0.37, 0))
		legs.append(hip)
	var tag := Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.text = "GOKU"
	tag.font_size = 40
	tag.pixel_size = 0.007
	tag.outline_size = 8
	tag.modulate = Color(1.0, 0.75, 0.35)
	tag.position = Vector3(0, 1.35, 0)
	root.add_child(tag)
	return {"root": root, "body": body, "head": head, "tail": tail, "legs": legs, "t": 0.0, "tag": tag}


func animate_dog(dog: Dictionary, p: Vector2, v: Vector2, delta: float, excited: bool = false) -> void:
	var root: Node3D = dog["root"]
	root.position = Vector3(p.x, 0.0, p.y)
	var spd := v.length()
	if spd > 0.3:
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-v.y, v.x), minf(1.0, delta * 10.0))
	var t: float = float(dog["t"]) + delta * (4.0 + spd * 2.2)
	dog["t"] = t
	var legs: Array = dog["legs"]
	var swing := clampf(spd / 4.0, 0.0, 1.0) * 0.7
	for i in legs.size():
		var ph := 0.0 if i == 0 or i == 3 else PI
		(legs[i] as Node3D).rotation.z = sin(t * 2.0 + ph) * swing
	var body: Node3D = dog["body"]
	var hop := absf(sin(t * 2.0)) * 0.06 * clampf(spd / 3.0, 0.0, 1.0)
	if excited:
		hop = absf(sin(Time.get_ticks_msec() * 0.012)) * 0.25
	body.position.y = hop
	var wag := 14.0 if excited else 9.0
	(dog["tail"] as Node3D).rotation.x = sin(Time.get_ticks_msec() * 0.001 * wag) * (0.7 if excited else 0.4)
	(dog["head"] as Node3D).rotation.z = sin(t * 0.7) * 0.06


func build_bedroom() -> void:
	cs_bed_root = Node3D.new()
	cs_bed_root.position = BEDROOM_ORIGIN
	add_child(cs_bed_root)
	var wallm := mat(Color(0.36, 0.42, 0.58), 0.9)
	var floorm := mat(Color(0.5, 0.36, 0.24), 0.8)
	add_mesh(cs_bed_root, box(9, 0.2, 8), floorm, Vector3(0, -0.1, 0))
	add_mesh(cs_bed_root, box(9, 0.2, 8), mat(Color(0.8, 0.8, 0.82), 0.9), Vector3(0, 3.4, 0))
	add_mesh(cs_bed_root, box(9, 3.4, 0.2), wallm, Vector3(0, 1.7, -4))
	add_mesh(cs_bed_root, box(9, 3.4, 0.2), wallm, Vector3(0, 1.7, 4))
	add_mesh(cs_bed_root, box(0.2, 3.4, 8), wallm, Vector3(-4.5, 1.7, 0))
	add_mesh(cs_bed_root, box(0.2, 3.4, 8), wallm, Vector3(4.5, 1.7, 0))
	# Window with a night sky
	add_mesh(cs_bed_root, box(2.2, 1.4, 0.05), fx_mat(Color(0.08, 0.1, 0.25)), Vector3(1.2, 2.0, -3.88))
	for sx in [0.4, 1.0, 1.9, 1.5, 0.7]:
		add_mesh(cs_bed_root, sphere(0.02), fx_mat(Color(1, 1, 0.9), true), Vector3(sx, 1.6 + fmod(sx * 7.0, 0.9), -3.84))
	add_mesh(cs_bed_root, box(2.3, 0.08, 0.15), mat(Color.WHITE, 0.6), Vector3(1.2, 1.28, -3.85))
	# Rug, bed, nightstand, desk, posters
	add_mesh(cs_bed_root, cylinder(1.4, 0.02), mat(Color(0.55, 0.15, 0.15), 0.9), Vector3(0.3, 0.01, 0.6))
	add_mesh(cs_bed_root, box(2.2, 0.5, 1.3), mat(Color(0.4, 0.28, 0.18), 0.7), Vector3(-2.9, 0.25, -2.4))
	add_mesh(cs_bed_root, box(2.1, 0.2, 1.25), mat(Color(0.15, 0.22, 0.45), 0.9), Vector3(-2.9, 0.6, -2.4))
	add_mesh(cs_bed_root, box(0.5, 0.15, 0.9), mat(Color.WHITE, 0.9), Vector3(-3.7, 0.75, -2.4))
	add_mesh(cs_bed_root, box(0.6, 0.6, 0.5), mat(Color(0.4, 0.28, 0.18), 0.7), Vector3(-1.4, 0.3, -3.4))
	add_mesh(cs_bed_root, box(1.6, 0.08, 0.8), mat(Color(0.4, 0.28, 0.18), 0.7), Vector3(3.3, 0.85, -1.5))
	var posters := [["IRONVALE\nTITANS", Color(0.2, 0.3, 0.7)], ["STATE\nCHAMPS", Color(0.7, 0.55, 0.1)], ["#12", Color(0.15, 0.15, 0.15)]]
	for i in posters.size():
		var px := -3.2 + i * 1.3
		add_mesh(cs_bed_root, box(0.9, 1.2, 0.03), mat(posters[i][1], 0.7), Vector3(px, 2.1, -3.87))
		var pl := Label3D.new()
		pl.text = posters[i][0]
		pl.font = head_font
		pl.font_size = 30
		pl.pixel_size = 0.005
		pl.outline_size = 0
		pl.shaded = true
		pl.position = Vector3(px, 2.1, -3.84)
		cs_bed_root.add_child(pl)
	# Phone on the nightstand
	cs_phone = Node3D.new()
	cs_phone.position = Vector3(-1.1, 0.62, -3.25)
	cs_bed_root.add_child(cs_phone)
	add_mesh(cs_phone, box(0.16, 0.02, 0.3), mat(Color(0.05, 0.05, 0.06), 0.3), Vector3.ZERO)
	add_mesh(cs_phone, box(0.14, 0.005, 0.27), fx_mat(Color(0.4, 0.8, 1.0), true), Vector3(0, 0.012, 0))
	# Lamp
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-1.4, 1.4, -3.2)
	lamp.omni_range = 7.0
	lamp.light_energy = 1.4
	lamp.light_color = Color(1.0, 0.8, 0.55)
	cs_bed_root.add_child(lamp)
	var fill := OmniLight3D.new()
	fill.position = Vector3(1.5, 2.8, 1.5)
	fill.omni_range = 9.0
	fill.light_energy = 0.6
	fill.light_color = Color(0.6, 0.7, 1.0)
	cs_bed_root.add_child(fill)
	add_actor("bedyou", make_hero(JOSH_NUM, cs_bed_root), Vector2(1.9, 0.4), PI * 0.5)
	build_trophy()
	cs_dog = make_dog(cs_bed_root)
	cs_dog_pos = Vector2(0.4, 0.9)
	cs_dog_target = cs_dog_pos
	(cs_dog["tag"] as Label3D).visible = false
	animate_dog(cs_dog, cs_dog_pos, Vector2.ZERO, 0.0)


## Steps 18+ of the opening cutscene.


# ================================================================== GOKU IN TOWN

var goku: Dictionary = {}
var goku_pos := Vector2(1.5, 11.5)
var goku_petted := false


func build_goku_town() -> void:
	goku = make_dog(town_root)
	animate_dog(goku, goku_pos, Vector2.ZERO, 0.0)


func update_goku(delta: float) -> void:
	if goku.is_empty():
		return
	# Trot after you, staying a step behind
	var to := town_pos - goku_pos
	var dist := to.length()
	var v := Vector2.ZERO
	if dist > 1.8:
		var spd := clampf((dist - 1.5) * 3.0, 0.0, 7.5)
		v = to.normalized() * spd
		goku_pos += v * delta
	animate_dog(goku, goku_pos, v, delta, goku.get("happy", 0.0) > 0.0)
	if v.length() < 0.2:
		var root: Node3D = goku["root"]
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-to.y, to.x), minf(1.0, delta * 4.0))
	goku["happy"] = maxf(float(goku.get("happy", 0.0)) - delta, 0.0)


func pet_goku() -> void:
	if goku.is_empty() or goku_pos.distance_to(town_pos) > 3.0:
		return
	goku["happy"] = 2.0
	play_sfx("bark", 0.08, -2.0)
	var at := Vector2(TOWN_ORIGIN.x, TOWN_ORIGIN.z) + goku_pos
	if not goku_petted:
		goku_petted = true
		prep_bonus += 0.03
		popup(at, "GOOD BOY!  +3% next game  ·  ♥ +15", Color(1.0, 0.6, 0.7), TOWN_ORIGIN.y + 1.8)
		add_bond("goku", 15)
		if not story_queue.is_empty():
			var go := func() -> void:
				if state == "town":
					start_story(story_queue.pop_front())
			get_tree().create_timer(1.4).timeout.connect(go)
	else:
		popup(at, ["♥", "*happy tail*", "Who's a good boy?"].pick_random(), Color(1.0, 0.6, 0.7), TOWN_ORIGIN.y + 1.8)


# ================================================================== TRAINING CAMP TUTORIAL

var tut_step := 0
var tut_start_x := 0.0
var tut_label: Label
const TUT_TEXT = DataStory.TUT_TEXT   # data/story.gd


func start_tutorial() -> void:
	energy += 1
	start_drill("tutorial")
	energy = MAX_ENERGY
	tut_step = 0
	paint_field(Color(0.5, 0.1, 0.1))
	endzone_label.text = "TRAINING CAMP"
	show_center("HEARTHFIELD TRAINING CAMP\n\nCoach Stone: \"Before you hit anybody, show me you remember the basics.\"\n\nQuick tutorial: run, spin and truck.\n\n[Enter] Start")


func tutorial_update() -> void:
	pos.y = clampf(pos.y, 3.0, FIELD_W - 3.0)
	pos.x = minf(pos.x, 100.0)
	if tut_label == null:
		tut_label = Label.new()
		tut_label.add_theme_font_size_override("font_size", 20)
		tut_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Wrap inside the gap between the stats panel (left) and the controls hint (right)
		tut_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tut_label.custom_minimum_size = Vector2(minf(560.0, get_viewport().get_visible_rect().size.x - 760.0), 0)
		tut_label.add_theme_stylebox_override("normal", flat_box(Color(0.02, 0.035, 0.07, 0.9), GOLD, 2, 10, 16))
		ui_layer.add_child(tut_label)
	if tut_step < TUT_TEXT.size():
		tut_label.text = "TUTORIAL  %d / %d\n%s" % [tut_step + 1, TUT_TEXT.size(), TUT_TEXT[tut_step]]
		tut_label.show()
		tut_label.reset_size()
		var vp := get_viewport().get_visible_rect().size
		tut_label.position = Vector2((vp.x - tut_label.size.x) * 0.5, 64.0)
	match tut_step:
		0:
			if play_time < 0.05:
				tut_start_x = pos.x
			if pos.x >= tut_start_x + 10.0:
				tut_advance("NICE WHEELS!")
		1:
			if spin_timer > 0.0:
				tut_advance("SMOOTH SPIN!")
		2:
			for d in defenders:
				var kb: Vector2 = d.get("kb", Vector2.ZERO)
				if kb.length() > 0.5 and not d.get("done", false):
					d["done"] = true
					d["stun"] = 9999.0
					dust(d["pos"], 10, 1.4)
					tut_advance("TRUCKED!")


func tut_advance(msg: String) -> void:
	tut_step += 1
	play_sfx("chime", 0.0, -6.0)
	popup(pos, msg, Color(0.5, 1.0, 0.6), 3.4)
	if tut_step == 2:
		if pos.x > 75.0:
			pos.x = 35.0
		var dm := make_def("DUMMY", Vector2(pos.x + 8.0, clampf(pos.y, 10.0, FIELD_W - 10.0)), 0.0, 5.0,
			Color(0.85, 0.5, 0.1), Color(0.3, 0.3, 0.3), -1)
		dm["tackle"] = 0.0
		dm["delay"] = 9999.0
		defenders.append(dm)
		((dm["fig"] as Dictionary)["root"] as Node3D).rotation.y = PI
	if tut_step >= TUT_TEXT.size():
		tut_label.hide()
		end_play("drill_done")


func finish_tutorial() -> void:
	if tut_label:
		tut_label.hide()
	state = "after_play"
	vel = Vector2.ZERO
	var ups := add_xp(50)
	var t := "TUTORIAL COMPLETE!  +50 XP\n\nRun: W A S D     Spin: 1     Truck: 2     Skills: 5 6 7     Ultimate: 9 (the meter fills during games)\n"
	if career_pos == "QB":
		t += "Throw: 1-4 (one key per receiver). A perfect throw glows gold.\n"
	t += "\nCoach Stone: \"Not bad. Now let's see you do it against a real defender.\""
	if ups > 0:
		t += "\nLEVEL UP!"
	center_body = t
	refresh_center()
	update_hud()


func tutorial_return() -> void:
	if tut_label:
		tut_label.hide()
	drill_kind = ""
	for c in figures_root.get_children():
		c.queue_free()
	defenders.clear()
	rb_fig = {}
	camp_played = false
	hub_sel = "stadium"
	hub_focus = "map"
	go_to_town()   # introduce the campus map; the Stadium starts training camp



# ================================================================== OPENING STORY v3 (mystery)
# 0-1 cards · 2-4 bedroom + trophy choice + smash · 5-7 flashback title game
# 8-16 locker room · 17-22 back in the bedroom, the phone call

var cs_trophy: Node3D
var cs_trophy_label: Label3D
var cs_choice := false
var cs_ball: MeshInstance3D
var cs_thrown := false
var cs_ball_t := 0.0
var cs_td_t := -1.0
var portrait_box: PanelContainer
var portrait_rect: TextureRect
var portrait_name: Label
var portrait_id := ""
var portrait_text := ""
var _dog_face: ImageTexture


const JOSH_NUM := 12   # matches the number printed on Josh's 3D model


func hero_num() -> int:
	return JOSH_NUM


func new_career() -> void:
	career_pos = "RB"
	start_intro()


func cs_base() -> Vector3:
	if cs_mode == "park":
		return PARK_ORIGIN
	if cs_i >= 5 and cs_i <= 7:
		return Vector3.ZERO
	if cs_i >= 8 and cs_i <= 16:
		return LOCKER_ORIGIN
	return BEDROOM_ORIGIN


func cs_next() -> void:
	if cs_mode == "park":
		park_next()
		return
	cs_i += 1
	cs_t = 0.0
	cs_follow = ""
	if cs_i > CS_LAST:
		end_intro()
		return
	match cs_i:
		0:
			set_music("town", -16.0, 2.0)
			build_bedroom()
			cs_cam(Vector3(3.6, 2.4, 2.8), Vector3(-0.6, 1.0, -2.2), true)
			cs_card("It's been a year already.....")
		1:
			cs_card("Didn't even get a chance to dream.")
		2:
			cs_clear_card()
			cs_move("bedyou", Vector2(-1.0, -2.7), 1.6)
			cs_cam(Vector3(2.4, 2.1, 1.6), Vector3(-1.2, 0.9, -2.8))
			cs_auto(2.6)
		3:
			cs_face("bedyou", Vector2(-1.55, -3.45))
			cs_cam(Vector3(-1.1, 1.05, -2.35), Vector3(-1.55, 0.78, -3.45))
			cs_choice = true
			cs_say("· · ·", "He picks up the trophy sitting beside his bed. The plaque still reads:\n\nALL-STATE QB          ALL-STATE RB\n\nWhich one was he?\n\n[1]  ALL-STATE QB  (Quarterback)          [2]  ALL-STATE RB  (Running Back)")
			dialog_label.text = dialog_label.text.replace("\n\n[Enter] ▸", "")
		4:
			# Smash it
			cs_choice = false
			var floor_spot := Vector3(-0.7, 0.06, -2.2)
			var tw := create_tween()
			tw.tween_property(cs_trophy, "position", Vector3(-1.2, 1.55, -2.9), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_interval(0.35)
			tw.tween_property(cs_trophy, "position", floor_spot, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(smash_trophy)
			cs_cam(Vector3(1.0, 1.6, -0.6), Vector3(-1.0, 0.6, -2.6))
			cs_say("JOSH", "...If only things went different.", "you")
		5:
			cs_card("ONE YEAR EARLIER\n\nIRONVALE TITANS  vs  BLACKROCK  ·  STATE CHAMPIONSHIP\n\nLast play of the game. 0:06 left.\nThe Titans are down by 3.")
			set_music("theme", -4.0, 1.2)
			setup_flashback()
		6:
			cs_clear_card()
			cs_overlay.color = Color(0.35, 0.22, 0.08, 0.12)
			cs_td_t = -1.0
			cs_thrown = false
			cs_wait = false
			cs_dur = 0.0
		7:
			crowd_hype = 1.0
			ribbon_flash = 5.0
			for b in score_boards:
				(b as Label3D).text = "IRONVALE  27\nBLACKROCK  24\nFINAL"
			for i in 4:
				get_tree().create_timer(0.2 + i * 0.4).timeout.connect(func(): firework(Vector3(randf_range(108, 125), randf_range(22, 30), randf_range(5, 48))))
			anime_banner("STATE CHAMPIONS!", Color(1.0, 0.85, 0.2))
			var star := "gqb" if career_pos == "QB" else "grb"
			if cs_actors.has(star):
				cs_actors[star]["fig"]["force"] = "jump"
			if career_pos == "QB":
				cs_say("ANNOUNCER", "HE LETS IT FLY... DOWNTOWN... CAUGHT!!! TOUCHDOWN IRONVALE! THE TITANS ARE STATE CHAMPIONS!", "announcer")
			else:
				cs_say("ANNOUNCER", "HE BREAKS ONE! HE BREAKS TWO! HE BREAKS THREE!!! TOUCHDOWN IRONVALE! THE TITANS ARE STATE CHAMPIONS!", "announcer")
		8:
			cs_card("Back in the locker room...", false)
			cs_auto(1.4)
			end_flashback_stadium()
			build_locker_room()
			for id in ["you", "tyler", "ox", "hammer"]:
				cs_actors[id]["fig"]["force"] = "jump"
			cs_actors["you"]["pos"] = Vector2(1.0, 0.2)
			cs_actors["you"]["target"] = Vector2(1.0, 0.2)
			cs_actors["tyler"]["pos"] = Vector2(2.6, 0.8)
			cs_actors["tyler"]["target"] = Vector2(2.6, 0.8)
			cs_actors["ox"]["target"] = Vector2(-0.6, 0.9)
			cs_actors["hammer"]["target"] = Vector2(0.4, 1.9)
			set_music("theme", -9.0, 1.0)
		9:
			cs_clear_card()
			cs_overlay.color = Color(0.35, 0.22, 0.08, 0.12)
			cs_cam(Vector3(-4.0, 2.6, 4.3), Vector3(1.0, 1.3, 0.0), true)
			confetti(LOCKER_ORIGIN + Vector3(1.0, 3.5, 0.6), 60)
			cs_say("THE TEAM", "CHAMPIONS! CHAMPIONS! CHAMPIONS!", "ox")
		10:
			cs_door.rotation.y = deg_to_rad(22.0)
			cs_cam(Vector3(1.4, 1.7, -2.0), Vector3(-0.1, 1.4, -4.6))
			cs_say("· · ·", "In all the noise, nobody noticed that locker #%d was hanging open a crack." % hero_num())
		11:
			fade_music(-24.0, 1.2)
			for id in ["you", "tyler", "ox", "hammer"]:
				(cs_actors[id]["fig"] as Dictionary).erase("force")
			cs_actors["coach"]["pos"] = Vector2(10.0, 1.8)
			cs_actors["official"]["pos"] = Vector2(11.0, 2.4)
			cs_move("coach", Vector2(5.0, 1.6), 3.0)
			cs_move("official", Vector2(0.5, -3.3), 3.0)
			for id in ["you", "tyler", "ox", "hammer"]:
				cs_face(id, Vector2(6, 1.8))
			cs_cam(Vector3(-1.5, 2.4, 3.8), Vector3(4.0, 1.4, 0.0))
			cs_say("LEAGUE OFFICIAL", "Hold the celebration. Random locker inspection. League rules.", "official")
		12:
			cs_face("official", Vector2(0.0, -6.0))
			var tw2 := create_tween()
			tw2.tween_property(cs_door, "rotation:y", deg_to_rad(105.0), 0.5)
			tw2.tween_callback(func(): cs_bag.visible = true)
			tw2.tween_property(cs_bag, "position", Vector3(0.3, 1.6, -3.9), 0.6)
			for id in ["you", "tyler", "ox", "hammer"]:
				cs_face(id, Vector2(0.0, -4.0))
			cs_cam(Vector3(1.6, 1.7, -1.6), Vector3(0.3, 1.4, -4.0))
			cs_say("LEAGUE OFFICIAL", "Locker #%d. A bag of banned performance pills. That's a suspension, son." % hero_num(), "official")
		13:
			flash_rect.color = Color(1, 1, 1, 0.5)
			cs_face("you", cs_actors["official"]["pos"])
			cs_cam(Vector3(2.2, 1.9, 2.2), Vector3(1.0, 1.5, 0.2))
			cs_say("JOSH", "That's NOT mine! I've never seen that bag in my life! Somebody put it there!", "you")
		14:
			cs_face("tyler", Vector2(5.0, 3.0))
			cs_cam(Vector3(3.6, 1.8, 2.6), Vector3(2.6, 1.6, 0.8))
			cs_say(FRIEND_NAME.to_upper(), "Whoa, whoa, back off! Josh would NEVER do that. I've known him since we were six years old. Somebody set him up!", "tyler")
		15:
			cs_cam(Vector3(2.4, 2.0, 3.6), Vector3(5.0, 1.5, 1.6))
			cs_say("COACH BRANNIGAN", "Then somebody did a real good job of it, Tyler. Rules are rules. The title's gone, Josh... and so are you. You're off the team.", "brannigan")
		16:
			cs_card("The league suspended him for one year.\nThe title was stripped from Ironvale.\nEvery college stopped calling.\n\nTyler was the only one who still believed him.\nHe even took over as Ironvale's starter, \"just to keep the spot warm for you, bro.\"\n\nAnd Josh never found out who put that bag in his locker.")
		17:
			cs_clear_card()
			set_music("town", -14.0, 2.0)
			cs_cam(Vector3(1.2, 1.9, 0.6), Vector3(-1.2, 0.7, -2.9), true)
			cs_buzz = 2.5
			play_sfx("buzz", 0.0, -2.0)
			cs_dog_target = Vector2(-0.6, -2.2)
			cs_say("· · ·", "*BZZZT  BZZZT*\n\nHis phone lights up. Unknown number.\nGoku barks at it like it owes him money.")
			get_tree().create_timer(0.5).timeout.connect(func(): play_sfx("bark", 0.05, -3.0))
			get_tree().create_timer(0.85).timeout.connect(func(): play_sfx("bark", 0.08, -3.0))
		18:
			cs_buzz = 0.0
			cs_say("COACH MARLA STONE  (on the phone)", "Is this #%d? Marla Stone. I coach the Hearthfield Legends. Iron League. That's the bottom of the ladder, kid. I won't pretend it isn't." % hero_num(), "coach")
		19:
			cs_say("JOSH", "Coach... every school in the country hung up on me. Why would you want me?", "you")
		20:
			cs_say("COACH MARLA STONE", "Because I watched the tape from that title game. Nobody plays like that on pills. Training camp starts Monday. You start at the bottom, and you earn every snap. Deal?", "coach")
		21:
			cs_face("bedyou", cs_dog_pos)
			cs_cam(Vector3(1.0, 1.4, 0.2), Vector3(-0.8, 1.0, -2.3))
			cs_say("JOSH", "...Deal. I'll be there, Coach.", "you")
		22:
			play_sfx("bark", 0.05, 0.0)
			get_tree().create_timer(0.3).timeout.connect(func(): play_sfx("bark", 0.1, 0.0))
			cs_dog["excited"] = true
			cs_say("GOKU", "WOOF! WOOF!\n\n(Goku is coming to Hearthfield too. Obviously.)", "goku")


## The player picks QB or RB at the trophy.
func cs_choose(p: String) -> void:
	start_career(p)
	state = "cutscene"
	hud_panel.visible = false
	set_controls("Enter: next     Esc: skip intro")
	if cs_trophy_label:
		cs_trophy_label.text = ("ALL-STATE QB" if p == "QB" else "ALL-STATE RB") + "\n#%d" % hero_num()
		cs_trophy_label.modulate = Color(1.0, 0.9, 0.4)
	play_sfx("chime", 0.0, -8.0)
	if cs_actors.has("bedyou"):
		for c in ((cs_actors["bedyou"]["fig"] as Dictionary)["body"] as Node3D).get_children():
			if c is Label3D:
				(c as Label3D).text = str(hero_num())
	cs_next()


func smash_trophy() -> void:
	play_sfx("shatter", 0.05, -1.0)
	cam_shake = 0.3
	var at := BEDROOM_ORIGIN + Vector3(-0.7, 0.2, -2.2)
	var bx := BoxMesh.new()
	bx.size = Vector3(0.07, 0.05, 0.04)
	for i in 26:
		var v := Vector3(randf_range(-2.5, 2.5), randf_range(1.5, 4.0), randf_range(-2.5, 2.5))
		spawn_fx(bx, fx_mat(Color(1.0, 0.8, 0.25)), at, v, randf_range(0.8, 1.4), 12.0, 0.0, 9.0)
	cs_trophy.visible = false
	# Broken pieces stay on the floor
	var gold_m := mat(Color(1.0, 0.78, 0.25), 0.25, 0.9)
	for i in 6:
		var piece := add_mesh(cs_bed_root, box(randf_range(0.06, 0.14), 0.05, randf_range(0.05, 0.1)), gold_m,
			Vector3(-0.7 + randf_range(-0.5, 0.5), 0.03, -2.2 + randf_range(-0.4, 0.4)))
		piece.rotation.y = randf() * TAU
	var base_piece := add_mesh(cs_bed_root, box(0.3, 0.1, 0.2), mat(Color(0.3, 0.18, 0.1), 0.6), Vector3(-0.6, 0.05, -2.1))
	base_piece.rotation.z = 0.4
	dust(Vector2(at.x, at.z), 6, 0.5, at.y - 0.2)


func build_trophy() -> void:
	cs_trophy = Node3D.new()
	cs_trophy.position = Vector3(-1.6, 0.6, -3.45)
	cs_bed_root.add_child(cs_trophy)
	var gold_m := mat(Color(1.0, 0.78, 0.25), 0.25, 0.9)
	add_mesh(cs_trophy, box(0.3, 0.12, 0.2), mat(Color(0.3, 0.18, 0.1), 0.6), Vector3(0, 0.06, 0))
	add_mesh(cs_trophy, cylinder(0.035, 0.22), gold_m, Vector3(0, 0.23, 0))
	add_mesh(cs_trophy, cylinder(0.1, 0.14), gold_m, Vector3(0, 0.4, 0))
	var ball := add_mesh(cs_trophy, sphere(0.06), gold_m, Vector3(0, 0.52, 0))
	ball.scale = Vector3(1.6, 1.0, 1.0)
	cs_trophy_label = Label3D.new()
	cs_trophy_label.text = "ALL-STATE QB\nALL-STATE RB"
	cs_trophy_label.font_size = 20
	cs_trophy_label.pixel_size = 0.0022
	cs_trophy_label.outline_size = 3
	cs_trophy_label.modulate = Color(0.95, 0.9, 0.75)
	cs_trophy_label.position = Vector3(0, 0.06, 0.104)
	cs_trophy.add_child(cs_trophy_label)


# ---------------------------------------------------------------- the flashback play

func setup_flashback() -> void:
	night_game = true
	game_weather = "clear"
	apply_atmosphere()
	world_env.adjustment_enabled = true
	world_env.adjustment_saturation = 0.45
	world_env.adjustment_contrast = 1.1
	paint_field(Color(0.15, 0.15, 0.18))
	endzone_label.text = "IRONVALE"
	for b in score_boards:
		(b as Label3D).text = "IRONVALE  21\nBLACKROCK  24\nQ4  0:06"
	figures_root.visible = false
	if cs_game_root:
		cs_game_root.queue_free()
	cs_game_root = Node3D.new()
	add_child(cs_game_root)
	var dark := Color(0.15, 0.15, 0.18)
	var red := Color(0.7, 0.1, 0.1)
	if career_pos == "QB":
		add_actor("gqb", make_hero(JOSH_NUM, cs_game_root), Vector2(74, 26), 0.0)
		add_actor("wr", make_figure(HOME_JERSEY, HOME_HELMET, 88, cs_game_root), Vector2(75, 40), 0.0)
		add_actor("cb", make_figure(dark, red, 24, cs_game_root), Vector2(79, 41.5), PI)
		add_actor("r1", make_figure(dark, red, 52, cs_game_root), Vector2(77.5, 24.5), PI)
		add_actor("r2", make_figure(dark, red, 97, cs_game_root), Vector2(77.5, 28.5), PI)
		add_actor("gty", make_figure(HOME_JERSEY, HOME_HELMET, 54, cs_game_root), Vector2(75.5, 27), 0.0)
		cs_ball = add_mesh(cs_game_root, sphere(0.16), inked(Color(0.5, 0.26, 0.12), 0.5, 0.0, 0.01), Vector3(74, 1.9, 26))
		cs_ball.scale = Vector3(1.6, 1.0, 1.0)
		cs_ball.visible = false
		cs_cam_pos = Vector3(66, 3.4, 27.5)
		cs_cam_look = Vector3(86, 1.2, 30)
	else:
		add_actor("grb", make_hero(JOSH_NUM, cs_game_root), Vector2(72, 26), 0.0)
		add_actor("d1", make_figure(dark, red, 52, cs_game_root), Vector2(85, 31), PI)
		add_actor("d2", make_figure(dark, red, 31, cs_game_root), Vector2(94, 20), PI)
		add_actor("d3", make_figure(dark, red, 9, cs_game_root), Vector2(103, 30.5), PI)
		add_actor("gty", make_figure(HOME_JERSEY, HOME_HELMET, 54, cs_game_root), Vector2(70, 33), 0.0)
		cs_cam_pos = Vector3(64.5, 3.6, 28.5)
		cs_cam_look = Vector3(78, 1.0, 26)
	cam.position = cs_cam_pos
	cam_look = cs_cam_look
	crowd_hype = 0.8


func end_flashback_stadium() -> void:
	restore_adjustments()
	atmosphere_off()
	set_town_lighting(false)
	if cs_game_root:
		for c in cs_game_root.get_children():
			c.queue_free()
	for id in ["gqb", "wr", "cb", "r1", "r2", "grb", "d1", "d2", "d3", "gty"]:
		cs_actors.erase(id)
	cs_ball = null


func flashback_process(delta: float) -> void:
	if career_pos == "QB":
		flashback_qb(delta)
	else:
		flashback_rb(delta)
	if cs_td_t >= 0.0 and cs_t - cs_td_t > 1.3:
		cs_td_t = -99.0
		cs_next()



func flashback_qb(delta: float) -> void:
	var qb: Dictionary = cs_actors["gqb"]
	var wr: Dictionary = cs_actors["wr"]
	if cs_t < 0.05:
		cs_move("gqb", Vector2(69, 26), 4.0)
		cs_move("wr", Vector2(112, 38.5), 9.6)
		cs_move("cb", Vector2(110.5, 40.0), 9.0)
		cs_move("r1", Vector2(72, 25.2), 3.6)
		cs_move("r2", Vector2(72.5, 27.6), 3.4)
		cs_move("gty", Vector2(73.5, 27.5), 2.0)
	var qp: Vector2 = qb["pos"]
	if not cs_thrown:
		cs_cam_pos = Vector3(qp.x - 6.5, 3.2, qp.y - 2.5)
		cs_cam_look = Vector3(qp.x + 12.0, 1.4, qp.y + 5.0)
		if cs_t > 1.7:
			cs_thrown = true
			cs_ball_t = 0.0
			cs_ball.visible = true
			qb["fig"]["force"] = "ready"
			play_sfx("spiral", 0.0, -3.0)
			popup(qp + Vector2(0, -1.0), "LET IT FLY!", Color(1.0, 0.85, 0.2), 3.4)
			Engine.time_scale = 0.5
			slowmo_t = 0.4
	elif cs_ball.visible:
		cs_ball_t += delta
		var k := minf(cs_ball_t / 1.9, 1.0)
		var from := Vector3(69.4, 2.0, 26.0)
		var to := Vector3(112.0, 1.6, 38.5)
		var bp := from.lerp(to, k)
		bp.y += sin(k * PI) * 13.0
		cs_ball.position = bp
		cs_ball.rotation.x += delta * 25.0
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		spawn_fx(sm, fx_mat(Color(1.0, 0.8, 0.25), true), bp, Vector3.ZERO, 0.5, 0.0, -0.6)
		cs_cam_pos = bp + Vector3(-9.0, 2.5, -4.0)
		cs_cam_look = bp + Vector3(4.0, -1.0, 2.0)
		if k >= 1.0:
			cs_ball.visible = false
			play_sfx("catch", 0.0, 0.0)
			play_sfx("roar", 0.05, -3.0)
			popup(wr["pos"], "CAUGHT!", Color(0.5, 1.0, 0.6), 3.6)
			confetti(Vector3(112, 2.0, 38.5), 120)
			wr["fig"]["force"] = "jump"
			cs_td_t = cs_t
			Engine.time_scale = 0.35
			slowmo_t = 1.0
	else:
		var wp: Vector2 = wr["pos"]
		cs_cam_pos = Vector3(wp.x - 6.0, 2.6, wp.y - 5.0)
		cs_cam_look = Vector3(wp.x, 1.3, wp.y)


func cutscene_process(delta: float) -> void:
	cs_t += delta
	for id in cs_actors:
		var a: Dictionary = cs_actors[id]
		var p: Vector2 = a["pos"]
		var tg: Vector2 = a["target"]
		var np := p.move_toward(tg, float(a["spd"]) * delta)
		var v := (np - p) / maxf(delta, 0.0001)
		a["pos"] = np
		var fig: Dictionary = a["fig"]
		if not is_instance_valid(fig["root"]):
			continue
		animate_fig(fig, np, v, a.get("down", false), delta)
		if v.length() < 0.3:
			var root: Node3D = fig["root"]
			root.rotation.y = lerp_angle(root.rotation.y, float(a["face"]), minf(1.0, delta * 6.0))
		else:
			a["face"] = atan2(-v.y, v.x)
	if cs_mode == "park":
		park_process(delta)
	elif cs_i == 6:
		flashback_process(delta)
	story_process(delta)
	if not cs_wait and cs_dur > 0.0 and cs_t >= cs_dur:
		cs_dur = 0.0
		cs_next()


func cutscene_input(k: int) -> void:
	if cs_mode == "park":
		if k == KEY_ESCAPE:
			finish_park()
		elif k == KEY_ENTER or k == KEY_SPACE or k == KEY_E:
			park_next()
		return
	if cs_choice:
		if k == KEY_1:
			cs_choose("QB")
		elif k == KEY_2:
			cs_choose("RB")
		return
	if k == KEY_ESCAPE:
		if cs_i < 3:
			# Can't skip the choice: jump straight to the trophy
			cs_i = 2
			cs_actors["bedyou"]["pos"] = Vector2(-1.0, -2.7)
			cs_actors["bedyou"]["target"] = Vector2(-1.0, -2.7)
			cs_clear_card()
			cs_next()
		else:
			finish_intro()
	elif k == KEY_ENTER or k == KEY_SPACE or k == KEY_E:
		if cs_i == 6:
			return   # let the play finish
		if cs_i > CS_LAST:
			finish_intro()
		else:
			cs_next()


func story_process(delta: float) -> void:
	if cs_dog.is_empty() or not is_instance_valid(cs_dog["root"]):
		return
	var np := cs_dog_pos.move_toward(cs_dog_target, 3.0 * delta)
	var v := (np - cs_dog_pos) / maxf(delta, 0.0001)
	cs_dog_pos = np
	animate_dog(cs_dog, np, v, delta, cs_dog.get("excited", false) or cs_buzz > 0.0)
	if cs_buzz > 0.0:
		cs_buzz -= delta
		cs_phone.position.x = -1.1 + sin(Time.get_ticks_msec() * 0.09) * 0.012
		cs_phone.rotation.y = sin(Time.get_ticks_msec() * 0.07) * 0.08
	if v.length() < 0.2 and cs_actors.has("bedyou"):
		var root: Node3D = cs_dog["root"]
		var to: Vector2 = (cs_actors["bedyou"]["pos"] as Vector2) - np
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-to.y, to.x), minf(1.0, delta * 5.0))


# ---------------------------------------------------------------- talking portraits

func dog_face_tex() -> ImageTexture:
	if _dog_face:
		return _dog_face
	var S := 64
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		img.fill_rect(Rect2i(0, y, S, 1), Color(0.14, 0.24, 0.48).lerp(Color(0.04, 0.07, 0.16), float(y) / S))
	var fur := Color(0.93, 0.55, 0.2)
	var cream := Color(0.98, 0.92, 0.8)
	for y in S:
		for x in S:
			var p := Vector2(x, y)
			# ears
			for ex in [14.0, 50.0]:
				var ep := p - Vector2(ex, 14)
				if ep.y > -10 and ep.y < 8 and absf(ep.x) < (ep.y + 10) * 0.55:
					img.set_pixel(x, y, fur)
			if p.distance_to(Vector2(32, 36)) < 22:
				img.set_pixel(x, y, fur)
			if p.distance_to(Vector2(32, 46)) < 11 or (absf(x - 32) < 6 and y > 30 and y < 44):
				img.set_pixel(x, y, cream)
	for ex in [23, 41]:
		img.fill_rect(Rect2i(ex - 2, 31, 4, 5), Color(0.05, 0.04, 0.04))
		img.set_pixel(ex - 1, 32, Color.WHITE)
	img.fill_rect(Rect2i(29, 41, 6, 4), Color(0.05, 0.04, 0.04))
	img.fill_rect(Rect2i(31, 48, 2, 3), Color(0.85, 0.35, 0.4))
	img.fill_rect(Rect2i(14, 57, 36, 4), Color(0.85, 0.1, 0.1))
	_dog_face = ImageTexture.create_from_image(img)
	return _dog_face


func set_portrait(id: String, who: String = "") -> void:
	portrait_id = id
	portrait_text = dialog_label.text
	if portrait_box == null:
		portrait_box = PanelContainer.new()
		portrait_box.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.05, 0.1, 0.95), GOLD, 2, 8, 6))
		var v := VBoxContainer.new()
		portrait_box.add_child(v)
		portrait_rect = TextureRect.new()
		portrait_rect.custom_minimum_size = Vector2(128, 128)
		portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		v.add_child(portrait_rect)
		portrait_name = Label.new()
		portrait_name.add_theme_font_override("font", head_font)
		portrait_name.add_theme_font_size_override("font_size", 14)
		portrait_name.add_theme_color_override("font_color", GOLD_TXT)
		portrait_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(portrait_name)
		ui_layer.add_child(portrait_box)
	if id != "":
		portrait_rect.texture = dog_face_tex() if id == "goku" else face_tex(id)
		portrait_name.text = who


func update_portrait() -> void:
	if portrait_box == null:
		return
	var vis := portrait_id != "" and dialog_label.visible and dialog_label.text == portrait_text
	portrait_box.visible = vis
	if vis:
		portrait_box.reset_size()
		var x := dialog_label.position.x - portrait_box.size.x - 10.0
		if x < 6.0:
			dialog_label.position.x += 6.0 - x
			x = 6.0
		portrait_box.position = Vector2(x, dialog_label.position.y + dialog_label.size.y - portrait_box.size.y)


# ---------------------------------------------------------------- music: theme + town

var music_town: AudioStreamPlayer
var music_cur := ""
var music_tweens := {}


func load_ogg(path: String) -> AudioStream:
	var st: AudioStream = null
	if ResourceLoader.exists(path):
		st = load(path)
	elif FileAccess.file_exists(path):
		st = AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(path))
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	return st


func music_player(track: String) -> AudioStreamPlayer:
	return music_town if track == "town" else music


func fade_track(track: String, to_db: float, secs: float) -> void:
	var p := music_player(track)
	if p == null or p.stream == null:
		return
	if music_tweens.has(track) and is_instance_valid(music_tweens[track]):
		(music_tweens[track] as Tween).kill()
	if not p.playing and to_db > -40.0:
		p.volume_db = -40.0
		p.play()
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(p, "volume_db", to_db, secs)
	if to_db <= -40.0:
		tw.tween_callback(p.stop)
	music_tweens[track] = tw


func set_music(track: String, to_db: float, secs: float = 1.5) -> void:
	for other in ["theme", "town"]:
		if other != track:
			var op := music_player(other)
			if op and op.playing:
				fade_track(other, -60.0, secs)
	fade_track(track, to_db, secs)
	music_cur = track


func start_music() -> void:
	music = AudioStreamPlayer.new()
	music.bus = "Music"
	add_child(music)
	music.stream = load_ogg(THEME_PATH)
	music_town = AudioStreamPlayer.new()
	music_town.bus = "Music"
	add_child(music_town)
	music_town.stream = load_ogg("res://music/town.ogg")
	set_music("theme", -5.0, 2.0)


func fade_music(to_db: float, secs: float) -> void:
	if music_cur != "":
		fade_track(music_cur, to_db, secs)



# ================================================================== STORY v4: Josh's portrait, the real rival, coach reviews, the reporter

const RIVAL_NAME := "Damon Cross"
var _hero_face: ImageTexture
var review_shown := false
var interview_done := false
var interview_q := 0
var interview_lines: Array = []


## Josh's portrait, drawn to match the hero model: dark spiky hair, blue eyes, navy jersey with orange trim.
func hero_face_tex() -> ImageTexture:
	if _hero_face:
		return _hero_face
	var S := 64
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		img.fill_rect(Rect2i(0, y, S, 1), Color(0.95, 0.62, 0.2).lerp(Color(0.55, 0.16, 0.08), float(y) / S))
	var skin := Color(0.87, 0.62, 0.46)
	var skin_sh := Color(0.74, 0.5, 0.36)
	var hair := Color(0.1, 0.09, 0.14)
	var hair_hi := Color(0.24, 0.22, 0.34)
	var jersey := Color(0.1, 0.2, 0.5)
	var trim := Color(0.98, 0.45, 0.12)
	for y in S:
		for x in S:
			var p := Vector2(x, y)
			# shoulders + jersey
			if y > 50 and absf(x - 32) < 26 - (y - 50) * -0.6:
				img.set_pixel(x, y, jersey)
			if y > 50 and absf(x - 32) < 7 and y < 56:
				img.set_pixel(x, y, trim)
			# neck
			if y > 42 and y <= 52 and absf(x - 32) < 6:
				img.set_pixel(x, y, skin_sh)
			# face (soft anime oval, narrower at the chin)
			var fy := (y - 31.0) / 15.0
			var half := 13.0 * sqrt(maxf(0.0, 1.0 - fy * fy)) * (1.0 if fy < 0.2 else 1.0 - (fy - 0.2) * 0.55)
			if absf(x - 32) < half and y > 16 and y < 47:
				img.set_pixel(x, y, skin)
			# spiky hair: a cap plus spikes along the top
			var top := 20.0 + 3.0 * absf(sin((x - 32) * 0.45)) - 4.0 * exp(-pow((x - 30) / 9.0, 2))
			if y < top and p.distance_to(Vector2(32, 26)) < 19:
				img.set_pixel(x, y, hair_hi if (x + y) % 7 == 0 else hair)
			# side hair
			if y >= 18 and y < 30 and (absf(x - 32) >= 12 and absf(x - 32) < 15):
				img.set_pixel(x, y, hair)
			# spikes sticking up
			for sx in [20, 27, 34, 41]:
				if absf(x - sx) < 4 and y >= 4 + absf(x - sx) * 2.5 + (sx % 3) and y < 16:
					img.set_pixel(x, y, hair)
	# bangs
	for b in [[24, 20, 26], [30, 20, 27], [37, 20, 25]]:
		for y in range(b[1], b[2]):
			img.fill_rect(Rect2i(b[0], y, 4 - (y - b[1]) / 2, 1), hair)
	# eyes: big anime eyes, blue iris, shine
	for ex in [26, 38]:
		img.fill_rect(Rect2i(ex - 3, 29, 7, 6), Color(0.98, 0.96, 0.92))
		img.fill_rect(Rect2i(ex - 2, 29, 5, 6), Color(0.22, 0.45, 0.68))
		img.fill_rect(Rect2i(ex - 1, 31, 3, 3), Color(0.06, 0.08, 0.14))
		img.set_pixel(ex - 1, 30, Color.WHITE)
		img.set_pixel(ex, 30, Color.WHITE)
		img.fill_rect(Rect2i(ex - 4, 28, 9, 1), hair)
		# determined eyebrows
		img.fill_rect(Rect2i(ex - 4, 25 + (1 if ex < 32 else 0), 9, 2), hair)
	img.fill_rect(Rect2i(31, 35, 2, 3), skin_sh)
	img.fill_rect(Rect2i(29, 40, 7, 1), Color(0.55, 0.25, 0.22))
	_hero_face = ImageTexture.create_from_image(img)
	return _hero_face


# ---------------------------------------------------------------- the rival: Damon Cross, Blackrock

func make_rival() -> void:
	rival = {"name": RIVAL_NAME, "short": "Cross", "role": "LB", "num": 52}
	rival_w = 0
	rival_l = 0


func rival_line() -> String:
	if rival_w == 0 and rival_l == 0:
		return ["\"Josh. Long time. Funny how that bag showed up right after you beat us, huh?\"",
			"\"Blackrock never forgot that title game. Neither did I. Welcome to the bottom, champ.\"",
			"\"Iron League? Man, they really let anybody play here.\""].pick_random()
	if rival_w > rival_l:
		return ["\"Enjoy it. One lucky game doesn't make you clean.\"", "\"You think you're on your way back? Nobody's ever coming back for you.\"",
			"\"Keep looking over your shoulder, Josh.\""].pick_random()
	return ["\"%d-%d. Same as it ever was.\"" % [rival_l, rival_w], "\"Bring your whole town. Won't matter.\"",
		"\"You should've stayed suspended.\""].pick_random()


# ---------------------------------------------------------------- the flashback: truck, juke, spin, score

func flashback_rb(delta: float) -> void:
	var rb: Dictionary = cs_actors["grb"]
	if cs_t < 0.05:
		cs_move("grb", Vector2(113.5, 26.0), 8.8)
		cs_move("d1", Vector2(86.0, 26.2), 4.0)
		cs_move("d2", Vector2(95.0, 26.0), 3.5)
		cs_move("d3", Vector2(104.0, 28.5), 3.5)
		cs_move("gty", Vector2(96, 33), 7.0)
	var rp: Vector2 = rb["pos"]
	var root: Node3D = (rb["fig"] as Dictionary)["root"]
	# 1) TRUCK the first man
	var d1: Dictionary = cs_actors["d1"]
	if not d1.has("hit") and (d1["pos"] as Vector2).distance_to(rp) < 1.7:
		d1["hit"] = true
		d1["down"] = true
		d1["target"] = (d1["pos"] as Vector2) + Vector2(5.5, 2.0)
		d1["spd"] = 11.0
		popup(rp + Vector2(0, -1.2), "TRUCKED!", Color(1.0, 0.5, 0.25), 3.4)
		play_sfx("smack", 0.05, -1.0)
		play_sfx("roar", 0.1, -14.0)
		dust(rp, 12, 1.4)
		cam_shake = 0.35
		flash_rect.color = Color(1.0, 0.95, 0.85, 0.45)
		Engine.time_scale = 0.3
		slowmo_t = 0.5
	# 2) JUKE the second
	var d2: Dictionary = cs_actors["d2"]
	if not d2.has("hit") and (d2["pos"] as Vector2).distance_to(rp) < 3.2:
		d2["hit"] = true
		rb["juke_t"] = cs_t
		cs_move("grb", rp + Vector2(3.5, 3.6), 11.0)
		d2["target"] = (d2["pos"] as Vector2) + Vector2(1.6, -1.4)
		d2["spd"] = 7.0
		d2["dive_t"] = cs_t + 0.2
		popup(rp + Vector2(0, -1.2), "JUKED!", Color(1, 1, 0.3), 3.4)
		play_sfx("whoosh", 0.05, -2.0)
		dust(rp, 6, 0.9)
		Engine.time_scale = 0.35
		slowmo_t = 0.45
	if d2.has("dive_t") and cs_t > float(d2["dive_t"]):
		d2["down"] = true
	if rb.has("juke_t") and cs_t - float(rb["juke_t"]) > 0.38 and not rb.has("juke_done"):
		rb["juke_done"] = true
		cs_move("grb", Vector2(113.5, 29.0), 8.8)
	# 3) SPIN out of the third
	var d3: Dictionary = cs_actors["d3"]
	if not d3.has("hit") and (d3["pos"] as Vector2).distance_to(rp) < 1.9:
		d3["hit"] = true
		rb["spin_t"] = cs_t
		rb["spin_base"] = root.rotation.y
		d3["target"] = (d3["pos"] as Vector2) + Vector2(1.0, -3.0)
		d3["spd"] = 6.0
		d3["down"] = true
		popup(rp + Vector2(0, -1.2), "SPIN MOVE!", Color(0.5, 1, 1), 3.4)
		play_sfx("whoosh", 0.1, -2.0)
		Engine.time_scale = 0.35
		slowmo_t = 0.5
	if rb.has("spin_t"):
		var k := (cs_t - float(rb["spin_t"])) / 0.42
		if k < 1.0:
			root.rotation.y = float(rb["spin_base"]) - k * TAU
	cs_cam_pos = Vector3(rp.x - 7.5, 3.4, rp.y + 2.8)
	cs_cam_look = Vector3(rp.x + 6.0, 1.0, rp.y)
	if rp.x > 110.0 and cs_td_t < 0.0 and cs_td_t > -50.0:
		cs_td_t = cs_t
		Engine.time_scale = 0.35
		slowmo_t = 1.0
		play_sfx("roar", 0.05, -3.0)
		confetti(Vector3(rp.x, 2.0, rp.y), 120)


# ---------------------------------------------------------------- coach's post-game review

func coach_review() -> String:
	if in_camp:
		return "Not bad for a guy who hasn't touched a football in a year. You've still got the feet. Now go meet your teammates. They've heard the stories, so let them see who you really are."
	var won := home_score > away_score
	var margin := home_score - away_score
	var yd := game_yards
	var td := game_tds
	var obj := game_objectives
	var ints := int((game_stats.get("you", {}) as Dictionary).get("pass_int", 0))
	var score := (3 if won else 0) + mini(yd / 40, 4) + td * 2 + obj - ints * 2
	var grade := "F"
	if score >= 12:
		grade = "A+"
	elif score >= 9:
		grade = "A"
	elif score >= 7:
		grade = "B"
	elif score >= 5:
		grade = "C"
	elif score >= 3:
		grade = "D"
	var what := "%d yards and %d touchdown%s" % [yd, td, "" if td == 1 else "s"]
	var t := "GAME GRADE:  %s\n\n" % grade
	match grade:
		"A+":
			t += "\"%s. Kid, that was a statement. The whole league is going to be talking about you tomorrow.\"" % what
		"A":
			t += "\"%s. That's what I brought you here for. Keep this up and nobody will care about last year.\"" % what
		"B":
			t += "\"%s. Solid. Some good, some sloppy. Clean up the little things in practice.\"" % what
		"C":
			t += "\"%s. You looked like you were thinking instead of playing. Trust your feet.\"" % what
		"D":
			t += "\"%s. That's not you. I've seen the tape, I know what you can do. Get to the Training Hall.\"" % what
		_:
			t += "\"Rough one. %s. Shake it off, but I need more than that if we're going anywhere.\"" % what
	if ints > 0:
		t += "\n\"And %d pick%s. Protect the football.\"" % [ints, "" if ints == 1 else "s"]
	if won and margin <= 3:
		t += "\n\"Close one. We'll take it.\""
	elif not won and margin >= -3:
		t += "\n\"We were one play away. Remember that feeling.\""
	t += playcall_review_line()
	return t


func show_review() -> void:
	review_shown = true
	state = "review"
	center.hide()
	cs_say("COACH MARLA STONE  ·  post-game review", coach_review(), "coach")


func review_done() -> void:
	dialog_label.hide()
	if not in_camp and not interview_done:
		start_interview()
		return
	end_review()


func end_review() -> void:
	dialog_label.hide()
	press_hide()
	if games_played >= 3 and not park_done and not in_camp:
		start_park()
		return
	state = "game_over"
	advance()


# ---------------------------------------------------------------- the reporter (after the first game)

const INTERVIEW = DataStory.INTERVIEW   # data/story.gd


func start_interview() -> void:
	interview_done = true
	interview_q = 0
	interview_lines = []
	state = "interview"
	flash_rect.color = Color(1, 1, 1, 0.6)
	play_sfx("catch", 0.3, -12.0)
	show_interview_q()


func show_interview_q() -> void:
	var q: Dictionary = INTERVIEW[interview_q]
	press_show("", String(q["q"]), q["a"])


func interview_answer(i: int) -> void:
	var a: Array = (INTERVIEW[interview_q]["a"] as Array)[i]
	flash_rect.color = Color(1, 1, 1, 0.45)
	play_sfx("catch", 0.3, -14.0)
	match String(a[1]):
		"morale":
			prep_bonus += 0.05
		"morale_s":
			prep_bonus += 0.03
		"ult":
			ult = maxf(ult, 50.0)
		"vow":
			add_xp(50)
	interview_lines.append(String(a[2]))
	if String(a[1]) == "leave":
		interview_q = INTERVIEW.size()
	else:
		interview_q += 1
	if interview_q >= INTERVIEW.size():
		gold += 100
		update_hud()
		state = "review"
		press_show(String(interview_lines[-1]), "That's a wrap. The Herald runs the story Sunday.\n[color=#8a5200]+100 gold appearance fee[/color]", [])
		interview_q = 99
	else:
		var q: Dictionary = INTERVIEW[interview_q]
		press_show(String(a[2]), String(q["q"]), q["a"])


func review_input(k: int) -> bool:
	match state:
		"game_over":
			if (k == KEY_ENTER or k == KEY_SPACE) and not review_shown:
				if level > level_at_kickoff and not levelup_seen:
					show_levelup()
				else:
					show_review()
				return true
		"replay":
			if k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER:
				end_replay()
			return true
		"story":
			if k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER or k == KEY_E:
				story_next()
			return true
		"levelup":
			if k == KEY_ENTER or k == KEY_SPACE:
				levelup_seen = true
				close_levelup()
				show_review()
			return true
		"review":
			if k == KEY_ENTER or k == KEY_SPACE or k == KEY_E:
				if interview_q == 99:
					interview_q = 0
					end_review()
				else:
					review_done()
			return true
		"interview":
			if k >= KEY_1 and k <= KEY_3:
				interview_answer(k - KEY_1)
			return true
	return false



# ================================================================== PLAY CALLING + DEFENSIVE LOOKS

const RB_PLAYS = DataPlaybook.RB_PLAYS   # data/playbook.gd
const QB_PLAYS = DataPlaybook.QB_PLAYS   # data/playbook.gd
const RB_LOOKS = DataPlaybook.RB_LOOKS   # data/playbook.gd
const QB_LOOKS = DataPlaybook.QB_LOOKS   # data/playbook.gd
var cur_look := ""
var play_call := ""
var last_intro := ""
var draw_wait := 0.0
var screen_t := -1.0
var calls_good := 0
var calls_bad := 0
var calls_total := 0


func play_list() -> Array:
	return QB_PLAYS if career_pos == "QB" else RB_PLAYS


func looks() -> Dictionary:
	return QB_LOOKS if career_pos == "QB" else RB_LOOKS


func playcall_active() -> bool:
	return not in_camp and drill_kind == "" and not cur.get("pass", false) and not cur.get("drill", false)


## Pick a defensive look for this snap and line the defense up to show it.
func apply_look() -> void:
	cur_look = ""
	play_call = ""
	draw_wait = 0.0
	screen_t = -1.0
	if not playcall_active():
		return
	var opts: Array = looks().keys()
	# Better defenses mix it up more; early on it's mostly base
	if career_pos == "RB" and randf() < maxf(0.35 - league_idx * 0.1, 0.1):
		cur_look = "BASE 3-1"
	else:
		cur_look = opts.pick_random()
	var mid := FIELD_W * 0.5
	var lbs := defenders.filter(func(x): return x["role"] == "LB")
	var safs := defenders.filter(func(x): return x["role"] == "S")
	var cbs := defenders.filter(func(x): return x["role"] == "CB")
	match cur_look:
		"STACKED BOX":
			for i in safs.size():
				safs[i]["pos"] = Vector2(los + 5.5, mid + (-3.0 if i == 0 else 3.0))
		"BLITZ":
			for lb in lbs:
				lb["pos"] = Vector2(los + 2.2, (lb["pos"] as Vector2).y)
				lb["delay"] = 0.0
				lb["spd"] = float(lb["spd"]) * 1.1
				if career_pos == "QB":
					lb.erase("cover")
		"LIGHT BOX":
			if not lbs.is_empty():
				lbs[0]["pos"] = Vector2(los + 7.0, mid + 9.0)
			for s in safs:
				s["pos"] = Vector2(los + 17.0, (s["pos"] as Vector2).y)
		"SPY":
			if not lbs.is_empty():
				lbs[lbs.size() - 1]["spy"] = true
				lbs[lbs.size() - 1]["pos"] = Vector2(los + 6.0, mid)
		"ZONE":
			for dd in cbs + safs + lbs:
				if dd.has("cover"):
					dd.erase("cover")
					var p: Vector2 = dd["pos"]
					dd["zone"] = Vector2(p.x + (6.0 if dd["role"] == "CB" else 3.0), p.y * 0.85 + mid * 0.15)
		"PREVENT":
			for s in safs:
				s["pos"] = Vector2(los + 22.0, (s["pos"] as Vector2).y)
				s["cushion"] = 9.0
			for c in cbs:
				c["cushion"] = 4.5
				c["pos"] = (c["pos"] as Vector2) + Vector2(3.0, 0.0)
	sync_figures(0.0)


var pc_panel: PanelContainer
var pc_label: RichTextLabel


func playcall_block() -> String:
	if cur_look == "":
		return ""
	var lk: Dictionary = looks()[cur_look]
	var t := "[center][color=#ff8a70][b]DEFENSE: %s[/b][/color]   %s\n" % [cur_look, lk["tell"]]
	var pl := play_list()
	var parts := []
	var sel_desc := ""
	for i in pl.size():
		var p: Dictionary = pl[i]
		if play_call == p["id"]:
			parts.append("[bgcolor=#5a4310][color=#ffd84a][b] [%d] %s [/b][/color][/bgcolor]" % [i + 1, p["id"]])
			sel_desc = p["desc"]
		else:
			parts.append("[color=#dde4f2][%d] %s[/color]" % [i + 1, p["id"]])
	t += "[b]CALL A PLAY:[/b]   " + "     ".join(PackedStringArray(parts))
	if sel_desc != "":
		t += "\n[color=#ffd84a]%s: %s[/color]" % [play_call, sel_desc]
	else:
		t += "\n[color=#9aa4b8]No call = the coach picks one for you[/color]"
	if season == 1 and week < 3 and not (lk["good"] as Array).is_empty():
		t += "\n[color=#7fe0a0]Coach's tip: vs %s, try %s.[/color]" % [cur_look, " or ".join(PackedStringArray(lk["good"]))]
	return t + "[/center]"


func update_playcall_ui() -> void:
	if pc_panel == null:
		pc_panel = PanelContainer.new()
		pc_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.07, 0.92), GOLD, 2, 10, 12))
		pc_label = RichTextLabel.new()
		pc_label.bbcode_enabled = true
		pc_label.fit_content = true
		pc_label.scroll_active = false
		pc_label.custom_minimum_size = Vector2(980, 0)
		pc_label.add_theme_font_size_override("normal_font_size", 17)
		pc_label.add_theme_font_size_override("bold_font_size", 17)
		pc_panel.add_child(pc_label)
		ui_layer.add_child(pc_panel)
	var vis := false   # replaced by the playbook cards
	pc_panel.visible = vis
	if vis:
		var txt := playcall_block()
		if pc_label.text != txt:
			pc_label.text = txt
		pc_panel.reset_size()
		var vp := get_viewport().get_visible_rect().size
		pc_panel.position = Vector2((vp.x - pc_panel.size.x) * 0.5, vp.y - pc_panel.size.y - 14.0)


func choose_play(i: int) -> void:
	var book := playbook()
	if i >= book.size() or cur_look == "":
		return
	play_card = book[i]
	play_call = String(play_card["call"])
	play_sfx("catch", 0.2, -14.0)


## At the snap: run the called play and see whether it beats the look.
func on_snap() -> void:
	if cur_look == "":
		return
	if play_call == "":
		play_card = playbook().pick_random()
		play_call = String(play_card["call"])
		popup(pos, "Coach calls: %s" % play_card["name"], Color(0.8, 0.85, 1.0), 3.3)
	else:
		popup(pos, String(play_card.get("name", play_call)), Color(1.0, 0.85, 0.3), 3.3)
	var lk: Dictionary = looks()[cur_look]
	calls_total += 1
	if play_call in (lk["good"] as Array):
		calls_good += 1
		anime_banner("GOOD CALL!", Color(0.5, 1.0, 0.6))
		add_xp(10)
		for d in defenders:
			d["delay"] = float(d["delay"]) + 0.25
		for ol in linemen:
			if ol.get("state", "") == "locked":
				var t: Dictionary = ol["target"]
				t["blocked"] = float(t["blocked"]) + 0.4
			ol["hold"] = float(ol.get("hold", 1.0)) + 0.3
	elif play_call in (lk["bad"] as Array):
		calls_bad += 1
		anime_banner("THEY READ IT!", Color(1.0, 0.4, 0.35))
		for d in defenders:
			d["delay"] = maxf(float(d["delay"]) - 0.15, 0.0)
		var dls := defenders.filter(func(x): return x["role"] == "DL")
		if not dls.is_empty():
			(dls.pick_random() as Dictionary)["blocked"] = 0.15
	var mid := FIELD_W * 0.5
	match play_call:
		"DIVE":
			for ol in linemen:
				if ol.get("state", "") == "locked":
					var t2: Dictionary = ol["target"]
					t2["blocked"] = float(t2["blocked"]) + 0.5
		"SWEEP":
			pos = Vector2(los - 4.5, mid + 4.5)
			for ol in linemen:
				if ol.get("lead", false):
					ol["hold"] = float(ol.get("hold", 1.0)) + 0.5
				elif ol.get("state", "") == "locked":
					var t3: Dictionary = ol["target"]
					t3["blocked"] = maxf(float(t3["blocked"]) - 0.3, 0.3)
			popup(pos, "PITCH!", Color(1, 0.85, 0.3), 3.2)
		"COUNTER":
			for d in defenders:
				if d["role"] in ["LB", "S"]:
					d["fake_until"] = 0.75
					d["fake_to"] = Vector2((d["pos"] as Vector2).x - 1.0, (d["pos"] as Vector2).y + 7.0)
			popup(pos, "Fake right... cut LEFT!", Color(1, 0.85, 0.3), 3.2)
		"DRAW":
			draw_wait = 0.55
			for d in defenders:
				if d["role"] == "DL":
					d["blocked"] = minf(float(d["blocked"]), 0.45)
					d["rush_until"] = 1.1
				elif d["role"] == "LB":
					d["delay"] = float(d["delay"]) + 0.45
			popup(pos, "Draw... wait for it", Color(1, 0.85, 0.3), 3.2)
		"QUICK":
			reroute_all({"WR1": ["slant", "curl", "out"], "WR2": ["slant", "curl", "out"], "TE": ["drag", "curl"], "RB": ["flat"]})
		"DEEP SHOT":
			reroute_all({"WR1": ["go", "post"], "WR2": ["go", "post"], "TE": ["seam"], "RB": ["wheel"]})
			for ol in linemen:
				if ol.get("state", "") == "locked":
					var t4: Dictionary = ol["target"]
					t4["blocked"] = float(t4["blocked"]) + 0.8
		"PLAY ACTION":
			reroute_all({"WR1": ["post", "comeback"], "WR2": ["post", "comeback"], "TE": ["seam", "curl"], "RB": ["flat"]})
			for d in defenders:
				if d["role"] in ["LB", "S"]:
					d["fake_until"] = 0.8
					d["fake_to"] = Vector2(los + 1.0, (d["pos"] as Vector2).y)
			popup(qb_pos if career_pos != "QB" else pos, "Fake handoff...", Color(1, 0.85, 0.3), 3.2)
		"SCREEN":
			reroute_all({"WR1": ["curl", "comeback"], "WR2": ["curl", "comeback"], "TE": ["drag"], "RB": ["flat"]})
			for r in receivers:
				if r["slot"] == "RB":
					# Slip out to the LEFT and wait behind the line for the ball
					r["route"] = [Vector2(los - 3.2, mid - 3.5), Vector2(los - 2.2, mid - 8.5)]
					r["wi"] = 0
					r["route_name"] = "screen"
			screen_t = 0.55   # linemen pass-set for a beat, then let the rush in
	apply_card()


func reroute_all(by_slot: Dictionary) -> void:
	var mid := FIELD_W * 0.5
	for r in receivers:
		var slot: String = r["slot"]
		if not by_slot.has(slot):
			continue
		var rname: String = (by_slot[slot] as Array).pick_random()
		if not ROUTES.has(rname):
			continue
		var start: Vector2 = r["pos"]
		var side := 1.0 if start.y > mid else -1.0
		var inward := -side
		var route := []
		var pts: Array = ROUTES[rname]
		for i in pts.size():
			var o: Vector2 = pts[i]
			var dx := o.x
			if i == pts.size() - 1 and rname in ["go", "post", "seam", "wheel"]:
				dx += 1.5 * rank("deep_shot") + (4.0 if has_perk("bomb_squad") else 0.0)
			var dy := o.y * inward if not (rname in ["flat", "wheel"]) else -o.y * side
			route.append(Vector2(start.x + dx, clampf(start.y + dy, 1.5, FIELD_W - 1.5)))
		r["route"] = route
		r["route_name"] = rname
		r["wi"] = 0


## Called from update_defender: changes where a defender runs because of the look or the play.
func def_target_mod(d: Dictionary, target: Vector2) -> Vector2:
	if cur_look == "":
		return target
	var t := target
	if d.get("spy", false) and pos.x < los + 0.5 and pass_state != "qb_air":
		t = Vector2(maxf(los + 4.5, (d["pos"] as Vector2).x - 0.5), pos.y)
	if d.has("zone") and pass_state == "qb_pocket":
		var z: Vector2 = d["zone"]
		t = z
		for r in receivers:
			if (r["pos"] as Vector2).distance_to(z) < 5.5:
				t = (r["pos"] as Vector2) + Vector2(1.0, 0.0)
				break
	if play_time < float(d.get("rush_until", 0.0)) and d["role"] == "DL":
		t = qb_pos
	if play_time < float(d.get("fake_until", 0.0)):
		t = d["fake_to"]
	return t


func playcall_process(delta: float) -> void:
	if draw_wait > 0.0:
		draw_wait -= delta
		if draw_wait <= 0.0:
			popup(pos, "GO!", Color(0.5, 1.0, 0.6), 3.2)
	if screen_t > 0.0 and play_time > screen_t:
		screen_t = -1.0
		# Let the rushers go, and sprint out left to form a wall in front of the back
		var mid := FIELD_W * 0.5
		var spots := [Vector2(los + 0.8, mid - 6.0), Vector2(los + 1.2, mid - 8.0), Vector2(los + 0.6, mid - 10.0), Vector2(los + 1.0, mid - 12.0), Vector2(los + 0.8, mid - 14.0)]
		var n := 0
		for ol in linemen:
			if ol.get("lead", false) or n >= spots.size():
				continue
			if ol.get("state", "") == "locked":
				var t: Dictionary = ol["target"]
				t["blocked"] = 0.0
			ol["state"] = "screen_go"
			ol["spot"] = spots[n]
			n += 1
		popup(qb_pos if career_pos != "QB" else pos, "Let 'em in... SCREEN LEFT!", Color(1, 0.85, 0.3), 3.2)


func playcall_review_line() -> String:
	if calls_total == 0:
		return ""
	if calls_good >= calls_total * 0.6:
		return "\n\"And you read that defense like a book: %d good calls out of %d.\"" % [calls_good, calls_total]
	if calls_bad >= calls_total * 0.4:
		return "\n\"Watch the defense before you call it. They read %d of your %d plays.\"" % [calls_bad, calls_total]
	return ""



# ================================================================== PARK SCENE (after game 3) + quick win

const PARK_ORIGIN := Vector3(60, -900, 26)
const PK_LAST := 15
var cs_mode := ""            # "" = opening story, "park" = park scene
var park_root: Node3D
var park_dog: Dictionary = {}
var park_dog_pos := Vector2.ZERO
var park_dog_target := Vector2.ZERO
var park_dog_spd := 3.0
var park_purse: Node3D
var games_played := 0
var park_done := false


func start_park() -> void:
	park_done = true
	cs_mode = "park"
	state = "cutscene"
	center.hide()
	hud_panel.visible = false
	moves_label.hide()
	set_controls("Enter: next     Esc: skip")
	if cs_overlay == null:
		start_intro_ui()
	figures_root.visible = false
	atmosphere_off()
	set_town_lighting(true)
	set_music("town", -10.0, 1.5)
	build_park()
	cs_i = -1
	park_next()


## Creates the black card / title overlay if the opening story hasn't made it yet.
func start_intro_ui() -> void:
	cs_overlay = ColorRect.new()
	cs_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	cs_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cs_overlay.color = Color(0, 0, 0, 0)
	ui_layer.add_child(cs_overlay)
	cs_title = Label.new()
	cs_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	cs_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cs_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cs_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cs_title.add_theme_font_override("font", head_font)
	cs_title.add_theme_font_size_override("font_size", 34)
	cs_title.add_theme_color_override("font_color", Color(0.95, 0.92, 0.85))
	cs_overlay.add_child(cs_title)
	ui_layer.move_child(dialog_label, -1)
	ui_layer.move_child(controls, -1)


func build_park() -> void:
	if park_root:
		park_root.queue_free()
	park_root = Node3D.new()
	park_root.position = PARK_ORIGIN
	add_child(park_root)
	var grass := mat(Color(0.36, 0.62, 0.28), 0.95)
	var path := mat(Color(0.72, 0.62, 0.45), 0.95)
	add_mesh(park_root, box(70, 0.2, 70), grass, Vector3(0, -0.1, 0))
	add_mesh(park_root, box(60, 0.05, 3.2), path, Vector3(0, 0.02, 0))
	add_mesh(park_root, box(3.0, 0.05, 30), path, Vector3(9, 0.02, -8))
	# Pond
	var pond := add_mesh(park_root, cylinder(6.0, 0.06), mat(Color(0.25, 0.5, 0.75), 0.1, 0.2), Vector3(-10, 0.03, -11))
	pond.scale = Vector3(1.3, 1, 0.8)
	var rim := add_mesh(park_root, cylinder(6.4, 0.04), mat(Color(0.55, 0.5, 0.42), 0.9), Vector3(-10, 0.015, -11))
	rim.scale = Vector3(1.3, 1, 0.8)
	# Trees
	var trunk := mat(Color(0.42, 0.28, 0.16), 0.9)
	var leaves := [inked(Color(0.3, 0.6, 0.25), 0.9), inked(Color(0.45, 0.7, 0.3), 0.9), inked(Color(0.95, 0.55, 0.65), 0.9)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in 26:
		var p := Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
		if absf(p.y) < 4.0 or (absf(p.x - 9.0) < 3.5 and p.y < 7.0) or p.distance_to(Vector2(-10, -11)) < 8.0:
			continue
		var h := rng.randf_range(2.5, 4.0)
		add_mesh(park_root, cylinder(0.22, h), trunk, Vector3(p.x, h * 0.5, p.y))
		var leaf := add_mesh(park_root, sphere(rng.randf_range(1.4, 2.2)), leaves[rng.randi_range(0, 2)], Vector3(p.x, h + 0.9, p.y))
		leaf.scale = Vector3(1, 0.85, 1)
	# Benches and lamps along the path
	var wood := mat(Color(0.55, 0.35, 0.18), 0.8)
	var iron := mat(Color(0.12, 0.12, 0.14), 0.4, 0.6)
	for bx in [-14.0, 0.0, 14.0]:
		add_mesh(park_root, box(2.4, 0.12, 0.6), wood, Vector3(bx, 0.55, -2.4))
		add_mesh(park_root, box(2.4, 0.6, 0.1), wood, Vector3(bx, 0.9, -2.7))
		add_mesh(park_root, box(0.1, 0.55, 0.5), iron, Vector3(bx - 1.0, 0.27, -2.4))
		add_mesh(park_root, box(0.1, 0.55, 0.5), iron, Vector3(bx + 1.0, 0.27, -2.4))
	for lx in [-21.0, -7.0, 7.0, 21.0]:
		add_mesh(park_root, cylinder(0.07, 3.2), iron, Vector3(lx, 1.6, 2.3))
		add_mesh(park_root, sphere(0.25), fx_mat(Color(1.0, 0.9, 0.6), true), Vector3(lx, 3.3, 2.3))
	# Flower beds
	for f in 40:
		var fp := Vector2(rng.randf_range(-25, 25), rng.randf_range(2.5, 6.0) * (1.0 if rng.randf() < 0.5 else -1.0))
		add_mesh(park_root, sphere(0.12), mat([Color(1, 0.3, 0.4), Color(1, 0.85, 0.2), Color(0.7, 0.4, 1.0), Color.WHITE][f % 4], 0.8), Vector3(fp.x, 0.15, fp.y))
	var park_sign := Label3D.new()
	park_sign.text = "HEARTHFIELD\nPARK"
	park_sign.font = head_font
	park_sign.font_size = 40
	park_sign.pixel_size = 0.01
	park_sign.outline_size = 12
	park_sign.modulate = Color(1.0, 0.9, 0.6)
	park_sign.position = Vector3(-4, 2.6, -6)
	park_root.add_child(park_sign)
	add_mesh(park_root, box(3.4, 1.0, 0.15), wood, Vector3(-4, 2.6, -6.1))
	add_mesh(park_root, box(0.15, 2.4, 0.15), wood, Vector3(-5.5, 1.2, -6.1))
	add_mesh(park_root, box(0.15, 2.4, 0.15), wood, Vector3(-2.5, 1.2, -6.1))
	# People
	for k in cs_actors.keys():
		cs_actors.erase(k)
	add_actor("josh", make_hero(hero_num(), park_root), Vector2(-16, 0.3), 0.0)
	add_actor("rosa", civilian(make_figure(Color(0.85, 0.3, 0.45), Color(0.35, 0.18, 0.1), -1, park_root)), Vector2(8, -7), PI)
	add_actor("thief", civilian(make_figure(Color(0.12, 0.12, 0.14), Color(0.08, 0.08, 0.1), -1, park_root)), Vector2(-28, -18), 0.0)
	park_dog = make_dog(park_root)
	(park_dog["tag"] as Label3D).visible = false
	park_dog_pos = Vector2(-17.5, 1.4)
	park_dog_target = park_dog_pos
	park_dog_spd = 3.0
	park_purse = Node3D.new()
	park_purse.visible = false
	(park_dog["head"] as Node3D).add_child(park_purse)
	park_purse.position = Vector3(0.28, -0.12, 0)
	add_mesh(park_purse, box(0.22, 0.16, 0.08), mat(Color(0.75, 0.15, 0.2), 0.5), Vector3.ZERO)
	animate_dog(park_dog, park_dog_pos, Vector2.ZERO, 0.0)


func park_next() -> void:
	cs_i += 1
	cs_t = 0.0
	cs_follow = ""
	if cs_i > PK_LAST:
		finish_park()
		return
	match cs_i:
		0:
			cs_cam(Vector3(-24, 3.0, 7.0), Vector3(-14, 1.0, 0.0), true)
			cs_card("After the game, Josh takes Goku for a walk\nthrough Hearthfield Park.")
		1:
			cs_clear_card()
			cs_move("josh", Vector2(-4, 0.3), 2.2)
			park_dog_target = Vector2(-5.5, 1.4)
			park_dog_spd = 2.3
			cs_cam(Vector3(-12, 2.6, 8.0), Vector3(-6, 1.0, 0.0))
			cs_auto(4.5)
		2:
			cs_actors["rosa"]["pos"] = Vector2(3.5, -3.0)
			cs_move("rosa", Vector2(-2.6, 0.6), 7.5)
			cs_face("josh", Vector2(5, -3))
			cs_cam(Vector3(-7.5, 2.0, 4.5), Vector3(-2.0, 1.3, 0.0))
			cs_say("ANGRY WOMAN", "YOU! You damn criminal! GIVE ME BACK MY PURSE!", "rosa")
		3:
			cs_actors["rosa"]["pos"] = Vector2(-2.6, 0.6)
			cs_actors["rosa"]["target"] = Vector2(-2.6, 0.6)
			cs_face("rosa", cs_actors["josh"]["pos"])
			cs_actors["josh"]["down"] = true
			cs_actors["josh"]["target"] = (cs_actors["josh"]["pos"] as Vector2) + Vector2(-1.2, 0.4)
			cs_actors["josh"]["spd"] = 6.0
			play_sfx("smack", 0.0, 3.0)
			play_sfx("hit", 0.0, 0.0)
			cam_shake = 0.6
			flash_rect.color = Color(1, 1, 1, 0.85)
			Engine.time_scale = 0.25
			slowmo_t = 0.6
			anime_banner("*WHAMMMM*", Color(1.0, 0.35, 0.3))
			get_tree().create_timer(0.4).timeout.connect(func(): play_sfx("bark", 0.05, -2.0))
			park_dog["excited"] = true
			cs_cam(Vector3(-6.0, 1.3, 2.8), Vector3(-4.0, 0.7, 0.3))
			cs_say("· · ·", "*WHAMMMM*\n\nA blow comes across Josh's face.")
		4:
			cs_cam(Vector3(-4.0, 1.2, 3.0), Vector3(-5.0, 0.4, 0.5))
			cs_say("JOSH  (face down in the grass)", "WHHYYYYYY....", "you")
		5:
			cs_cam(Vector3(-7.0, 2.1, 5.2), Vector3(-2.6, 1.3, 0.4))
			cs_say("ANGRY WOMAN", "Don't you play dumb with me! Hoodie, sneakers, ran right past my bakery! And I KNOW that face. You're that drug cheat from the newspaper!", "rosa")
		6:
			cs_cam(Vector3(-3.0, 1.0, 2.6), Vector3(-5.0, 0.5, 0.5))
			cs_say("JOSH", "Lady... I've been playing football all afternoon. The whole town watched me.", "you")
		7:
			cs_move("thief", Vector2(26, -14), 8.5)
			cs_cam(Vector3(-10, 3.2, 8.0), Vector3(-6, 1.0, -10.0))
			cs_say("· · ·", "Behind her, a guy in a black hoodie sprints across the park...\nclutching a bright red purse.", "")
		8:
			park_dog_target = Vector2(10, -14)
			park_dog_spd = 11.0
			play_sfx("bark", 0.05, 0.0)
			get_tree().create_timer(0.25).timeout.connect(func(): play_sfx("bark", 0.1, 0.0))
			cs_cam(Vector3(-4, 3.0, 6.0), Vector3(4, 0.8, -12.0))
			cs_auto(2.4)
		9:
			var th: Dictionary = cs_actors["thief"]
			th["down"] = true
			th["target"] = th["pos"]
			popup(Vector2(PARK_ORIGIN.x, PARK_ORIGIN.z) + (th["pos"] as Vector2), "CHOMP!", Color(1.0, 0.6, 0.3), PARK_ORIGIN.y + 2.4)
			play_sfx("hit", 0.0, -2.0)
			play_sfx("bark", 0.0, 0.0)
			park_purse.visible = true
			cam_shake = 0.25
			cs_say("GOKU", "*GRRRRR*  *CHOMP*\n\nThe thief yelps, drops the purse and runs for his life.", "goku")
		10:
			var th2: Dictionary = cs_actors["thief"]
			th2["down"] = false
			cs_move("thief", Vector2(30, -30), 9.0)
			park_dog_target = (cs_actors["rosa"]["pos"] as Vector2) + Vector2(0.9, -0.6)
			park_dog_spd = 4.5
			cs_face("rosa", Vector2(5, -10))
			cs_cam(Vector3(-7.0, 2.1, 5.2), Vector3(-2.6, 1.2, 0.2))
			cs_say("ANGRY WOMAN", "...Oh.\n\nOh no.\n\nThat's... my purse.", "rosa")
		11:
			cs_actors["josh"]["down"] = false
			cs_face("rosa", cs_actors["josh"]["pos"])
			cs_say("ROSA", "I am SO sorry. I'm Rosa, I run the bakery on Main Street. I saw your face in the paper and I just... assumed.", "rosa")
		12:
			cs_face("josh", cs_actors["rosa"]["pos"])
			cs_cam(Vector3(-1.0, 1.7, 3.4), Vector3(-4.2, 1.4, 0.4))
			cs_say("JOSH  (rubbing his cheek)", "Yeah. Everybody does.", "you")
		13:
			cs_cam(Vector3(-7.0, 2.1, 5.2), Vector3(-2.6, 1.3, 0.4))
			cs_say("ROSA", "Well, not me. Not anymore. That dog gets free treats at my bakery for life. And you... are you actually any good at football?", "rosa")
		14:
			cs_cam(Vector3(-1.0, 1.7, 3.4), Vector3(-4.2, 1.4, 0.4))
			cs_say("JOSH", "Come to a game and find out.", "you")
		15:
			gold += 150
			cs_card("Rosa became Hearthfield's loudest fan.\n\n+150 gold (she insisted)\nGoku got a blueberry muffin.")


func park_process(delta: float) -> void:
	if park_dog.is_empty() or not is_instance_valid(park_dog["root"]):
		return
	# Goku: walks with Josh, then chases the thief
	if cs_i == 8:
		park_dog_target = (cs_actors["thief"]["pos"] as Vector2) + Vector2(-0.8, 0.0)
		if park_dog_pos.distance_to(cs_actors["thief"]["pos"]) < 1.6 and cs_t > 0.3:
			cs_dur = 0.01
	elif cs_i <= 1:
		park_dog_target = (cs_actors["josh"]["pos"] as Vector2) + Vector2(-1.4, 1.1)
	var np := park_dog_pos.move_toward(park_dog_target, park_dog_spd * delta)
	var v := (np - park_dog_pos) / maxf(delta, 0.0001)
	park_dog_pos = np
	animate_dog(park_dog, np, v, delta, park_dog.get("excited", false) or cs_i >= 8)
	if v.length() < 0.2:
		var root: Node3D = park_dog["root"]
		var to: Vector2 = (cs_actors["josh"]["pos"] as Vector2) - np
		root.rotation.y = lerp_angle(root.rotation.y, atan2(-to.y, to.x), minf(1.0, delta * 5.0))


func finish_park() -> void:
	cs_mode = ""
	cs_i = 999
	Engine.time_scale = 1.0
	dialog_label.hide()
	cs_clear_card()
	for k in cs_actors.keys():
		cs_actors.erase(k)
	if park_root:
		park_root.queue_free()
		park_root = null
	park_dog = {}
	figures_root.visible = true
	hud_panel.visible = true
	update_hud()
	state = "game_over"
	advance()


# ---------------------------------------------------------------- quick win ( - key )

func quick_win() -> void:
	if drill_kind != "" or not (state in ["pre_snap", "play", "after_play"]):
		return
	if in_camp:
		finish_game()
		anime_banner("CAMP SKIPPED", Color(0.5, 1.0, 0.6))
		return
	Engine.time_scale = 1.0
	var need := maxi(home_score, away_score + randi_range(7, 21)) - home_score
	if need > 0:
		score_pts("home", need, 4, 0.0, "LEGENDS (quick win)")
	game_yards += randi_range(60, 140)
	game_tds += 1
	moment_idx = moments.size()
	drive_num = DRIVES_PER_GAME + 1
	finish_game()
	anime_banner("QUICK WIN!", Color(0.5, 1.0, 0.6))


## Takes the football helmet and pads off a figure (for people who aren't playing).
func civilian(fig: Dictionary) -> Dictionary:
	var sk = fig.get("skel")
	if sk is Skeleton3D:
		for c in (sk as Skeleton3D).get_children():
			if c is BoneAttachment3D:
				(c as BoneAttachment3D).visible = false
	return fig



# ================================================================== STORY PORTRAITS (hand-designed characters)

const PORTRAITS = DataStory.PORTRAITS   # data/story.gd


func _blend_px(img: Image, x: int, y: int, c: Color, a: float) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, img.get_pixel(x, y).lerp(c, a))


func _blend_ellipse(img: Image, c: Vector2, r: Vector2, col: Color, a: float) -> void:
	for y in range(int(c.y - r.y), int(c.y + r.y) + 1):
		for x in range(int(c.x - r.x), int(c.x + r.x) + 1):
			var dx := (x - c.x) / r.x
			var dy := (y - c.y) / r.y
			var d2 := dx * dx + dy * dy
			if d2 <= 1.0:
				_blend_px(img, x, y, col, a * (1.0 - d2 * 0.6))


func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height())), c)


func portrait_tex(id: String) -> ImageTexture:
	if _faces.has(id):
		return _faces[id]
	var P: Dictionary = PORTRAITS[id]
	var fem: bool = P["fem"]
	var skin: Color = P["skin"]
	var hair: Color = P["hair"]
	var style: String = P["style"]
	var outfit: Color = P["outfit"]
	var acc: Array = P["acc"]
	var bg: Array = P["bg"]
	var S := 96
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		img.fill_rect(Rect2i(0, y, S, 1), (bg[0] as Color).lerp(bg[1], float(y) / S))
	_blend_ellipse(img, Vector2(30, 26), Vector2(34, 26), Color.WHITE, 0.25)
	var cx := 48.0
	# Hair behind the head
	match style:
		"long":
			_ellipse(img, Vector2(cx, 50), Vector2(29, 36), hair, true)
			_rect(img, 20, 50, 56, 34, hair.darkened(0.08))
		"curly":
			for a in 14:
				var ang := a * TAU / 14.0
				_ellipse(img, Vector2(cx + cos(ang) * 24.0, 44 + sin(ang) * 26.0 + 6.0), Vector2(9, 9), hair.lightened(0.04 * (a % 3)), true)
		"bun":
			_ellipse(img, Vector2(cx, 14), Vector2(11, 9), hair, true)
	# Shoulders and outfit
	_ellipse(img, Vector2(cx, 108), Vector2(46, 32), outfit, true)
	if "stripes" in acc:
		for sx in range(4, 96, 10):
			_rect(img, sx, 78, 4, 20, Color(0.08, 0.08, 0.08))
	if "jersey" in acc:
		_rect(img, 6, 84, 14, 4, Color(1.0, 0.6, 0.15))
		_rect(img, 76, 84, 14, 4, Color(1.0, 0.6, 0.15))
		_ellipse(img, Vector2(cx, 79), Vector2(12, 5), Color(1.0, 0.6, 0.15), false)
	if "apron" in acc:
		_rect(img, 30, 80, 36, 16, Color(0.98, 0.97, 0.94))
		_rect(img, 30, 72, 4, 10, Color(0.98, 0.97, 0.94))
		_rect(img, 62, 72, 4, 10, Color(0.98, 0.97, 0.94))
	# Neck (V-neck for the women, collar for the men)
	_rect(img, 40, 60, 16, 18, skin.darkened(0.16))
	if fem:
		for y in range(74, 86):
			var hw := int((86 - y) * 0.5)
			_rect(img, int(cx) - hw, y, hw * 2, 1, skin.darkened(0.1))
	else:
		_ellipse(img, Vector2(cx, 78), Vector2(13, 4), outfit.darkened(0.25), false)
	if "tie" in acc:
		_rect(img, 46, 78, 4, 18, Color(0.75, 0.12, 0.15))
	if "badge" in acc:
		_rect(img, 60, 86, 14, 8, Color(0.97, 0.97, 0.97))
		_rect(img, 61, 87, 12, 3, Color(0.8, 0.1, 0.1))
	if "whistle" in acc:
		for y in range(72, 90):
			_blend_px(img, int(cx) - 8 + (y - 72) / 3, y, Color(0.2, 0.2, 0.2), 0.8)
		_ellipse(img, Vector2(cx - 2, 90), Vector2(4, 3), Color(0.8, 0.82, 0.86), true)
	# Ears and head (narrower chin for the women)
	_ellipse(img, Vector2(cx - 21, 48), Vector2(4, 6), skin.darkened(0.12), false)
	_ellipse(img, Vector2(cx + 21, 48), Vector2(4, 6), skin.darkened(0.12), false)
	_ellipse(img, Vector2(cx, 44), Vector2(21 if fem else 22, 24), skin, true)
	_ellipse(img, Vector2(cx, 58), Vector2(14 if fem else 17, 11), skin, true)
	if "earrings" in acc:
		_ellipse(img, Vector2(cx - 21, 56), Vector2(2, 2), Color(1.0, 0.82, 0.25), false)
		_ellipse(img, Vector2(cx + 21, 56), Vector2(2, 2), Color(1.0, 0.82, 0.25), false)
	# Hair on top
	match style:
		"long", "curly", "bun", "short", "messy":
			for y in range(14, 36):
				for x in range(int(cx) - 24, int(cx) + 25):
					var dx := (x - cx) / 23.0
					var dy := (y - 40.0) / 24.0
					if dx * dx + dy * dy <= 1.0:
						var fringe := 30.0 + 5.0 * sin(x * 0.55) if style != "long" else 28.0 + (x - cx) * 0.22
						if y < fringe:
							img.set_pixel(x, y, hair.lightened(0.12) if (x * 3 + y) % 11 == 0 else hair)
			if style == "long":
				_rect(img, int(cx) - 23, 30, 6, 34, hair)
				_rect(img, int(cx) + 17, 34, 6, 30, hair)
			if style == "curly":
				_rect(img, int(cx) - 24, 28, 5, 26, hair)
				_rect(img, int(cx) + 19, 28, 5, 26, hair)
			if style == "messy":
				for sx in [32, 40, 48, 56, 64]:
					for y in range(8, 22):
						var half := (y - 8) * 0.45
						for x in range(int(sx - half), int(sx + half) + 1):
							img.set_pixel(x, y, hair)
		"bald":
			_rect(img, int(cx) - 22, 38, 5, 12, hair)
			_rect(img, int(cx) + 17, 38, 5, 12, hair)
			_blend_ellipse(img, Vector2(cx - 6, 28), Vector2(7, 4), Color.WHITE, 0.25)
	if "bandana" in acc:
		_rect(img, int(cx) - 22, 22, 44, 6, Color(0.85, 0.15, 0.2))
		for bx in range(int(cx) - 20, int(cx) + 22, 6):
			img.set_pixel(bx, 24, Color.WHITE)
	if "visor" in acc:
		_rect(img, int(cx) - 22, 26, 44, 5, Color(0.12, 0.35, 0.18))
		_ellipse(img, Vector2(cx, 32), Vector2(26, 4), Color(0.1, 0.28, 0.14), false)
	if "cap" in acc or "cap_black" in acc:
		var cc := Color(0.12, 0.12, 0.14) if "cap_black" in acc else Color(0.6, 0.1, 0.1)
		_ellipse(img, Vector2(cx, 26), Vector2(23, 14), cc, true)
		_rect(img, int(cx) - 24, 28, 48, 4, cc.darkened(0.2))
		_ellipse(img, Vector2(cx + 8, 33), Vector2(20, 3), cc.darkened(0.3), false)
	if "headset" in acc:
		_rect(img, int(cx) - 24, 20, 48, 3, Color(0.1, 0.1, 0.1))
		_ellipse(img, Vector2(cx - 22, 48), Vector2(5, 7), Color(0.12, 0.12, 0.12), true)
		for i in 14:
			img.set_pixel(int(cx) - 20 + i, 60 + i / 4, Color(0.15, 0.15, 0.15))
		_ellipse(img, Vector2(cx - 5, 64), Vector2(2, 2), Color(0.2, 0.2, 0.2), false)
	# Brows
	var brow := hair.darkened(0.45) if style != "bald" else Color(0.45, 0.45, 0.48)
	for i in 11:
		var lift := (sin(i / 10.0 * PI) * (3.0 if fem else 1.5))
		_rect(img, int(cx) - 17 + i, int(40 - lift), 1, 2 if fem else 3, brow)
		_rect(img, int(cx) + 6 + i, int(40 - lift), 1, 2 if fem else 3, brow)
	# Eyes: big anime eyes with a shine
	for ex in [cx - 11.0, cx + 11.0]:
		_ellipse(img, Vector2(ex, 48), Vector2(6, 4.5), Color(0.98, 0.97, 0.95), false)
		_ellipse(img, Vector2(ex, 48), Vector2(3.6, 4.5), P["eyes"], true)
		_ellipse(img, Vector2(ex, 48.5), Vector2(1.7, 2.4), Color(0.05, 0.05, 0.08), false)
		_rect(img, int(ex) - 2, 45, 2, 2, Color.WHITE)
		_rect(img, int(ex) - 6, 43, 13, 2 if fem else 1, Color(0.08, 0.06, 0.06))
		if fem:
			img.set_pixel(int(ex) + (7 if ex > cx else -7), 42, Color(0.08, 0.06, 0.06))
			img.set_pixel(int(ex) + (8 if ex > cx else -8), 41, Color(0.08, 0.06, 0.06))
	if "glasses" in acc:
		for ex in [cx - 11.0, cx + 11.0]:
			var gx := int(ex) - 8
			_rect(img, gx, 42, 17, 1, Color(0.15, 0.1, 0.08))
			_rect(img, gx, 54, 17, 1, Color(0.15, 0.1, 0.08))
			_rect(img, gx, 42, 1, 13, Color(0.15, 0.1, 0.08))
			_rect(img, gx + 16, 42, 1, 13, Color(0.15, 0.1, 0.08))
		_rect(img, int(cx) - 3, 46, 6, 1, Color(0.15, 0.1, 0.08))
	# Nose, blush, mouth
	_rect(img, int(cx) - 1, 54, 2, 5, skin.darkened(0.2))
	_rect(img, int(cx) - 3, 58, 4, 1, skin.darkened(0.25))
	if fem:
		_blend_ellipse(img, Vector2(cx - 15, 57), Vector2(5, 2.5), Color(1.0, 0.45, 0.5), 0.35)
		_blend_ellipse(img, Vector2(cx + 15, 57), Vector2(5, 2.5), Color(1.0, 0.45, 0.5), 0.35)
		_ellipse(img, Vector2(cx, 65), Vector2(5, 2), Color(0.82, 0.3, 0.36), false)
		_rect(img, int(cx) - 2, 64, 3, 1, Color(0.95, 0.55, 0.6))
	else:
		_rect(img, int(cx) - 5, 65, 10, 2, skin.darkened(0.45))
	if "mustache" in acc:
		_ellipse(img, Vector2(cx - 5, 62), Vector2(6, 2.5), hair.darkened(0.1), false)
		_ellipse(img, Vector2(cx + 5, 62), Vector2(6, 2.5), hair.darkened(0.1), false)
	# Soft frame vignette
	for y in S:
		for x in [0, 1, S - 2, S - 1]:
			_blend_px(img, x, y, Color.BLACK, 0.25)
	var tex := ImageTexture.create_from_image(img)
	_faces[id] = tex
	return tex


# ================================================================== GRAPHICS UPGRADE

var cloud_mat: ShaderMaterial
var cam_attr: CameraAttributesPractical

const CLOUD_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.85);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), u.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int k = 0; k < 5; k++) { v += a * n(p); p *= 2.03; a *= 0.5; }
	return v;
}
void fragment() {
	vec2 p = UV * 9.0 + vec2(TIME * 0.006, TIME * 0.0025);
	float c = fbm(p);
	float cover = smoothstep(0.5, 0.78, c);
	float edge = 1.0 - smoothstep(0.32, 0.5, length(UV - 0.5));
	float shade = mix(0.78, 1.0, smoothstep(0.5, 0.9, c));
	ALBEDO = tint.rgb * shade;
	ALPHA = cover * edge * tint.a;
}
"""


func upgrade_graphics() -> void:
	var vp := get_viewport()
	vp.msaa_3d = Viewport.MSAA_4X
	# FXAA and indirect light only exist in the Forward+ and Mobile renderers
	var has_screen_space_fx := RenderingServer.get_current_rendering_method() != "gl_compatibility"
	if has_screen_space_fx:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	# Richer lighting: indirect light bounce, softer AO, filmic ACES tonemapping
	world_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.tonemap_exposure = 1.05 if night_game else DAY_EXPOSURE
	world_env.tonemap_white = 6.0
	world_env.ssao_enabled = true
	world_env.ssao_radius = 1.4
	world_env.ssao_intensity = 2.2
	if has_screen_space_fx:
		world_env.ssil_enabled = true
		world_env.ssil_intensity = 0.8
	world_env.adjustment_saturation = 1.18
	world_env.adjustment_contrast = 1.12
	world_env.glow_hdr_threshold = 0.9
	# Soft shadows
	sun.shadow_blur = 1.5
	sun.light_angular_distance = 0.6
	# 2 cascades out to 40 m. 4 cascades at 90 m drew the whole town 4x per frame and crashed
	# Radeon cards ("Vulkan device lost", issue #5); the camera never looks further than this anyway.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 40.0
	# Grass grain on the field (a normal map gives it texture under the lights)
	var nt := NoiseTexture2D.new()
	nt.width = 1024
	nt.height = 512
	nt.seamless = true
	nt.as_normal_map = true
	nt.bump_strength = 6.0
	var fn := FastNoiseLite.new()
	fn.frequency = 0.09
	fn.fractal_octaves = 3
	nt.noise = fn
	field_mat.normal_enabled = true
	field_mat.normal_texture = nt
	field_mat.normal_scale = 0.7
	field_mat.rim_enabled = true
	field_mat.rim = 0.12
	# Drifting clouds
	cloud_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = CLOUD_SHADER
	cloud_mat.shader = sh
	var cloud := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1600, 1600)
	cloud.mesh = pm
	cloud.material_override = cloud_mat
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.position = Vector3(FIELD_LEN * 0.5, 95.0, FIELD_W * 0.5)
	add_child(cloud)
	# Cinematic depth of field for cutscenes
	cam_attr = CameraAttributesPractical.new()
	cam_attr.dof_blur_far_enabled = false
	cam_attr.dof_blur_far_distance = 14.0
	cam_attr.dof_blur_far_transition = 10.0
	cam_attr.dof_blur_amount = 0.08
	cam.attributes = cam_attr


func update_graphics() -> void:
	if cloud_mat == null:
		return
	var sky := world_env.sky.sky_material as ProceduralSkyMaterial
	var tint := sky.sky_horizon_color.lerp(Color.WHITE, 0.65)
	var a := 0.85
	if night_game:
		tint = Color(0.22, 0.24, 0.32)
		a = 0.45
	elif game_weather != "clear":
		tint = Color(0.62, 0.64, 0.68)
		a = 0.95
	cloud_mat.set_shader_parameter("tint", Color(tint.r, tint.g, tint.b, a))
	# Volumetric light beams from the stadium lights at night
	# Volumetric fog and depth of field only exist in the Forward+ and Mobile renderers
	var has_screen_space_fx := RenderingServer.get_current_rendering_method() != "gl_compatibility"
	var want_vol := has_screen_space_fx and night_game and state in ["pre_snap", "play", "after_play", "game_over", "review", "cutscene"]
	if world_env.volumetric_fog_enabled != want_vol:
		world_env.volumetric_fog_enabled = want_vol
		world_env.volumetric_fog_density = 0.008
		world_env.volumetric_fog_albedo = Color(0.85, 0.88, 1.0)
		for sl in light_towers:
			(sl as SpotLight3D).light_volumetric_fog_energy = 1.6
	cam_attr.dof_blur_far_enabled = has_screen_space_fx and state == "cutscene"


func restore_adjustments() -> void:
	world_env.adjustment_enabled = true
	world_env.adjustment_saturation = 1.18
	world_env.adjustment_contrast = 1.12


## An "animation" that just holds the model's own sculpted stance (used as Idle).
func make_rest_anim(ap: AnimationPlayer, root: Node, from_name: StringName) -> Animation:
	var src := ap.get_animation(from_name)
	var skel := find_node_of(root, "Skeleton3D") as Skeleton3D
	if src == null or skel == null:
		return null
	var a := Animation.new()
	a.length = 1.0
	a.loop_mode = Animation.LOOP_LINEAR
	for i in src.get_track_count():
		var path := src.track_get_path(i)
		var bone := skel.find_bone(String(path.get_concatenated_subnames()))
		if bone < 0:
			continue
		var rest := skel.get_bone_rest(bone)
		match src.track_get_type(i):
			Animation.TYPE_POSITION_3D:
				var t := a.add_track(Animation.TYPE_POSITION_3D)
				a.track_set_path(t, path)
				a.position_track_insert_key(t, 0.0, rest.origin)
			Animation.TYPE_ROTATION_3D:
				var t2 := a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(t2, path)
				a.rotation_track_insert_key(t2, 0.0, rest.basis.get_rotation_quaternion())
			Animation.TYPE_SCALE_3D:
				var t3 := a.add_track(Animation.TYPE_SCALE_3D)
				a.track_set_path(t3, path)
				a.scale_track_insert_key(t3, 0.0, rest.basis.get_scale())
	return a


# ================================================================== TAUNT (key 5)

var taunt_t := 0.0
var taunt_cd := 0.0


## Josh does his penguin waddle. Mid-play it slows him down but charges the ultimate,
## so taunting near the end zone is a risk that pays off.
func try_taunt() -> bool:
	if rb_fig.is_empty() or not rb_fig.get("hero", false) or not hero_anims.has("penguin"):
		return false
	if not state in ["play", "after_play"] or celebrate_t > 0.0:
		return false
	if taunt_t > 0.0 or (state == "play" and taunt_cd > 0.0):
		return true
	taunt_t = 1.6 if state == "play" else 2.4
	rb_fig["force"] = "penguin"
	if state == "play":
		taunt_cd = 4.0
		ult_add(15.0)
		crowd_hype = minf(crowd_hype + 0.4, 1.0)
		popup(pos, ["TAUNT!", "TOO EASY!", "CAN'T TOUCH THIS!", "SEE YA!"].pick_random(), Color(1.0, 0.55, 0.2))
	return true


# ================================================================== GRASS + STADIUM SHELL

var grass_mat: ShaderMaterial
var apron_mat: ShaderMaterial

const GRASS_SHADER := """
shader_type spatial;
render_mode diffuse_toon;
uniform sampler2D paint : source_color, hint_default_transparent, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_paint = true;
uniform bool stripes = true;
uniform float field_w = 53.3;
uniform float rough = 0.95;
uniform float snow = 0.0;
uniform float wet = 0.0;
uniform float shade = 1.0;
varying vec3 wp;

float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float a = 0.5; float t = 0.0;
	for (int i = 0; i < 4; i++) { t += a * vn(p); p = p * 2.03 + vec2(17.1, 9.3); a *= 0.5; }
	return t;
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = wp.xz;
	float dist = length(CAMERA_POSITION_WORLD - wp);
	float near = 1.0 - smoothstep(6.0, 40.0, dist);
	vec3 light_g = vec3(0.25, 0.56, 0.21);
	vec3 dark_g = vec3(0.16, 0.42, 0.16);
	// Mowing stripes, 5 yards wide, lined up with the yard lines
	float st = 0.5;
	if (stripes) {
		float s = fract((p.x - 10.0) / 10.0);
		float e = 0.015;
		st = smoothstep(0.0, e, s) - smoothstep(0.5, 0.5 + e, s);
	}
	vec3 g = mix(dark_g, light_g, st);
	// Big soft patches: some greener, some drier
	float m = fbm(p * 0.06);
	g *= 0.86 + 0.28 * m;
	float dry = smoothstep(0.55, 0.78, fbm(p * 0.03 + vec2(3.1, 7.7)));
	g = mix(g, vec3(0.45, 0.5, 0.22), dry * 0.3);
	// Worn turf between the hashes, worst around midfield
	if (use_paint) {
		float wz = 1.0 - smoothstep(2.5, 7.0, abs(p.y - field_w * 0.5));
		float wx = 1.0 - smoothstep(8.0, 45.0, abs(p.x - 60.0));
		float wear = wz * (0.35 + 0.65 * wx) * smoothstep(0.38, 0.72, fbm(p * 0.45 + vec2(7.0, 2.0)));
		g = mix(g, vec3(0.43, 0.4, 0.24), wear * 0.6);
	}
	// Individual blades up close (fade out far away so nothing shimmers)
	float b = vn(p * vec2(14.0, 5.0)) * 0.55 + vn(p * 31.0) * 0.45;
	g *= mix(1.0, 0.78 + 0.44 * b, near);
	vec3 col = g * shade;
	// Paint (lines, numbers, end zones) sits ON the grass, so blades show through
	if (use_paint) {
		vec4 pc = texture(paint, UV);
		float a = pc.a * (0.86 + 0.14 * vn(p * 6.0));
		vec3 painted = pc.rgb * mix(1.0, 0.82 + 0.3 * b, near * 0.8);
		col = mix(col, painted * mix(1.0, shade, 0.45), a);
	}
	// Snow collects in patches; rain darkens and makes it glossy
	float sn = snow * smoothstep(0.3, 0.6, fbm(p * 0.25 + vec2(1.3, 4.2)) + 0.15);
	col = mix(col, vec3(0.88, 0.91, 0.96), sn * 0.75);
	col *= mix(1.0, 0.8, wet);
	ALBEDO = col;
	ROUGHNESS = mix(rough, 0.3, wet);
	SPECULAR = 0.15;
	NORMAL_MAP = texture(grain, p * 0.11).rgb;
	NORMAL_MAP_DEPTH = mix(0.25, 1.0, near);
}
"""


func setup_grass(field: MeshInstance3D, ground: MeshInstance3D) -> void:
	var nt := NoiseTexture2D.new()
	nt.width = 512
	nt.height = 512
	nt.seamless = true
	nt.as_normal_map = true
	nt.bump_strength = 5.0
	var fn := FastNoiseLite.new()
	fn.frequency = 0.08
	fn.fractal_octaves = 3
	nt.noise = fn
	var sh := Shader.new()
	sh.code = GRASS_SHADER
	grass_mat = ShaderMaterial.new()
	grass_mat.shader = sh
	grass_mat.set_shader_parameter("grain", nt)
	grass_mat.set_shader_parameter("field_w", FIELD_W)
	field.material_override = grass_mat
	# The grass around the field: same grass, no stripes or paint, a touch darker
	apron_mat = ShaderMaterial.new()
	apron_mat.shader = sh
	apron_mat.set_shader_parameter("grain", nt)
	apron_mat.set_shader_parameter("use_paint", false)
	apron_mat.set_shader_parameter("stripes", false)
	apron_mat.set_shader_parameter("shade", 0.82)
	ground.material_override = apron_mat
	grass_weather()


func grass_weather() -> void:
	for gm in [grass_mat, apron_mat]:
		if gm == null:
			continue
		var smat: ShaderMaterial = gm
		smat.set_shader_parameter("wet", 1.0 if game_weather == "rain" else 0.0)
		smat.set_shader_parameter("snow", 1.0 if game_weather == "snow" else 0.0)
		# The sun hits the field much harder than the night lights: darken it by day
		var day_shade := 1.0 if night_game else 0.68
		smat.set_shader_parameter("shade", day_shade * (0.82 if smat == apron_mat else 1.0))


## Seats, step risers, railings, roof canopies and team benches.
func build_stadium_shell() -> void:
	var concrete := mat(Color(0.62, 0.62, 0.6), 0.9)
	var rail := mat(Color(0.8, 0.82, 0.86), 0.35, 0.6)
	var roof_m := mat(Color(0.2, 0.22, 0.27), 0.7)
	var trim := mat(HOME_JERSEY.darkened(0.1), 0.5)
	var under := StandardMaterial3D.new()
	under.albedo_color = Color(0.95, 0.95, 0.9)
	under.emission_enabled = true
	under.emission = Color(1.0, 0.97, 0.88)
	under.emission_energy_multiplier = 1.4
	var length := FIELD_LEN + 20.0
	var cx := FIELD_LEN * 0.5
	for side_v in [-1.0, 1.0]:
		var side: float = side_v
		var base_z := -5.0 if side < 0.0 else FIELD_W + 5.0
		for tier in range(7):
			var z := base_z + side * (tier * 2.2 + 1.2)
			var top := 2.1 + tier * 1.4
			# Concrete step lip at the front of each row
			var lip := add_mesh(self, box(length, 0.12, 0.35), concrete, Vector3(cx, top + 0.06, z - side * 0.95))
			lip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Aisles every 15 yards
			var ax := -8.0
			while ax < FIELD_LEN + 9.0:
				var aisle := add_mesh(self, box(1.0, 0.14, 2.2), concrete, Vector3(ax, top + 0.07, z))
				aisle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				ax += 15.0
		# Railing along the front of the stands
		var front_z := base_z + side * 0.15
		var rail_bar := add_mesh(self, box(length, 0.08, 0.08), rail, Vector3(cx, 2.3, front_z))
		rail_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var px_ := -10.0
		while px_ <= FIELD_LEN + 10.0:
			var post := add_mesh(self, box(0.07, 1.0, 0.07), rail, Vector3(px_, 1.8, front_z))
			post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			px_ += 4.0
		# Back wall of the upper concourse with a team-colour band
		var back_z := base_z + side * 16.2
		add_mesh(self, box(length + 4.0, 13.0, 1.0), roof_m, Vector3(cx, 6.5, back_z))
		add_mesh(self, box(length + 4.0, 1.2, 1.1), trim, Vector3(cx, 12.4, back_z))
		# Roof canopy hanging over the top rows, lit underneath
		var roof_y := 20.0
		var roof_z := base_z + side * 11.0
		var roof := add_mesh(self, box(length + 6.0, 0.6, 12.0), roof_m, Vector3(cx, roof_y, roof_z))
		roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var glow := add_mesh(self, box(length + 4.0, 0.05, 10.5), under, Vector3(cx, roof_y - 0.33, roof_z))
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fascia := add_mesh(self, box(length + 6.0, 1.4, 0.3), trim, Vector3(cx, roof_y, roof_z - side * 6.0))
		fascia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sx := -6.0
		while sx <= FIELD_LEN + 6.0:
			add_mesh(self, box(0.6, roof_y, 0.6), roof_m, Vector3(sx, roof_y * 0.5, back_z - side * 0.3))
			sx += 22.0
		# Team bench area on the sideline
		var bench_z := -2.6 if side < 0.0 else FIELD_W + 2.6
		var bench_c := HOME_JERSEY if side < 0.0 else Color(0.25, 0.25, 0.28)
		var tarp := add_mesh(self, box(36.0, 0.02, 3.2), mat(bench_c.darkened(0.45), 0.9), Vector3(cx, 0.01, bench_z))
		tarp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bi in 4:
			var bx := cx - 13.5 + float(bi) * 9.0
			add_mesh(self, box(6.5, 0.12, 0.6), mat(bench_c, 0.5), Vector3(bx, 0.5, bench_z + side * 0.6))
			add_mesh(self, box(6.5, 0.6, 0.1), mat(bench_c, 0.5), Vector3(bx, 0.85, bench_z + side * 0.9))
			add_mesh(self, box(0.12, 0.5, 0.5), concrete, Vector3(bx - 3.0, 0.25, bench_z + side * 0.6))
			add_mesh(self, box(0.12, 0.5, 0.5), concrete, Vector3(bx + 3.0, 0.25, bench_z + side * 0.6))
		for ci in 3:
			var cooler := add_mesh(self, cylinder(0.35, 0.8), mat(Color(1.0, 0.5, 0.1), 0.4), Vector3(cx - 18.5 + float(ci) * 0.9, 0.4, bench_z - side * 0.3))
			cooler.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


# ================================================================== MESHY LINEMEN (both teams, recoloured)

const LINE_PATH := "res://models/lineman.glb"
var line_template: Node3D = null
var line_anims := {}
var line_mats := {}        # "main|accent" -> ShaderMaterial, shared by everyone in that uniform
var line_fit := {}         # scale / offset / outline, measured once

## Swaps the model's royal blue for the team's main colour and its gold for the
## second colour. Shading, stitching, skin, white and the facemask are untouched.
const RECOLOR_SHADER := """
shader_type spatial;
render_mode diffuse_toon, specular_toon, cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform bool has_normal = true;
uniform vec3 team_main : source_color = vec3(0.1, 0.22, 0.62);
uniform vec3 team_accent : source_color = vec3(0.95, 0.75, 0.15);

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	vec3 hsv = rgb2hsv(c);
	float db = abs(hsv.x - 0.661);
	db = min(db, 1.0 - db);
	float mb = (1.0 - smoothstep(0.05, 0.09, db)) * smoothstep(0.35, 0.55, hsv.y);
	float dg = abs(hsv.x - 0.105);
	float mg = (1.0 - smoothstep(0.035, 0.055, dg)) * smoothstep(0.55, 0.75, hsv.y) * smoothstep(0.12, 0.3, hsv.z);
	vec3 nb = team_main * clamp(hsv.z / 0.21, 0.0, 1.6);
	vec3 ng = team_accent * clamp(hsv.z / 0.97, 0.0, 1.2);
	c = mix(c, nb, mb);
	c = mix(c, ng, mg);
	ALBEDO = c;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	SPECULAR = 0.2;
	RIM = 0.12;
	if (has_normal) { NORMAL_MAP = texture(normal_tex, UV).rgb; }
}
"""


func load_lineman() -> void:
	var node := load_glb_scene(LINE_PATH)
	if node == null:
		return
	var ap := find_node_of(node, "AnimationPlayer") as AnimationPlayer
	if ap == null:
		return
	line_template = node as Node3D
	for nm in ap.get_animation_list():
		var low := String(nm).to_lower()
		if low.contains("block"):
			line_anims["block"] = nm
		elif low.contains("run"):
			line_anims["run"] = nm
		elif low.contains("walk"):
			line_anims["walk"] = nm
	if not line_anims.has("run"):
		line_template = null
		return
	# Meshy's blocking clip is an upright zombie-arm reach, so build real ones:
	# a low, wide stance, and a drive-and-punch block, keyed straight onto the bones
	var skel := find_node_of(node, "Skeleton3D") as Skeleton3D
	var lib := ap.get_animation_library("")
	if skel and lib:
		var run_anim := ap.get_animation(line_anims["run"])
		var prefix := String(run_anim.track_get_path(0)).split(":")[0]
		lib.add_animation("LineStance", make_line_clip(skel, prefix, false, 1.6))
		lib.add_animation("LineBlock", make_line_clip(skel, prefix, true, 0.9))
		lib.add_animation("LineCatch", make_catch_clip(skel, prefix))
		line_anims["catch"] = "LineCatch"
		lib.add_animation("LineTackle", make_pose_clip(skel, prefix, tackle_pose, 0.4))
		line_anims["tackle"] = "LineTackle"
		line_anims["block"] = "LineBlock"
		line_anims["idle"] = "LineStance"
	else:
		line_anims["idle"] = line_anims.get("block", line_anims["run"])
	line_anims["ready"] = line_anims["idle"]
	line_anims["jump"] = line_anims["idle"]
	for key in line_anims:
		ap.get_animation(line_anims[key]).loop_mode = Animation.LOOP_NONE if key in ["catch", "tackle"] else Animation.LOOP_LINEAR
	print("Lineman animations: ", line_anims)


func line_material(src: Material, main: Color, accent: Color, ms: float) -> ShaderMaterial:
	var key := main.to_html() + "|" + accent.to_html()
	if line_mats.has(key):
		return line_mats[key]
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = RECOLOR_SHADER
	sm.shader = sh
	if src is BaseMaterial3D:
		var b := src as BaseMaterial3D
		sm.set_shader_parameter("albedo_tex", b.albedo_texture)
		sm.set_shader_parameter("normal_tex", b.normal_texture)
		sm.set_shader_parameter("has_normal", b.normal_texture != null)
	sm.set_shader_parameter("team_main", main)
	sm.set_shader_parameter("team_accent", accent)
	sm.next_pass = outline_mat(0.02 / maxf(ms, 0.0001))
	line_mats[key] = sm
	return sm


## A lineman in your team's (or the opponent's) colours. Falls back to the
## standard figure if the model isn't in the project.
## Receivers, backs and corners: the lineman model, shorter and much slimmer.
func make_skill(jersey: Color, accent: Color, number: int, parent: Node3D = null) -> Dictionary:
	return make_lineman(jersey, accent, number, parent, 0.78, 0.93)


func make_lineman(jersey: Color, accent: Color, number: int, parent: Node3D = null, wide: float = 1.0, tall: float = 1.0) -> Dictionary:
	if line_template == null:
		return make_figure(jersey, accent, number, parent)
	var root := Node3D.new()
	(parent if parent else figures_root).add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var model := line_template.duplicate() as Node3D
	body.add_child(model)
	model.rotation_degrees.y = 90.0   # Meshy faces +Z; the game's forward is +X
	var meshes: Array = []
	collect_meshes(model, meshes)
	if line_fit.is_empty():
		var box_all := AABB()
		var first := true
		var inv := model.global_transform.affine_inverse()
		for mi in meshes:
			var mesh_i: MeshInstance3D = mi
			var bb: AABB = (inv * skinned_xform(mesh_i)) * mesh_i.get_aabb()
			box_all = bb if first else box_all.merge(bb)
			first = false
		var sc := PLAYER_HEIGHT * 1.06 / maxf(box_all.size.y, 0.001)   # big men
		line_fit = {"sc": sc, "y": -box_all.position.y * sc, "h": box_all.size.y * sc,
			"depth": maxf(absf(box_all.position.z), absf(box_all.end.z)) * sc}
	var sc_v: float = line_fit["sc"]
	# x = shoulder width, z = chest depth (before the 90° turn), y = height
	model.scale = Vector3(sc_v * wide, sc_v * tall, sc_v * wide)
	model.position.y = float(line_fit["y"]) * tall
	for mi in meshes:
		var mesh_i: MeshInstance3D = mi
		var ms := skinned_xform(mesh_i).basis.get_scale()
		for si in mesh_i.mesh.get_surface_count():
			mesh_i.set_surface_override_material(si, line_material(mesh_i.get_active_material(si), jersey, accent, maxf(ms.x, ms.y)))
	# Numbers on chest and back, riding on the chest bone so they follow his crouch
	var ap := find_node_of(model, "AnimationPlayer") as AnimationPlayer
	var skel0 := find_node_of(model, "Skeleton3D") as Skeleton3D
	var chest_bone := ""
	if skel0:
		for b in skel0.get_bone_count():
			if line_bone_short(skel0.get_bone_name(b)) == "Spine2":
				chest_bone = skel0.get_bone_name(b)
	if number >= 0 and chest_bone != "":
		var att := BoneAttachment3D.new()
		att.bone_name = chest_bone
		skel0.add_child(att)
		var gs := skel0.global_transform.basis.get_scale()
		var inner := Node3D.new()
		inner.scale = Vector3.ONE / Vector3(maxf(gs.x, 0.0001), maxf(gs.y, 0.0001), maxf(gs.z, 0.0001))
		att.add_child(inner)
		var k: float = line_fit["sc"]
		var kz := k * wide
		var ky := k * tall
		# offsets measured on the model (metres, before scaling): chest front / back at number height
		# Decals: painted onto the jersey so the numbers wrap the body instead of floating
		var tex := jersey_num_tex(number, Color.WHITE if jersey.get_luminance() < 0.6 else Color(0.08, 0.08, 0.1))
		var nw := 0.38 * kz * (0.85 if wide < 1.0 else 1.0)
		for front in [true, false]:
			var dc := Decal.new()
			dc.texture_albedo = tex
			dc.add_to_group("jersey_decal")
			dc.size = Vector3(nw, 0.4 * kz, nw * 0.8)
			dc.normal_fade = 0.45
			dc.upper_fade = 0.05
			dc.lower_fade = 0.05
			if front:
				dc.basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
				dc.position = Vector3(0.0, -0.16 * ky, 0.2 * kz)
			else:
				dc.basis = Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
				dc.position = Vector3(0.0, -0.10 * ky, -0.09 * kz)
			inner.add_child(dc)
	ap.play(line_anims["idle"])
	ap.seek(randf() * 1.5, true)
	var skel := find_node_of(model, "Skeleton3D") as Skeleton3D
	return {"root": root, "body": body, "ap": ap, "anim": "idle", "t": 0.0, "skel": skel, "anims": line_anims}


# ================================================================== PLAY NOW (menu shortcut)

## Straight onto the field: uses your saved career if there is one,
## otherwise a fresh running back (no intro, no town).
func play_now(lg: int = -1) -> void:
	exhibition = false
	var sv := save_info()
	if not sv.is_empty():
		for key in sv:
			if key in SAVE_KEYS:
				set(key, sv[key])
		convert_old_save(sv)
	else:
		start_career("RB")
	if lg >= 0 and lg != league_idx:
		# Exhibition in another league: a fresh season there, and nothing gets saved
		exhibition = true
		league_idx = lg
		init_season()
	in_camp = false
	los_line.visible = true
	center.hide()
	atmosphere_off()
	set_town_lighting(false)
	figures_root.visible = true
	set_controls(field_controls())
	set_music("theme", -12.0, 1.0)
	anime_banner("PLAY NOW!", Color(1.0, 0.85, 0.2))
	start_game()
	update_hud()


# ================================================================== FREE AGENCY + SCOUTING (Scout Ines Ortega in town)
# Three tabs: FREE AGENTS · OFFENSE (10), FREE AGENTS · DEFENSE (10), SCOUTING (one prospect per position).
# Free agents are long-term buys with gold. Scouting: scout one prospect between games to reveal his
# real ratings; after game 9 (end of the regular season) you draft one of them for free.

const SCOUT_POSITIONS := ["QB", "RB", "FB", "WR", "TE", "OL", "DL", "LB", "CB", "S"]
const HUB_TABS := ["FREE AGENTS · OFFENSE", "FREE AGENTS · DEFENSE", "SCOUTING"]

var scout_root: Control
var scout_sel := 0
var scout_tab := 0
var scout_say: Label
var scout_alert: Label3D
var scout_msg := ""
# saved
var scouted := {}            # prospect id -> true
var scout_points := 0        # one per game played; spend to scout a prospect
var draft_pending := false   # true after game 9 until you pick
var draft_class := 0         # which season's prospects are on the board
var drafted_ids := {}        # prospect ids you drafted


## Rating for any player (teammate, free agent or prospect) from id, position and level.
func rating_for(id: String, pos: String, lv: int, key: String) -> int:
	var base := 38 + absi(hash(id + key)) % 18
	var keys := pos_stats(pos)
	if keys.size() > 0 and String(keys[absi(hash(id)) % keys.size()][0]) == key:
		base += 8
	return clampi(int(round(float(base) + float(99 - base) * float(lv - 1) / 98.0)), 1, 99)


func ovr_for(id: String, pos: String, lv: int) -> int:
	var keys := pos_stats(pos)
	var tot := 0
	for k in keys:
		tot += rating_for(id, pos, lv, String(k[0]))
	return tot / maxi(keys.size(), 1)


func fa_level(q: Dictionary) -> int:
	return int(q.get("lvl", start_lv(int(q.get("lv", 1)))))


func fa_price(q: Dictionary) -> int:
	return 150 + fa_level(q) * 18


func fa_ovr(q: Dictionary) -> int:
	return ovr_for(String(q["id"]), String(q["pos"]), fa_level(q))


func fa_page(side: String) -> Array:
	var out: Array = []
	for q in FREE_AGENTS:
		if String(q.get("side", "O")) == side:
			out.append(q)
	return out


## This class of prospects: one per position, the same all season (seeded by the class year).
func prospects() -> Array:
	var cls := draft_class if draft_pending else season
	var rng := RandomNumberGenerator.new()
	rng.seed = 7700 + cls * 31
	var out: Array = []
	for pos in SCOUT_POSITIONS:
		var first: String = GEN_FIRST[rng.randi_range(0, GEN_FIRST.size() - 1)]
		var last: String = GEN_LAST[rng.randi_range(0, GEN_LAST.size() - 1)]
		var lv := rng.randi_range(4, 42) + (cls - 1) * 4
		var pid := "pros%d_%s" % [cls, pos]
		out.append({"id": pid, "name": "%s %s" % [first, last], "pos": pos, "num": rng.randi_range(2, 99),
			"lvl": clampi(lv, 1, 80), "college": ["Ironvale State", "Duskwood Tech", "Stormhold U", "Emberfall A&M",
			"Frostmere College", "Saltmarsh U", "Goldcrest State"][rng.randi_range(0, 6)]})
	return out


## Scouting depth for a prospect: 0 = never seen, 1-2 = partial reports, 3 = full report.
## Each scouting trip adds one level, so with ~1 trip per game you can only fully scout a few.
const SCOUT_MAX := 3


func scout_lv(id: String) -> int:
	if drafted_ids.has(id):
		return SCOUT_MAX
	var v: Variant = scouted.get(id, 0)
	if typeof(v) == TYPE_BOOL:
		return SCOUT_MAX if bool(v) else 0   # old saves: scouted once = fully scouted
	return clampi(int(v), 0, SCOUT_MAX)


func scout_pips(lv: int) -> String:
	var t := ""
	for i in SCOUT_MAX:
		t += "●" if i < lv else "○"
	return t


## The first look is often misleading: the range is centered off the truth and tightens each trip.
func prospect_range(q: Dictionary) -> Array:
	var o := fa_ovr(q)
	var lvl := scout_lv(String(q["id"]))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(q["id"]) + "bias")
	var bias := rng.randi_range(-12, 12)
	var w: int = [12, 7, 3, 0][lvl]
	var off := int(round(float(bias) * [1.0, 0.55, 0.2, 0.0][lvl]))
	return [clampi(o + off - w, 1, 99), clampi(o + off + w, 1, 99)]


func prospect_guess(q: Dictionary) -> String:
	if scout_lv(String(q["id"])) >= SCOUT_MAX:
		return str(fa_ovr(q))
	var r := prospect_range(q)
	return "%d-%d" % [int(r[0]), int(r[1])]


## Hidden ceiling, only revealed by the 3rd (full) scouting report. Drafted players start
## that many levels higher, so it pays to know who you're picking.
func prospect_pot(q: Dictionary) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(q["id"]) + "potential")
	var r := rng.randf()
	return "A" if r < 0.15 else ("B" if r < 0.45 else ("C" if r < 0.8 else "D"))


func pot_bonus(p: String) -> int:
	return {"A": 12, "B": 7, "C": 3, "D": 0}.get(p, 0)


func pot_col(p: String) -> Color:
	return {"A": Color(1.0, 0.82, 0.25), "B": Color(0.45, 1.0, 0.55), "C": Color(0.55, 0.8, 1.0), "D": Color(0.7, 0.7, 0.75)}.get(p, Color.WHITE)


func stat_label(pos: String, key: String) -> String:
	for k in pos_stats(pos):
		if String(k[0]) == key:
			return String(k[2]).to_lower()
	return key


## His best stat: what the first scouting trip tells you.
func prospect_best_stat(q: Dictionary) -> String:
	var best := ""
	var bv := -1
	for k in pos_stats(String(q["pos"])):
		var v := rating_for(String(q["id"]), String(q["pos"]), fa_level(q), String(k[0]))
		if v > bv:
			bv = v
			best = String(k[0])
	return best


func hub_rows() -> Array:
	match scout_tab:
		0:
			return fa_page("O")
		1:
			return fa_page("D")
	return prospects()


func close_scout() -> void:
	if scout_root:
		scout_root.queue_free()
	scout_root = null
	state = "town"
	dialog_label.hide()
	update_scout_alert()


func scout_move(d: int) -> void:
	var n := maxi(hub_rows().size(), 1)
	scout_sel = clampi(scout_sel + d, 0, n - 1)
	show_scout_screen("")


func scout_tab_move(d: int) -> void:
	scout_tab = (scout_tab + d + HUB_TABS.size()) % HUB_TABS.size()
	scout_sel = 0
	scout_msg = ""
	show_scout_screen("")


## Who on your team this player would push for a starting job.
func need_text(pos: String, lv: int) -> Array:   # [text, is_upgrade]
	var slots: Array = []
	for g in DEPTH_GROUPS:
		if String(g["pos"]) == pos:
			slots = g["slots"]
	if slots.is_empty():
		return ["Adds depth at %s" % pos, false]
	var worst_slot := ""
	var worst_lv := 999
	var worst_name := ""
	for sl in slots:
		var pid := String(lineup.get(sl, ""))
		if pid == "":
			continue
		var plv := level if pid == "you" else mate_lvl(pid)
		if plv < worst_lv:
			worst_lv = plv
			worst_slot = String(sl)
			worst_name = String(player_info(pid)["name"])
	if worst_slot != "" and lv > worst_lv:
		return ["Upgrade over %s: %s (Lv %d)" % [worst_slot, worst_name, worst_lv], true]
	return ["Backup at %s" % pos, false]


## Enter / click on a row: sign a free agent, scout a prospect, or draft one.
func scout_act(i: int) -> void:
	var rows := hub_rows()
	if i < 0 or i >= rows.size():
		return
	scout_sel = i
	var q: Dictionary = rows[i]
	var id := String(q["id"])
	if scout_tab < 2:
		if signed.has(id):
			scout_msg = "%s is already on your team." % q["name"]
		elif not recruit_ready(q):
			scout_msg = "%s wants to see you %s first (%d / %d)." % [q["name"], fa_goal_text(q).to_lower(), mini(fa_progress(q), int(q["target"])), int(q["target"])]
		else:
			signed[id] = true
			roster.append({"id": id, "name": q["name"], "pos": q["pos"], "num": q["num"], "lv": 1})
			mate_lv[id] = fa_level(q)
			anime_banner("SIGNED: %s!" % String(q["name"]).to_upper(), Color(1.0, 0.85, 0.2))
			flash_rect.color = Color(1.0, 0.9, 0.6, 0.45)
			play_sfx("roar", 0.1, -12.0)
			scout_msg = "Done deal! %s is on your bench: start him in the Depth Chart (M)." % q["name"]
			update_hud()
	else:
		if drafted_ids.has(id):
			scout_msg = "%s is already on your team." % q["name"]
		elif draft_pending:
			draft_pending = false
			drafted_ids[id] = true
			roster.append({"id": id, "name": q["name"], "pos": q["pos"], "num": q["num"], "lv": 1})
			mate_lv[id] = mini(fa_level(q) + pot_bonus(prospect_pot(q)), MAX_MATE_LEVEL)
			scouted[id] = SCOUT_MAX
			anime_banner("DRAFTED: %s!" % String(q["name"]).to_upper(), Color(0.5, 1.0, 0.6))
			flash_rect.color = Color(0.7, 1.0, 0.7, 0.45)
			play_sfx("roar", 0.1, -10.0)
			scout_msg = "Welcome to Hearthfield, %s! He's on your bench (M to start him)." % q["name"]
		elif scout_lv(id) >= SCOUT_MAX:
			scout_msg = "We know everything about %s already. Spend your trips on someone else." % q["name"]
		elif scout_points <= 0:
			scout_msg = "No scouting trips left. You get one after every game. Choose who to watch carefully!"
		else:
			scout_points -= 1
			var nl := scout_lv(id) + 1
			scouted[id] = nl
			flash_rect.color = Color(0.6, 0.85, 1.0, 0.35)
			play_sfx("chime", 0.05, -6.0)
			match nl:
				1:
					var bs := prospect_best_stat(q)
					scout_msg = "First look at %s: somewhere around OVR %s. His best trait is %s. Could be off though; one game is one game." % [
						q["name"], prospect_guess(q), stat_label(String(q["pos"]), bs)]
				2:
					scout_msg = "Second trip on %s: OVR %s, and I've got his full stat sheet now. One more look and I'll know his ceiling." % [q["name"], prospect_guess(q)]
				_:
					var pt := prospect_pot(q)
					scout_msg = "Full report on %s: OVR %d, POTENTIAL %s. %s" % [q["name"], fa_ovr(q), pt,
						{"A": "That's a future star. Draft him!", "B": "He's going to grow into a good one.", "C": "He's about what you see.", "D": "He's close to his ceiling already."}[pt]]
	show_scout_screen("")
	update_scout_alert()


func show_scout_screen(_msg: String) -> void:
	if scout_root:
		scout_root.queue_free()
	dialog_label.hide()
	var vp := get_viewport().get_visible_rect().size
	scout_root = Control.new()
	scout_root.size = vp
	ui_layer.add_child(scout_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.06, 0.93)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scout_root.add_child(dim)
	var rows := hub_rows()
	scout_sel = clampi(scout_sel, 0, maxi(rows.size() - 1, 0))
	var W := minf(1180.0, vp.x - 60.0)
	var x0 := (vp.x - W) * 0.5
	var y := 22.0
	var title := ui_label("FREE AGENCY" if scout_tab < 2 else "SCOUTING", 40, Color.WHITE, head_font, 6)
	title.position = Vector2(x0, y)
	scout_root.add_child(title)
	var right := ui_label("HIT THE GOAL, HE SIGNS FOR FREE" if scout_tab < 2 else "SCOUTING TRIPS: %d     %s" % [scout_points,
		"DRAFT IS OPEN: PICK ONE!" if draft_pending else "Draft opens after game 9"], 18, GOLD_TXT, italic_font, 5)
	right.size = Vector2(600, 30)
	right.position = Vector2(x0 + W - 600, y + 14)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	scout_root.add_child(right)
	y += 54
	var rule := ColorRect.new()
	rule.color = Color(0.7, 0.12, 0.14)
	rule.size = Vector2(W, 2)
	rule.position = Vector2(x0, y)
	scout_root.add_child(rule)
	y += 10
	# Tabs
	var tx := x0
	for ti in HUB_TABS.size():
		var on := ti == scout_tab
		var tb := slant(Color(0.62, 0.07, 0.09) if on else Color(0.09, 0.1, 0.14), Color(0.4, 0.04, 0.06) if on else Color(0.06, 0.07, 0.1),
			Vector2(280, 36), false, 10.0, Color.WHITE if on else Color(0.3, 0.32, 0.38), 1.5)
		tb.position = Vector2(tx, y)
		tb.mouse_filter = Control.MOUSE_FILTER_STOP
		scout_root.add_child(tb)
		var tl := ui_label(String(HUB_TABS[ti]), 15, Color.WHITE if on else Color(0.6, 0.64, 0.74), italic_font, 3)
		tl.size = Vector2(280, 36)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tb.add_child(tl)
		var tidx := ti
		var tclick := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				scout_tab = tidx
				scout_sel = 0
				scout_msg = ""
				show_scout_screen("")
		tb.gui_input.connect(tclick)
		tx += 292
	var hint_tab := ui_label("◄ A / D ►", 14, Color(0.6, 0.64, 0.74), null, 3)
	hint_tab.position = Vector2(tx + 8, y + 9)
	scout_root.add_child(hint_tab)
	y += 48
	# Featured player banner
	if not rows.is_empty():
		var q: Dictionary = rows[scout_sel]
		var id := String(q["id"])
		var slv := SCOUT_MAX if scout_tab < 2 else scout_lv(id)
		var known := slv >= SCOUT_MAX
		var best_k := prospect_best_stat(q) if scout_tab >= 2 else ""
		var lv := fa_level(q)
		var gtex := GradientTexture2D.new()
		var grad := Gradient.new()
		grad.set_color(0, Color(0.95, 0.78, 0.25) if scout_tab < 2 else Color(0.35, 0.75, 1.0))
		grad.set_color(1, Color(0.12, 0.13, 0.17))
		gtex.gradient = grad
		gtex.width = 256
		gtex.height = 8
		var fsb := StyleBoxTexture.new()
		fsb.texture = gtex
		var feat := Panel.new()
		feat.add_theme_stylebox_override("panel", fsb)
		feat.size = Vector2(W, 120)
		feat.position = Vector2(x0, y)
		feat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scout_root.add_child(feat)
		var face := TextureRect.new()
		face.texture = face_tex(id)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		face.size = Vector2(100, 100)
		face.position = Vector2(14, 10)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		feat.add_child(face)
		var nm := ui_label(String(q["name"]).to_upper(), 32, Color.WHITE, head_font, 8)
		nm.position = Vector2(130, 8)
		feat.add_child(nm)
		var meta_t := ""
		if scout_tab < 2:
			meta_t = "%s  #%d     LV %d     OVR %d     GOAL: %s  (%d / %d)" % [q["pos"], int(q["num"]), lv, fa_ovr(q), fa_goal_text(q).to_upper(),
				mini(fa_progress(q), int(q["target"])), int(q["target"])]
		else:
			meta_t = "%s  #%d     %s     %s" % [q["pos"], int(q["num"]), String(q["college"]).to_upper(),
				("LV %d     OVR %d     POTENTIAL %s     SCOUTED %s" % [lv, fa_ovr(q), prospect_pot(q), scout_pips(slv)]) if known
				else ("SCOUT REPORT: OVR %s     SCOUTED %s" % [prospect_guess(q), scout_pips(slv)])]
		var meta := ui_label(meta_t, 16, Color(0.75, 0.88, 1.0), italic_font, 4)
		meta.position = Vector2(132, 48)
		feat.add_child(meta)
		var sx := 132.0
		for k in pos_stats(String(q["pos"])):
			var val := rating_for(id, String(q["pos"]), lv, String(k[0]))
			var seen := slv >= 2 or (slv == 1 and String(k[0]) == best_k)
			var sl := ui_label("%s  %s" % [String(k[2]).to_upper(), str(val) if seen else "??"], 11, Color(0.88, 0.9, 0.96), null, 3)
			sl.position = Vector2(sx, 76)
			feat.add_child(sl)
			var pb := ui_bar(rating_col(val) if seen else Color(0.35, 0.38, 0.45), 130, 6)
			pb.max_value = 99
			pb.value = val if seen else 0
			pb.position = Vector2(sx, 96)
			feat.add_child(pb)
			sx += 150
		var nd: Array = need_text(String(q["pos"]), lv)
		var ndl := ui_label(String(nd[0]) if slv >= 2 else "Scout him %s to see where he fits" % ("twice" if slv == 0 else "again"), 14, Color(0.5, 0.95, 0.6) if (slv >= 2 and bool(nd[1])) else Color(0.75, 0.78, 0.88), null, 4)
		ndl.size = Vector2(360, 24)
		ndl.position = Vector2(W - 380, 14)
		ndl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		feat.add_child(ndl)
		y += 128
	# Column header
	var cols: Array = [["#", 50.0], ["NAME", 300.0] if scout_tab < 2 else ["NAME", 330.0], ["POS", 70.0], ["LV", 70.0], ["OVR", 110.0]]
	cols.append_array([["GOAL", 360.0], ["STATUS", W - 990.0]] if scout_tab < 2 else [["COLLEGE", 200.0], ["STATUS", W - 830.0]])
	var hb := ColorRect.new()
	hb.color = Color(0.62, 0.64, 0.68)
	hb.size = Vector2(W, 26)
	hb.position = Vector2(x0, y)
	scout_root.add_child(hb)
	var cx := 0.0
	for c in cols:
		var hl := ui_label(String(c[0]), 14, Color(0.08, 0.09, 0.12), head_font, 0)
		hl.size = Vector2(float(c[1]), 26)
		hl.position = Vector2(cx, 0)
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if String(c[0]) in ["NAME", "COLLEGE", "STATUS", "GOAL"] else HORIZONTAL_ALIGNMENT_CENTER
		hb.add_child(hl)
		cx += float(c[1])
	y += 28
	var rh := clampf((vp.y - y - 96.0) / 10.0, 26.0, 36.0)
	for i in rows.size():
		var q2: Dictionary = rows[i]
		var id2 := String(q2["id"])
		var sel := i == scout_sel
		var on_team := signed.has(id2) or drafted_ids.has(id2)
		var slv2 := SCOUT_MAX if scout_tab < 2 else scout_lv(id2)
		var known2 := slv2 >= SCOUT_MAX
		var row := ColorRect.new()
		row.color = Color(0.62, 0.07, 0.09) if sel else (Color(0.07, 0.1, 0.18) if i % 2 == 0 else Color(0.05, 0.065, 0.11))
		row.size = Vector2(W, rh - 2)
		row.position = Vector2(x0, y)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		scout_root.add_child(row)
		var dimc := Color(0.55, 0.58, 0.65) if on_team and not sel else Color.WHITE
		var status := ""
		var scol := Color.WHITE
		var lv2 := fa_level(q2)
		if scout_tab < 2:
			if on_team:
				status = "SIGNED"
				scol = Color(0.9, 0.35, 0.3)
			elif recruit_ready(q2):
				status = "READY TO SIGN!"
				scol = GOLD_TXT
			else:
				status = "%d / %d" % [mini(fa_progress(q2), int(q2["target"])), int(q2["target"])]
				scol = Color(0.6, 0.65, 0.78)
		else:
			if on_team:
				status = "DRAFTED"
				scol = Color(0.5, 1.0, 0.6)
			elif draft_pending:
				status = ("DRAFT  POT " + prospect_pot(q2)) if known2 else ("DRAFT  " + scout_pips(slv2))
				scol = Color(0.5, 1.0, 0.6)
			elif known2:
				status = "%s  POT %s" % [scout_pips(slv2), prospect_pot(q2)]
				scol = pot_col(prospect_pot(q2))
			elif slv2 > 0:
				status = scout_pips(slv2) + ("  SCOUT AGAIN" if scout_points > 0 else "")
				scol = Color(0.45, 0.8, 1.0)
			else:
				status = scout_pips(0) + ("  SCOUT (1 TRIP)" if scout_points > 0 else "")
				scol = GOLD_TXT if scout_points > 0 else Color(0.6, 0.65, 0.78)
		var cells: Array = [str(i + 1), String(q2["name"]), String(q2["pos"]), str(lv2) if known2 else "?",
			prospect_guess(q2) if scout_tab >= 2 else str(fa_ovr(q2))]
		if scout_tab < 2:
			cells.append_array([fa_goal_text(q2), status])
		else:
			cells.append_array([String(q2["college"]), status])
		cx = 0.0
		for ci in cols.size():
			var txt := String(cells[ci])
			var col := dimc
			if ci == 4:
				col = (rating_col(fa_ovr(q2)) if known2 else Color(0.7, 0.72, 0.8)) if not sel else Color.WHITE
			elif ci == cols.size() - 1:
				col = scol if not sel else Color.WHITE
			elif ci == 5 and scout_tab < 2:
				col = GOLD_TXT if not sel else Color.WHITE
			var cl := ui_label(txt, 17, col, italic_font, 3)
			cl.size = Vector2(float(cols[ci][1]), rh - 2)
			cl.position = Vector2(cx + (6.0 if String(cols[ci][0]) in ["NAME", "COLLEGE", "STATUS", "GOAL"] else 0.0), 0)
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if String(cols[ci][0]) in ["NAME", "COLLEGE", "STATUS", "GOAL"] else HORIZONTAL_ALIGNMENT_CENTER
			cl.clip_text = true
			row.add_child(cl)
			cx += float(cols[ci][1])
		var idx := i
		var rclick := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if scout_sel == idx:
					scout_act(idx)
				else:
					scout_sel = idx
					show_scout_screen("")
		row.gui_input.connect(rclick)
		y += rh
	# Ines + message + footer
	var say := scout_msg
	if say == "":
		if scout_tab < 2:
			say = "These are the big names. They won't take your money. They want to see what you can do. Hit their goal and they're yours."
		elif draft_pending:
			say = "Season's over. Draft day! Pick ONE prospect. Scouted guys are a safer bet."
		else:
			say = "You get one scouting trip per game. Each player can be watched up to 3 times: the more we look, the truer the read. Choose wisely; after game 9 you pick one."
	scout_say = ui_label("INES ORTEGA:  \"%s\"" % say, 15, Color(0.95, 0.9, 0.75), italic_font, 4)
	var ssh := wrap_label(scout_say, W)
	scout_say.position = Vector2(x0, vp.y - 38 - ssh)
	scout_root.add_child(scout_say)
	var foot := ui_label("A / D  page     W / S  player     ENTER  %s     E  leave" % ("sign (when his goal is done)" if scout_tab < 2 else ("draft" if draft_pending else "scout")),
		14, Color(0.6, 0.66, 0.8), null, 3)
	foot.position = Vector2(x0, vp.y - 34)
	scout_root.add_child(foot)


## A red "!" over the Scout in town when there's something to do there.
func update_scout_alert() -> void:
	if scout_alert == null:
		return
	var any := draft_pending or (scout_points > 0 and not in_camp)
	for q in FREE_AGENTS:
		if recruit_ready(q):
			any = true
	scout_alert.visible = any


# ================================================================== PRACTICE FIELD (Weight Room + Drills in one place)
# Styled like the Scout's Office report.

var prac_root: Control
var prac_sel := 0
var prac_msg := ""
const PRAC_ROWS := [
	["WEIGHT ROOM", "train", "+1 STAT POINT", "Lift with the team. Spend the point in Build Player (P) to raise a stat."],
	["PRACTICE DRILLS", "practice", "+60 XP  •  +10% STATS NEXT GAME", "Run plays with the starters. The game-day boost stacks up to +30%."],
]


func open_practice() -> void:
	state = "practice_menu"
	moves_label.hide()
	prac_msg = ""
	tips_seen["practice_seen"] = true
	show_practice()


func close_practice() -> void:
	if prac_root:
		prac_root.queue_free()
	prac_root = null
	state = "town"
	hub_dirty = true


func practice_input(k: int) -> void:
	match k:
		KEY_W, KEY_UP:
			prac_sel = (prac_sel - 1 + PRAC_ROWS.size()) % PRAC_ROWS.size()
			prac_msg = ""
			show_practice()
		KEY_S, KEY_DOWN:
			prac_sel = (prac_sel + 1) % PRAC_ROWS.size()
			prac_msg = ""
			show_practice()
		KEY_1, KEY_2:
			practice_act(k - KEY_1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			practice_act(prac_sel)
		KEY_E, KEY_ESCAPE, KEY_Q:
			close_practice()


func practice_act(i: int) -> void:
	if i < 0 or i >= PRAC_ROWS.size():
		return
	prac_sel = i
	if energy <= 0:
		prac_msg = "You're out of energy for this week. Play your next game and it refills to %d." % MAX_ENERGY
		play_sfx("buzz", 0.05, -10.0)
	else:
		var kind := String(PRAC_ROWS[i][1])
		do_activity(kind)
		if kind == "train":
			prac_msg = "Good lift. You've got a stat point: spend it in Build Player (P). %d energy left." % energy
		else:
			prac_msg = "Sharp work. That carries over to Saturday. %d energy left." % energy
	show_practice()


func show_practice() -> void:
	if prac_root:
		prac_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	prac_root = Control.new()
	prac_root.size = vp
	ui_layer.add_child(prac_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.06, 0.95)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prac_root.add_child(dim)
	var W := minf(1180.0, vp.x - 60.0)
	var x0 := (vp.x - W) * 0.5
	var y := 22.0
	var title := ui_label("PRACTICE FIELD", 40, Color.WHITE, head_font, 6)
	title.position = Vector2(x0, y)
	prac_root.add_child(title)
	var pips := ""
	for e in MAX_ENERGY:
		pips += ("■ " if e < energy else "□ ")
	var right := ui_label("ENERGY  %s %d/%d     1 ENERGY PER SESSION" % [pips, energy, MAX_ENERGY], 18, GOLD_TXT, italic_font, 5)
	right.size = Vector2(640, 30)
	right.position = Vector2(x0 + W - 640, y + 14)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prac_root.add_child(right)
	y += 54
	var rule := ColorRect.new()
	rule.color = Color(0.7, 0.12, 0.14)
	rule.size = Vector2(W, 2)
	rule.position = Vector2(x0, y)
	prac_root.add_child(rule)
	y += 14
	# Featured session banner
	var r: Array = PRAC_ROWS[prac_sel]
	var gtex := GradientTexture2D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.55, 0.25) if prac_sel == 0 else Color(0.35, 0.9, 0.55))
	grad.set_color(1, Color(0.12, 0.13, 0.17))
	gtex.gradient = grad
	gtex.width = 256
	gtex.height = 8
	var fsb := StyleBoxTexture.new()
	fsb.texture = gtex
	var feat := Panel.new()
	feat.add_theme_stylebox_override("panel", fsb)
	feat.size = Vector2(W, 120)
	feat.position = Vector2(x0, y)
	feat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prac_root.add_child(feat)
	var face := TextureRect.new()
	face.texture = face_tex("coach")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.size = Vector2(100, 100)
	face.position = Vector2(14, 10)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feat.add_child(face)
	var nm := ui_label(String(r[0]), 32, Color.WHITE, head_font, 8)
	nm.position = Vector2(130, 8)
	feat.add_child(nm)
	var meta := ui_label("COST: 1 ENERGY     REWARD: %s" % String(r[2]), 16, Color(0.75, 0.88, 1.0), italic_font, 4)
	meta.position = Vector2(132, 48)
	feat.add_child(meta)
	var info := ui_label(String(r[3]), 14, Color(0.88, 0.9, 0.96), null, 3)
	info.position = Vector2(132, 78)
	info.size = Vector2(W - 160, 24)
	info.clip_text = true
	feat.add_child(info)
	var now := ui_label("YOU NOW:  %d stat point%s  •  prep boost +%d%%" % [points, "" if points == 1 else "s", int(round(prep_bonus * 100.0))],
		14, Color(0.75, 0.78, 0.88), null, 4)
	now.size = Vector2(380, 24)
	now.position = Vector2(W - 400, 14)
	now.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	feat.add_child(now)
	y += 132
	# Column header
	var cols: Array = [["#", 50.0], ["SESSION", 300.0], ["COST", 150.0], ["REWARD", 420.0], ["STATUS", W - 920.0]]
	var hb := ColorRect.new()
	hb.color = Color(0.62, 0.64, 0.68)
	hb.size = Vector2(W, 26)
	hb.position = Vector2(x0, y)
	prac_root.add_child(hb)
	var cx := 0.0
	for c in cols:
		var hl := ui_label(String(c[0]), 14, Color(0.08, 0.09, 0.12), head_font, 0)
		hl.size = Vector2(float(c[1]), 26)
		hl.position = Vector2(cx + (6.0 if String(c[0]) != "#" else 0.0), 0)
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if String(c[0]) == "#" else HORIZONTAL_ALIGNMENT_LEFT
		hb.add_child(hl)
		cx += float(c[1])
	y += 28
	for i in PRAC_ROWS.size():
		var pr: Array = PRAC_ROWS[i]
		var sel := i == prac_sel
		var row := ColorRect.new()
		row.color = Color(0.62, 0.07, 0.09) if sel else (Color(0.07, 0.1, 0.18) if i % 2 == 0 else Color(0.05, 0.065, 0.11))
		row.size = Vector2(W, 40)
		row.position = Vector2(x0, y)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		prac_root.add_child(row)
		var ready := energy > 0
		var cells := [str(i + 1), String(pr[0]), "1 ENERGY", String(pr[2]), "READY" if ready else "NO ENERGY"]
		cx = 0.0
		for ci in cols.size():
			var col := Color.WHITE
			if not sel:
				if ci == 4:
					col = GOLD_TXT if ready else Color(0.9, 0.4, 0.35)
				elif ci == 3:
					col = Color(0.5, 0.95, 0.6)
			var cl := ui_label(String(cells[ci]), 17, col, italic_font, 3)
			cl.size = Vector2(float(cols[ci][1]), 38)
			cl.position = Vector2(cx + (6.0 if ci > 0 else 0.0), 0)
			cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if ci == 0 else HORIZONTAL_ALIGNMENT_LEFT
			cl.clip_text = true
			row.add_child(cl)
			cx += float(cols[ci][1])
		var idx := i
		var rclick := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if prac_sel == idx:
					practice_act(idx)
				else:
					prac_sel = idx
					prac_msg = ""
					show_practice()
		row.gui_input.connect(rclick)
		y += 42
	# How energy works
	y += 16
	var how := ui_label("HOW ENERGY WORKS", 16, Color(1.0, 0.5, 0.45), italic_font, 3)
	how.position = Vector2(x0, y)
	prac_root.add_child(how)
	var howt := ui_label("•  You get %d energy every week.\n•  Every session here costs 1 energy. Pick the one you need: a stat point, or XP and a boost for the next game.\n•  Energy refills after every game, so use it all before you head to the Stadium." % MAX_ENERGY,
		15, Color(0.82, 0.85, 0.92), null, 3)
	howt.position = Vector2(x0 + 4, y + 26)
	prac_root.add_child(howt)
	# Coach + footer
	var say := prac_msg
	if say == "":
		say = "You've got %d energy left this week. Each session costs one. Lift for a stat point, or run drills for XP and an edge on game day." % energy \
			if energy > 0 else "That's all your energy for the week. Go win a game and we'll get back at it."
	var cs := ui_label("COACH STONE:  \"%s\"" % say, 16, Color(0.95, 0.9, 0.75), italic_font, 4)
	var csh := wrap_label(cs, W)
	cs.position = Vector2(x0, vp.y - 40 - csh)
	prac_root.add_child(cs)
	var foot := ui_label("W / S  session     ENTER or 1 / 2  train     E  leave", 14, Color(0.6, 0.66, 0.8), null, 3)
	foot.position = Vector2(x0, vp.y - 34)
	prac_root.add_child(foot)


# ================================================================== HEARTHFIELD CAMPUS MAP (replaces walking around town)
# A menu-driven hub: pick a place on the map instead of running to it.

var hub_root: Control
var hub_map: Control
var hub_hits: Array = []      # [Rect2 on screen, Callable] for mouse clicks on the map screen
var hub_focus := "map"        # "map" or "menu" (Tab switches)
var hub_menu_sel := 0
const HUB_MENU := [["CAMPUS MAP", "MAP"], ["LOCKER ROOM", "LOCKER"], ["GEAR", "GEAR"], ["BONDS", "BONDS"], ["BUILD PLAYER  (P)", "BUILD"],
	["SKILL TREE  (T)", "TREE"], ["STATS & STANDINGS  (K)", "STATS"], ["SAVE GAME", "SAVE"], ["SETTINGS  (Esc)", "SETTINGS"], ["SAVE & EXIT", "EXIT"]]
var hub_sel := "stadium"
var hub_dirty := true
var locker_root: Control
var locker_sel := 0
var gear_root: Control
var gear_sel := 0
var back_to_locker := false


## Every place on the map: [key, title, subtitle, pos (fractions of the map), kind, color, badge]
func hub_spots() -> Array:
	var out: Array = []
	var scout_badge := "!" if (draft_pending or scout_points > 0 or ready_recruits() > 0) else ""
	out.append({"key": "stadium", "title": "STADIUM", "sub": "Next: " + hub_next_short(), "pos": Vector2(0.5, 0.14), "kind": "stadium", "gold": true})
	out.append({"key": "practice", "title": "PRACTICE FIELD", "sub": "Lift · Drills · 1 Energy each", "pos": Vector2(0.85, 0.3), "kind": "field",
		"badge": "!" if energy > 0 and hub_stage() == 1 else ""})
	out.append({"key": "drills", "title": "PROVING GROUNDS", "sub": "Mini-games · 1 Energy", "pos": Vector2(0.36, 0.37), "kind": "house", "col": Color(0.45, 0.3, 0.55)})
	if interview_done:
		out.append({"key": "herald", "title": "HERALD OFFICE", "sub": "Kira · Hang out", "pos": Vector2(0.64, 0.37), "kind": "house", "col": Color(0.2, 0.42, 0.45),
			"badge": "♥" if can_hang("kira") else ""})
	out.append({"key": "locker", "title": "LOCKER ROOM", "sub": "Teammates · Depth Chart", "pos": Vector2(0.24, 0.56), "kind": "house", "col": Color(0.55, 0.15, 0.18)})
	out.append({"key": "scout", "title": "SCOUT'S OFFICE", "sub": "Free Agents · Draft", "pos": Vector2(0.76, 0.56), "kind": "house", "col": Color(0.2, 0.38, 0.5), "badge": scout_badge})
	if park_done:
		out.append({"key": "bakery", "title": "ROSA'S BAKERY", "sub": "Rosa · Hang out", "pos": Vector2(0.11, 0.8), "kind": "house", "col": Color(0.6, 0.3, 0.35),
			"badge": "♥" if can_hang("rosa") else ""})
	out.append({"key": "mug", "title": "GOLDEN MUG", "sub": "Work a shift · +%d gold" % work_pay(), "pos": Vector2(0.33, 0.83), "kind": "house", "col": Color(0.55, 0.38, 0.15)})
	out.append({"key": "hall", "title": "HALL OF FAME", "sub": "%d trophies" % trophies.size(), "pos": Vector2(0.5, 0.92), "kind": "house", "col": Color(0.5, 0.42, 0.2)})
	out.append({"key": "shop", "title": "GEAR SHOP", "sub": "Buy gear", "pos": Vector2(0.67, 0.83), "kind": "house", "col": Color(0.25, 0.3, 0.55)})
	out.append({"key": "park", "title": "PARK", "sub": "Goku · Pet" + ("" if goku_petted else " · ♥ +15"), "pos": Vector2(0.89, 0.8), "kind": "park",
		"badge": "♥" if not goku_petted else ""})
	if rival_here():
		out.append({"key": "rival", "title": "RIVAL", "sub": String(rival.get("name", "")), "pos": Vector2(0.78, 0.13), "kind": "house", "col": Color(0.55, 0.1, 0.1), "badge": "!"})
	return out


func rival_here() -> bool:
	return not rival.is_empty() and not in_camp and playoff_stage == "" and week + 1 < GAMES_PER_SEASON and my_opponent(week + 1) == rival_team


func hub_next_short() -> String:
	if in_camp:
		return "Week 1 vs " + opponent_name().split(" ")[1]
	if playoff_stage == "" and week + 1 < GAMES_PER_SEASON:
		var nm := String(league_teams[my_opponent(week + 1)]["name"]).split(" ")
		return "Week %d vs %s" % [week + 2, nm[nm.size() - 1]]
	return "Season wrap-up" if playoff_stage == "" else "Playoffs"


func hub_spot(key: String) -> Dictionary:
	for s in hub_spots():
		if String(s["key"]) == key:
			return s
	return {}


func hub_desc(key: String) -> String:
	match key:
		"stadium":
			return "Head out for the next game: %s." % next_game_label()
		"train":
			return "Lift with the team. Spend 1 energy for +1 stat point. Energy %d/%d." % [energy, MAX_ENERGY]
		"practice":
			return "Weight Room (+1 stat point) or Drills (+60 XP, +10%% stats next game). Each costs 1 energy. Energy %d/%d." % [energy, MAX_ENERGY]
		"drills":
			return "Mini-games for XP and rewards. 1 energy each."
		"herald":
			return "Kira Lane's office at the Hearthfield Herald. Hang out to build your bond."
		"locker":
			return "Your teammates hang out here. Talk to them, upgrade them, set the depth chart and build team chemistry."
		"scout":
			return "Ines Ortega: free agents (hit their goals and they sign), scouting trips and the draft."
		"bakery":
			return "Rosa's bakery on Main Street. She always has a cinnamon roll and a pep talk waiting."
		"mug":
			return "Work a shift for %d gold. 1 energy." % work_pay()
		"hall":
			return "Your trophies and awards so far."
		"shop":
			return "Buy cleats, gloves, helmets and more. Gold: %d." % gold
		"park":
			return "Goku's favorite place. Pet him for a small boost next game and bond with him."
		"rival":
			return "Your rival is in town before your rivalry game."
	return ""


func hub_waiting() -> Array:
	var w: Array = []
	if draft_pending:
		w.append("DRAFT DAY: pick a prospect at the Scout's Office")
	if scout_points > 0 and spot_open("scout"):
		w.append("%d scouting trip%s available" % [scout_points, "" if scout_points == 1 else "s"])
	if ready_recruits() > 0:
		w.append("%d free agent%s ready to sign" % [ready_recruits(), "" if ready_recruits() == 1 else "s"])
	for id in ["rosa", "kira"]:
		if bond_known(id) and can_hang(id) and menu_open("BONDS"):
			w.append("%s: hang out ready" % String(BOND_CHARS[id]["name"]).split(" ")[0])
	if points > 0:
		w.append("%d stat point%s to spend (P)" % [points, "" if points == 1 else "s"])
	if tree_points > 0:
		w.append("%d skill point%s to spend (T)" % [tree_points, "" if tree_points == 1 else "s"])
	if energy > 0:
		w.append("%d energy left this week" % energy)
	return w


func hub_objective() -> String:
	if hub_stage() == 0:
		return "Head to the Stadium for training camp."
	if hub_stage() == 1:
		return "Use your energy at the Practice Field, then play Week 1 at the Stadium."
	var nu := hub_new_unlock()
	if not nu.is_empty():
		return "New: the %s is open. Check it out!" % title_case(String(nu[2]))
	if in_camp:
		return "Meet your teammates in the Locker Room, then head to the Stadium."
	if playoff_stage != "":
		return "Win the playoffs and claim the %s title." % String(LEAGUES[league_idx]["name"])
	return "Finish top 3 in the %s to make the playoffs and move up a league." % String(LEAGUES[league_idx]["name"])


func update_hub() -> void:
	var show_it := state == "town" and not in_drill_now()
	if back_to_locker and state == "town":
		back_to_locker = false
		open_locker()
		return
	if not show_it:
		if hub_root and hub_root.visible:
			hub_root.visible = false
			hub_dirty = true
		return
	if hub_root == null or hub_dirty or not hub_root.visible:
		build_hub()


func in_drill_now() -> bool:
	return drill_kind != ""


# ---- Opening up the campus a little at a time
# Stage 0: brand new career, only the Stadium (training camp) is open.
# Stage 1: camp done: the Practice Field (and Locker Room) open before your first game.
# Stage 2: after game 1: the Scout's Office opens.
# Stage 3: after game 2: everything.
var camp_played := true   # false between the tutorial and training camp (saved)
const HUB_SLATE := Color(0.085, 0.095, 0.12, 0.97)
const HUB_SLATE2 := Color(0.055, 0.062, 0.08, 0.97)
const HUB_EDGE := Color(0.24, 0.26, 0.31)
const HUB_RED := Color(0.86, 0.16, 0.16)


func hub_stage() -> int:
	if in_camp and not camp_played:
		return 0
	if in_camp:
		return 1
	if games_played < 2:
		return 2
	return 3


## How far along the career is: 0 before camp, 1 after camp, then +1 for every game played.
## Each step opens ONE new place, so the player isn't hit with everything at once.
func hub_prog() -> int:
	if in_camp:
		return 0 if not camp_played else 1
	return 1 + games_played


## [progress needed, place or menu key, title, explanation]. Story places (Herald, Bakery, Rival) open when they appear.
const HUB_UNLOCKS := [
	[1, "practice", "PRACTICE FIELD", ""],
	[2, "scout", "SCOUT'S OFFICE", "Scout Ines Ortega finds new players for your team.\n•  FREE AGENTS: each one sets a goal. Hit it in a game and he signs for free.\n•  SCOUTING: you earn 1 trip after every game. Each prospect can be scouted\n    3 times. Every trip sharpens his report; the 3rd shows his POTENTIAL.\n•  DRAFT DAY after game 9: pick one prospect. Scout the ones you want!"],
	[3, "shop", "GEAR SHOP", "Spend your gold on cleats, gloves, helmets and more.\n•  Gear boosts your stats while you wear it.\n•  Put it on from GEAR in the menu (I).\n•  Every game pays gold, win or lose. Wins pay more."],
	[4, "BONDS", "BONDS", "Get to know the people of Hearthfield.\n•  Hang out with Kira at the Herald Office and Rosa at her bakery.\n•  Coach Stone and Goku count too.\n•  Stronger bonds unlock perks that help you on game day."],
	[5, "mug", "GOLDEN MUG", "Short on gold? Pick up a shift at the Golden Mug.\n•  1 energy = +%d gold.\n•  Gold buys gear and teammate upgrades."],
	[6, "drills", "PROVING GROUNDS", "Mini-games that test your skills.\n•  1 energy each.\n•  Beat your best score for XP and rewards."],
	[7, "park", "PARK", "Goku's favorite place.\n•  Pet him once a week for +3% stats next game. It's free!\n•  It builds your bond with him too."],
	[8, "hall", "HALL OF FAME", "Every trophy and award you win ends up here. Go fill it."],
]


func title_case(t: String) -> String:
	var words := t.to_lower().split(" ")
	for i in words.size():
		if words[i] != "":
			words[i] = words[i].substr(0, 1).to_upper() + words[i].substr(1)
	return " ".join(words)


func unlock_need(key: String) -> int:
	for u in HUB_UNLOCKS:
		if String(u[1]) == key:
			return int(u[0])
	return 0


func spot_unlock(key: String) -> int:
	if key in ["herald", "bakery"]:
		return unlock_need("BONDS")
	if key == "locker":
		return 1
	return unlock_need(key)


func menu_unlock(act: String) -> int:
	match act:
		"MAP", "SAVE", "SETTINGS", "EXIT":
			return 0
		"GEAR":
			return unlock_need("shop")
		"BONDS":
			return unlock_need("BONDS")
	return 1


func spot_open(key: String) -> bool:
	return hub_prog() >= spot_unlock(key)


func menu_open(act: String) -> bool:
	return hub_prog() >= menu_unlock(act)


func unlock_note(need: int) -> String:
	if need <= 1:
		return "Unlocks after training camp"
	return "Unlocks after game %d" % (need - 1)


## The place that opened most recently (and hasn't been visited yet): [need, key, title, text] or [].
func hub_new_unlock() -> Array:
	var p := hub_prog()
	for u in HUB_UNLOCKS:
		if int(u[0]) == p and not tips_seen.has(String(u[1]) + "_seen"):
			return u
	return []


func hub_locked_msg(need: int) -> void:
	popup_hub_note("LOCKED  •  " + unlock_note(need))


## A short note at the bottom of the map (used for "locked" messages).
var hub_note := ""
var hub_note_t := 0


func popup_hub_note(t: String) -> void:
	hub_note = t
	hub_note_t = Time.get_ticks_msec()
	hub_dirty = true


## Keys that open screens from the hub: blocked until that screen is unlocked.
func hub_key_blocked(k: int) -> bool:
	var act := ""
	match k:
		KEY_L:
			act = "LOCKER"
		KEY_I:
			act = "GEAR"
		KEY_M:
			act = "TEAM"
		KEY_K:
			act = "STATS"
		KEY_T:
			act = "TREE"
		KEY_P:
			act = "BUILD"
		KEY_B:
			act = "BONDS"
		KEY_F:
			if not spot_open("park"):
				hub_locked_msg(spot_unlock("park"))
				return true
			return false
	if act == "" or menu_open(act):
		return false
	hub_locked_msg(menu_unlock(act))
	return true


## The things you can do at a place: [label, action]. Action "GO" = the place itself, otherwise a HUB_MENU action.
func hub_actions(key: String) -> Array:
	var a: Array = []
	match key:
		"stadium":
			if hub_stage() == 0:
				a.append(["Start Training Camp", "GO"])
			else:
				a.append(["Enter Game" if not in_camp else "Play Week 1", "GO"])
				a.append(["Team & Depth Chart", "TEAM"])
				a.append(["Stats & Standings", "STATS"])
		"practice":
			a.append(["Open Practice Field", "GO"])
			a.append(["Build Player", "BUILD"])
		"drills":
			a.append(["Play Mini-games  (1 energy)", "GO"])
		"locker":
			a.append(["Talk to Teammates", "GO"])
			a.append(["Team & Depth Chart", "TEAM"])
		"scout":
			a.append(["Open the Scout's Office", "GO"])
		"shop":
			a.append(["Browse Gear", "GO"])
			a.append(["My Gear", "GEAR"])
		"mug":
			a.append(["Work a Shift  (+%d gold)" % work_pay(), "GO"])
		"hall":
			a.append(["View Trophies", "GO"])
		"park":
			a.append(["Pet Goku", "GO"])
		"bakery", "herald":
			a.append(["Hang Out", "GO"])
			a.append(["Bonds", "BONDS"])
		"rival":
			a.append(["Talk to Your Rival", "GO"])
	return a.filter(func(e): return String(e[1]) == "GO" or menu_open(String(e[1])))


## [title, body, button text, place key] for the box on the map that explains what just opened, or [].
func hub_callout() -> Array:
	if hub_stage() == 0:
		return ["WELCOME TO HEARTHFIELD", "This campus is your home base. More of it opens up as your career grows.\nFor now, Coach Stone wants you at the STADIUM for training camp.",
			"ENTER  Go to the Stadium", "stadium"]
	var u := hub_new_unlock()
	if u.is_empty():
		return []
	var key := String(u[1])
	if key == "practice":
		return ["PRACTICE FIELD OPEN", "You have %d ENERGY this week. Each session at the Practice Field costs 1:\n•  Weight Room: +1 stat point\n•  Drills: +60 XP and +10%% stats next game\nEnergy refills after every game, so use it all." % energy,
			"ENTER  Go to the Practice Field", "practice"]
	var body := String(u[3])
	if key == "mug":
		body = body % work_pay()
	return [String(u[2]) + " OPEN", body, "ENTER  Open " + title_case(String(u[2])) if key == "BONDS" else "ENTER  Go to the " + title_case(String(u[2])), key]


func hub_next_team() -> Dictionary:
	if league_teams.is_empty():
		return {}
	if in_camp or playoff_stage != "":
		return league_teams[opp_team_idx]
	if week + 1 < GAMES_PER_SEASON:
		return league_teams[my_opponent(week + 1)]
	return {}


func hub_next_week() -> String:
	if in_camp:
		return "WEEK 1"
	if playoff_stage != "":
		return "PLAYOFFS"
	if week + 1 < GAMES_PER_SEASON:
		return "WEEK %d" % (week + 2)
	return "SEASON WRAP-UP"


func hub_pending() -> Array:
	match hub_stage():
		0:
			return ["Report to the Stadium for training camp"]
		1:
			var p1: Array = []
			if energy > 0:
				p1.append("%d energy to use at the Practice Field" % energy)
			p1.append("Meet your teammates in the Locker Room")
			if points > 0:
				p1.append("%d stat point%s to spend (P)" % [points, "" if points == 1 else "s"])
			p1.append("Play Week 1 at the Stadium")
			return p1
	var p2: Array = hub_waiting()
	var nu := hub_new_unlock()
	if not nu.is_empty():
		p2.push_front("Check out the new " + title_case(String(nu[2])))
	return p2


## Word-wrap a label to a width and size it to fit its text; returns the height it needs.
func wrap_label(l: Label, width: float) -> float:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = false
	var f := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	var h := f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, width, fs).y + 4.0
	l.size = Vector2(width, h)
	return h


## Shrink a one-line label's font until it fits the width (down to min_sz).
func fit_label(l: Label, width: float, min_sz: int = 9) -> void:
	var f := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	while fs > min_sz and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)
	l.size.x = width


func hub_text(t: String, sz: int, col: Color, pos: Vector2, parent: Control, font: Font = null, w := 0.0) -> Label:
	var l := ui_label(t, sz, col, font, 2)
	l.position = pos
	if w > 0.0:
		l.size = Vector2(w, sz + 8)
		fit_label(l, w)
		l.clip_text = true
	parent.add_child(l)
	return l


func build_hub() -> void:
	hub_dirty = false
	hub_hits = []
	if hub_root:
		hub_root.queue_free()
	moves_label.hide()
	var stage := hub_stage()
	if not spot_open(hub_sel):
		hub_sel = "stadium"
	if stage == 0:
		hub_sel = "stadium"
	var vp := get_viewport().get_visible_rect().size
	hub_root = Control.new()
	hub_root.size = vp
	ui_layer.add_child(hub_root)
	ui_layer.move_child(hub_root, 1)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.04, 0.052)
	bg.size = vp
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hub_root.add_child(bg)
	var dimtxt := Color(0.55, 0.58, 0.64)
	var soft := Color(0.8, 0.83, 0.88)

	# ---- top bar: logo, slanted tabs, season / energy / gold
	var top := slant(HUB_SLATE, HUB_SLATE2, Vector2(vp.x + 40, 54), false, 0.0, HUB_EDGE, 1.0)
	top.position = Vector2(-20, 0)
	hub_root.add_child(top)
	var logo := ui_label("GRIDIRON LEGENDS", 24, Color.WHITE, italic_font, 6)
	logo.position = Vector2(34, 11)
	top.add_child(logo)
	var tabs := [["MAP", "MAP"], ["TEAM", "TEAM"], ["GEAR", "GEAR"], ["BONDS", "BONDS"], ["STATS", "STATS"]]
	var tx := 290.0
	for tb in tabs:
		var act_t := String(tb[1])
		var on: bool = act_t == "MAP"
		var open_t := menu_open(act_t)
		var tbox := slant(HUB_RED if on else Color(0.12, 0.13, 0.16), HUB_RED.darkened(0.35) if on else Color(0.08, 0.09, 0.11),
			Vector2(100, 34), false, 12.0, Color(1, 0.6, 0.55) if on else HUB_EDGE, 1.0)
		tbox.position = Vector2(tx, 10)
		top.add_child(tbox)
		var tl := ui_label(String(tb[0]), 15, Color.WHITE if on else (soft if open_t else Color(0.36, 0.38, 0.43)), italic_font, 2)
		tl.size = Vector2(100, 34)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tbox.add_child(tl)
		var tab_cb := func() -> void:
			if act_t != "MAP":
				hub_menu(act_t)
		hub_hits.append([Rect2(Vector2(tx - 20, 10), Vector2(100, 34)), tab_cb])
		tx += 104
	var info := ui_label("SEASON %d  •  %s     ⚡ ENERGY %d/%d     GOLD %d" % [season, hub_next_week() if stage < 2 else "WEEK %d" % mini(week + 1, GAMES_PER_SEASON), energy, MAX_ENERGY, gold],
		14, soft, italic_font, 2)
	info.size = Vector2(440, 30)
	fit_label(info, 440.0)
	info.position = Vector2(vp.x - 456, 16)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(info)

	# ---- left column: portrait card
	var lw := 240.0
	var card := slant(HUB_SLATE, HUB_SLATE2, Vector2(lw, 138), false, 0.0, HUB_EDGE, 1.0)
	card.position = Vector2(14, 64)
	hub_root.add_child(card)
	var face := TextureRect.new()
	face.texture = hero_portrait if hero_portrait else face_tex("you")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.size = Vector2(92, 118)
	face.position = Vector2(10, 10)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(face)
	var stripe := ColorRect.new()
	stripe.color = HUB_RED
	stripe.size = Vector2(3, 118)
	stripe.position = Vector2(104, 10)
	card.add_child(stripe)
	hub_text("JOSH  #%d" % JOSH_NUM, 19, Color.WHITE, Vector2(114, 10), card, italic_font)
	hub_text("%s  |  LV.%d" % [career_pos, level], 14, Color(1.0, 0.55, 0.5), Vector2(114, 38), card, italic_font)
	hub_text("SEASON %d   %d-%d" % [season, my_w(), my_l()], 13, soft, Vector2(114, 60), card)
	var xb := ui_bar(HUB_RED, 112, 8)
	xb.max_value = xp_to_next()
	xb.value = xp
	xb.position = Vector2(114, 92)
	card.add_child(xb)
	hub_text("XP %d / %d" % [xp, xp_to_next()], 11, dimtxt, Vector2(114, 104), card)

	# left menu: flat rows, red bar on the highlighted one
	var my := 212.0
	for mi in HUB_MENU.size():
		var it: Array = HUB_MENU[mi]
		var act := String(it[1])
		var open_m := menu_open(act)
		var hot: bool = (hub_focus == "menu" and mi == hub_menu_sel) or (hub_focus == "map" and act == "MAP")
		var row := ColorRect.new()
		row.color = Color(0.3, 0.07, 0.08, 0.95) if hot else Color(0.07, 0.078, 0.1, 0.95)
		row.size = Vector2(lw, 36)
		row.position = Vector2(14, my)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hub_root.add_child(row)
		if hot:
			var bar := ColorRect.new()
			bar.color = HUB_RED
			bar.size = Vector2(4, 36)
			row.add_child(bar)
		hub_text(String(it[0]), 14, Color.WHITE if hot else (soft if open_m else Color(0.34, 0.36, 0.41)), Vector2(16, 8), row, italic_font if hot else null,
			lw - 24.0 if open_m else lw - 80.0)
		if not open_m:
			var lk := hub_text("LOCKED", 10, Color(0.4, 0.42, 0.47), Vector2(lw - 58, 11), row)
			lk.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var menu_cb := func() -> void:
			if act == "MAP":
				hub_focus = "map"
				hub_dirty = true
			else:
				hub_menu(act)
		hub_hits.append([Rect2(Vector2(14, my), Vector2(lw, 36)), menu_cb])
		my += 39

	# ---- right column: location panel, next game, pending
	var rw := 300.0
	var rx := vp.x - rw - 14
	var sp := hub_spot(hub_sel)
	if sp.is_empty():
		hub_sel = "stadium"
		sp = hub_spot("stadium")
	var acts := hub_actions(hub_sel)
	var desc := hub_desc(hub_sel)
	if stage == 0 and hub_sel == "stadium":
		desc = "Coach Stone is waiting on the field. Show the team what you've got in your first practice."
	var p1d := ui_label(desc, 13, soft, null, 2)
	var dh := wrap_label(p1d, rw - 32)
	var p1h := 160.0 + dh + 30.0 + 26.0 * acts.size() + 8.0
	var p1 := slant(HUB_SLATE, HUB_SLATE2, Vector2(rw, p1h), false, 0.0, HUB_EDGE, 1.0)
	p1.position = Vector2(rx, 64)
	hub_root.add_child(p1)
	var art := PlaceArt.new()
	art.size = Vector2(rw - 2, 104)
	art.position = Vector2(1, 1)
	art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set("spot", sp)
	p1.add_child(art)
	hub_text("LOCATION", 11, Color(1.0, 0.5, 0.45), Vector2(16, 112), p1, italic_font)
	var ttl := "TRAINING CAMP" if stage == 0 and hub_sel == "stadium" else String(sp["title"])
	hub_text(ttl, 22, Color.WHITE, Vector2(16, 126), p1, italic_font, rw - 30)
	p1d.position = Vector2(16, 158)
	p1.add_child(p1d)
	var ay := 158.0 + dh + 18.0
	hub_text("AVAILABLE ACTIONS", 11, Color(1.0, 0.5, 0.45), Vector2(16, ay - 4), p1, italic_font)
	ay += 16.0
	for ai in acts.size():
		var a: Array = acts[ai]
		var first := ai == 0
		var ab := ColorRect.new()
		ab.color = Color(0.32, 0.07, 0.08) if first else Color(0.11, 0.12, 0.15)
		ab.size = Vector2(rw - 28, 23)
		ab.position = Vector2(14, ay)
		ab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p1.add_child(ab)
		hub_text(("▶  " if first else "    ") + String(a[0]), 13, Color.WHITE if first else soft, Vector2(8, 3), ab, null, rw - 100.0 if first else rw - 44.0)
		if first:
			var ek := hub_text("ENTER", 10, Color(1.0, 0.7, 0.65), Vector2(rw - 80, 6), ab)
			ek.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var aact := String(a[1])
		var akey := hub_sel
		var act_cb := func() -> void:
			if aact == "GO":
				hub_go(akey)
			else:
				hub_menu(aact)
		hub_hits.append([Rect2(Vector2(rx + 14, 64 + ay), Vector2(rw - 28, 23)), act_cb])
		ay += 26.0
	# next game card
	var ny := 64.0 + p1h + 8.0
	var nt := hub_next_team()
	var p2 := slant(HUB_SLATE, HUB_SLATE2, Vector2(rw, 84), false, 0.0, HUB_EDGE, 1.0)
	p2.position = Vector2(rx, ny)
	hub_root.add_child(p2)
	hub_text("NEXT GAME  •  " + hub_next_week(), 11, Color(1.0, 0.5, 0.45), Vector2(16, 8), p2, italic_font)
	if nt.is_empty():
		hub_text(next_game_label(), 15, Color.WHITE, Vector2(16, 30), p2, italic_font, rw - 30)
	else:
		var tcol: Color = nt.get("color", Color(0.5, 0.5, 0.6))
		var crest := Label.new()
		var words := String(nt["name"]).split(" ")
		crest.text = (words[0].substr(0, 1) + words[words.size() - 1].substr(0, 1)).to_upper()
		crest.add_theme_font_size_override("font_size", 18)
		crest.add_theme_font_override("font", italic_font)
		crest.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		crest.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var csb := StyleBoxFlat.new()
		csb.bg_color = tcol.darkened(0.15)
		csb.border_color = tcol.lightened(0.45)
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(26)
		crest.add_theme_stylebox_override("normal", csb)
		crest.size = Vector2(52, 52)
		crest.position = Vector2(14, 26)
		p2.add_child(crest)
		hub_text("vs  " + String(nt["name"]).to_upper(), 15, Color.WHITE, Vector2(76, 28), p2, italic_font, rw - 90)
		var extra := ""
		if String(nt.get("style", "")) != "" and TEAM_STYLES.has(String(nt["style"])):
			extra = String(TEAM_STYLES[String(nt["style"])]["name"])
		if String(nt.get("star", "")) != "":
			extra += ("  •  " if extra != "" else "") + "Star: " + String(nt["star"])
		hub_text(extra, 12, dimtxt, Vector2(76, 52), p2, null, rw - 90)
	# pending checklist
	var py := ny + 92.0
	var pend := hub_pending()
	var room := vp.y - 60.0 - py
	var p3 := slant(HUB_SLATE, HUB_SLATE2, Vector2(rw, maxf(56.0, room)), false, 0.0, HUB_EDGE, 1.0)
	p3.position = Vector2(rx, py)
	hub_root.add_child(p3)
	hub_text("PENDING", 11, Color(1.0, 0.5, 0.45), Vector2(16, 8), p3, italic_font)
	var wy := 28.0
	if pend.is_empty():
		hub_text("Nothing waiting. Head to the Stadium!", 13, dimtxt, Vector2(16, wy), p3)
	for wtxt in pend:
		var pl := ui_label("□  " + String(wtxt), 12, soft, null, 2)
		var ph := wrap_label(pl, rw - 30)
		if wy + ph > room - 4.0:
			break
		pl.position = Vector2(16, wy)
		p3.add_child(pl)
		wy += ph + 3.0

	# ---- the map
	var mx := 14.0 + lw + 12.0
	var mw := rx - 12.0 - mx
	var mtop := 64.0
	var mh := vp.y - mtop - 60.0
	hub_map = TownMap.new()
	hub_map.size = Vector2(mw, mh)
	hub_map.position = Vector2(mx, mtop)
	hub_map.clip_contents = true
	hub_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hub_root.add_child(hub_map)
	var spots := hub_spots()
	var shut: Array = []
	for s in spots:
		if not spot_open(String(s["key"])):
			shut.append(String(s["key"]))
	hub_map.set("spots", spots)
	hub_map.set("sel", hub_sel)
	hub_map.set("locked", shut)
	var mframe := slant(Color(0, 0, 0, 0), Color(0, 0, 0, 0), Vector2(mw, mh), false, 0.0, HUB_EDGE, 1.0)
	mframe.position = hub_map.position
	mframe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hub_root.add_child(mframe)
	var title := ui_label("HEARTHFIELD CAMPUS", 22, Color.WHITE, italic_font, 6)
	title.position = Vector2(mx + 12, mtop + 8)
	hub_root.add_child(title)
	for s in spots:
		var key := String(s["key"])
		var open_s := spot_open(key)
		var on3 := key == hub_sel
		var pw := 164.0
		var bp: Vector2 = hub_map.position + Vector2((s["pos"] as Vector2).x * mw, (s["pos"] as Vector2).y * mh)
		var pp := bp + Vector2(-pw * 0.5, -84.0)
		pp.x = clampf(pp.x, mx + 4, mx + mw - pw - 4)
		pp.y = clampf(pp.y, mtop + 4, mtop + mh - 50)
		var c1 := HUB_RED if on3 else (Color(0.1, 0.11, 0.14, 0.94) if open_s else Color(0.05, 0.055, 0.07, 0.9))
		var pin := slant(c1, c1.darkened(0.35), Vector2(pw, 40), false, 10.0,
			Color(1, 0.75, 0.7) if on3 else (Color(0.4, 0.42, 0.48) if open_s else Color(0.18, 0.19, 0.22)), 1.5 if on3 else 1.0)
		pin.position = pp
		pin.mouse_filter = Control.MOUSE_FILTER_STOP
		pin.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if open_s else Control.CURSOR_FORBIDDEN
		if on3:
			pin.glow = 1.0
		hub_root.add_child(pin)
		# pointer arrow down to the building
		var tip := Polygon2D.new()
		var cx := clampf(bp.x - pp.x, 24.0, pw - 24.0)
		tip.polygon = PackedVector2Array([Vector2(cx - 8, 39), Vector2(cx + 8, 39), Vector2(cx, 51)])
		tip.color = c1
		pin.add_child(tip)
		var ttl2 := "TRAINING CAMP" if stage == 0 and key == "stadium" else String(s["title"])
		hub_text(ttl2, 13, Color.WHITE if open_s else Color(0.4, 0.42, 0.47), Vector2(14, 3), pin, italic_font, pw - 24)
		var sub_t := String(s["sub"]) if open_s else ("LOCKED  •  " + ("after camp" if spot_unlock(key) <= 1 else "after game %d" % (spot_unlock(key) - 1)))
		if stage == 0 and key == "stadium":
			sub_t = "Coach Stone is waiting"
		hub_text(sub_t, 10, Color(1, 0.85, 0.82) if on3 else (dimtxt if open_s else Color(0.32, 0.34, 0.38)), Vector2(14, 21), pin, null, pw - 24)
		var bdg := String(s.get("badge", ""))
		if bdg != "" and open_s:
			var bd := ui_label(bdg, 13, Color.WHITE, null, 2)
			var bsb := StyleBoxFlat.new()
			bsb.bg_color = Color(0.9, 0.2, 0.2) if bdg == "!" else Color(0.95, 0.4, 0.65)
			bsb.set_corner_radius_all(10)
			bsb.content_margin_left = 6
			bsb.content_margin_right = 6
			bd.add_theme_stylebox_override("normal", bsb)
			bd.position = Vector2(pw - 16, -9)
			pin.add_child(bd)
		var pin_cb := func() -> void:
			hub_focus = "map"
			if not spot_open(key):
				hub_locked_msg(spot_unlock(key))
			elif hub_sel == key:
				hub_go(key)
			else:
				hub_sel = key
				hub_dirty = true
		hub_hits.append([Rect2(pp, Vector2(pw, 40)), pin_cb])
	# introduce what just opened up
	var co := hub_callout()
	var co_top := mtop + mh - 74.0
	if not co.is_empty():
		var cw := minf(520.0, mw - 30.0)
		var wb := ui_label(String(co[1]).replace("\n    ", " "), 13, soft, null, 2)
		var wbh := wrap_label(wb, cw - 50.0)
		var bh := 40.0 + wbh + 42.0
		var wel := slant(Color(0.1, 0.11, 0.14, 0.97), Color(0.06, 0.065, 0.085, 0.97), Vector2(cw, bh), false, 12.0, HUB_RED, 2.0)
		wel.position = Vector2(mx + (mw - cw) * 0.5, mtop + mh - bh - 12)
		co_top = wel.position.y - 30.0
		hub_root.add_child(wel)
		hub_text(String(co[0]), 20, Color.WHITE, Vector2(24, 10), wel, italic_font, cw - 48)
		wb.position = Vector2(24, 40)
		wel.add_child(wb)
		hub_text(String(co[2]), 14, Color(1.0, 0.65, 0.6), Vector2(24, bh - 32), wel, italic_font, cw - 48)
		var co_key := String(co[3])
		var wel_cb := func() -> void:
			if co_key == "BONDS":
				hub_menu("BONDS")
			else:
				hub_sel = co_key
				hub_go(co_key)
		hub_hits.append([Rect2(wel.position, wel.size), wel_cb])
	if hub_note != "" and Time.get_ticks_msec() - hub_note_t < 5000:
		var nl := ui_label(hub_note, 15, Color(1.0, 0.75, 0.7), italic_font, 4)
		nl.size = Vector2(mw, 24)
		nl.position = Vector2(mx, co_top)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hub_root.add_child(nl)
		var clear_note := func() -> void:
			if Time.get_ticks_msec() - hub_note_t >= 4900:
				hub_dirty = true
		get_tree().create_timer(5.0).timeout.connect(clear_note)

	# ---- bottom bar
	var bot := slant(HUB_SLATE, HUB_SLATE2, Vector2(vp.x + 40, 48), false, 0.0, HUB_EDGE, 1.0)
	bot.position = Vector2(-20, vp.y - 50)
	hub_root.add_child(bot)
	var keys_t := "ARROWS select · ENTER go · TAB menu"
	if stage >= 1:
		keys_t += " · M team · K stats"
	var keys := ui_label(keys_t, 12, dimtxt, null, 2)
	keys.position = Vector2(34, 16)
	fit_label(keys, 380.0)
	bot.add_child(keys)
	var obj := ui_label("★ " + hub_objective(), 14, Color(1.0, 0.7, 0.62), italic_font, 3)
	obj.position = Vector2(440, 13)
	obj.size = Vector2(vp.x - 440 - 34, 24)
	fit_label(obj, vp.x - 440 - 34)
	obj.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	obj.clip_text = true
	bot.add_child(obj)


## Arrow keys jump to the nearest place in that direction.
func hub_move(dir: Vector2) -> void:
	var spots := hub_spots()
	var cur: Dictionary = hub_spot(hub_sel)
	if cur.is_empty():
		return
	var cp: Vector2 = cur["pos"]
	var best := ""
	var best_score := 999.0
	for s in spots:
		var d: Vector2 = (s["pos"] as Vector2) - cp
		if String(s["key"]) == hub_sel or d.length() < 0.01 or not spot_open(String(s["key"])):
			continue
		var along := d.dot(dir)
		if along <= 0.02:
			continue
		var side := absf(d.dot(Vector2(-dir.y, dir.x)))
		var score := along + side * 2.0
		if score < best_score:
			best_score = score
			best = String(s["key"])
	if best != "":
		hub_sel = best
		hub_dirty = true
	elif dir.x < 0.0:
		hub_focus = "menu"   # nothing further left: step into the side menu
		hub_dirty = true


func hub_menu(what: String) -> void:
	if not menu_open(what):
		hub_locked_msg(menu_unlock(what))
		return
	match what:
		"TEAM":
			open_team()
		"GEAR":
			open_gear()
		"BONDS":
			show_bonds()
		"STATS":
			open_stats()
		"SKILLS", "TREE":
			open_tree()
		"BUILD":
			open_build()
		"LOCKER":
			open_locker()
		"SAVE":
			save_game()
			anime_banner("GAME SAVED", Color(0.5, 0.85, 1.0))
		"SETTINGS":
			open_settings()
		"EXIT":
			open_settings(true)
	hub_dirty = true


## Go to a place on the map.
func hub_go(key: String) -> void:
	hub_dirty = true
	if not spot_open(key):
		hub_locked_msg(spot_unlock(key))
		return
	tips_seen[key + "_seen"] = true
	match key:
		"stadium":
			if hub_root:
				hub_root.visible = false
			leave_town()
		"practice":
			open_practice()
		"scout":
			do_activity(key)
		"train", "drills", "shop":
			do_activity(key)
		"mug":
			do_activity("work")
		"hall":
			do_activity("trophy")
		"rival":
			do_activity("rival")
		"locker":
			open_locker()
		"bakery":
			talk_to("rosa")
		"herald":
			talk_to("kira")
		"park":
			var first := not goku_petted
			goku_pos = town_pos
			pet_goku()
			anime_banner("GOOD BOY!  +3% NEXT GAME  ·  ♥ +15" if first else ["♥ *HAPPY TAIL* ♥", "WHO'S A GOOD BOY?"].pick_random(), Color(1.0, 0.6, 0.75))


## Open a conversation with a town character by id (teammate, coach, Rosa, Kira).
func talk_to(id: String) -> void:
	for e in town_mates:
		if String((e["data"] as Dictionary)["id"]) == id:
			dialog_mate = e
			dialog_line = 0
			state = "dialog"
			show_dialog()
			return


# ---- Locker Room: your teammates and the coach, as cards
func locker_people() -> Array:
	var out: Array = []
	for e in town_mates:
		var id := String((e["data"] as Dictionary)["id"])
		if BOND_CHARS.has(id) and id != "coach":
			continue
		out.append(e)
	return out


func open_locker() -> void:
	state = "locker"
	refresh_locker()


func close_locker() -> void:
	if locker_root:
		locker_root.queue_free()
	locker_root = null
	state = "town"
	hub_dirty = true


func refresh_locker() -> void:
	if locker_root:
		locker_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	locker_root = Control.new()
	locker_root.size = vp
	ui_layer.add_child(locker_root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.1, 0.98)
	bg.size = vp
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	locker_root.add_child(bg)
	# Lockers along the back wall
	var people := locker_people()
	locker_sel = clampi(locker_sel, 0, maxi(people.size() - 1, 0))
	var t := ui_label("LOCKER ROOM", 40, Color.WHITE, italic_font, 8)
	t.position = Vector2(40, 18)
	locker_root.add_child(t)
	var st := ui_label("Your teammates hang out here. Pick someone to talk to or upgrade.", 15, Color(0.7, 0.8, 0.95), null, 3)
	st.position = Vector2(44, 70)
	locker_root.add_child(st)
	var cols := 6
	var cw := (vp.x - 80.0 - (cols - 1) * 12.0) / float(cols)
	var ch := 220.0
	for i in people.size():
		var e: Dictionary = people[i]
		var m: Dictionary = e["data"]
		var id := String(m["id"])
		var sel := i == locker_sel
		var lk := slant(Color(0.16, 0.25, 0.48) if sel else Color(0.1, 0.16, 0.32), Color(0.05, 0.08, 0.18),
			Vector2(cw, ch), false, 0.0, Color(1.0, 0.85, 0.4) if sel else Color(0.25, 0.35, 0.6), 3.0 if sel else 1.5)
		lk.position = Vector2(40 + (i % cols) * (cw + 12), 110 + (i / cols) * (ch + 14))
		lk.mouse_filter = Control.MOUSE_FILTER_STOP
		if sel:
			lk.glow = 0.8
		locker_root.add_child(lk)
		for v in 4:
			var vent := ColorRect.new()
			vent.color = Color(0.03, 0.05, 0.12)
			vent.size = Vector2(cw * 0.5, 3)
			vent.position = Vector2(cw * 0.25, 12 + v * 7)
			vent.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lk.add_child(vent)
		var fc := TextureRect.new()
		fc.texture = face_tex(id)
		fc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fc.size = Vector2(84, 84)
		fc.position = Vector2((cw - 84) * 0.5, 44)
		fc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lk.add_child(fc)
		var nm := ui_label(String(m["name"]), 15, Color.WHITE, italic_font, 4)
		nm.size = Vector2(cw - 10, 22)
		nm.position = Vector2(5, 134)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		lk.add_child(nm)
		var info := String(m["pos"]) if id == "coach" else "%s  ·  Lv %d  ·  OVR %d" % [String(m["pos"]), mate_lvl(id), ovr(id)]
		var il := ui_label(info, 12, GOLD_TXT, null, 2)
		il.size = Vector2(cw - 10, 18)
		il.position = Vector2(5, 160)
		il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		il.clip_text = true
		lk.add_child(il)
		var up := "Talk" if id == "coach" else ("MAXED" if mate_lvl(id) >= MAX_MATE_LEVEL else "Upgrade: %d gold" % mate_cost(mate_lvl(id)))
		var ul := ui_label(up, 12, Color(0.7, 0.78, 0.92), null, 2)
		ul.size = Vector2(cw - 10, 18)
		ul.position = Vector2(5, 184)
		ul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lk.add_child(ul)
		var idx := i
		var click := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if locker_sel == idx:
					locker_talk()
				else:
					locker_sel = idx
					refresh_locker()
		lk.gui_input.connect(click)
	var foot := ui_label("ARROWS / MOUSE  pick     ENTER  talk / upgrade     M  depth chart     E  back to the map", 15, Color(0.7, 0.78, 0.92), italic_font, 3)
	foot.position = Vector2(40, vp.y - 44)
	locker_root.add_child(foot)
	var gl := ui_label("GOLD %d" % gold, 18, GOLD_TXT, italic_font, 4)
	gl.size = Vector2(200, 30)
	gl.position = Vector2(vp.x - 240, 30)
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	locker_root.add_child(gl)


func locker_talk() -> void:
	var people := locker_people()
	if people.is_empty():
		return
	var e: Dictionary = people[locker_sel]
	if locker_root:
		locker_root.queue_free()
	locker_root = null
	back_to_locker = true
	dialog_mate = e
	dialog_line = 0
	state = "dialog"
	show_dialog()


# ---- Gear: what you're wearing, swap anything you own
func gear_owned() -> Array:
	var out: Array = []
	for g in shop_list():
		if owned_gear.has(g["id"]):
			out.append(g)
	return out


func open_gear() -> void:
	gear_ret = state
	state = "gear"
	refresh_gear()


var gear_ret := "town"


func close_gear() -> void:
	if gear_root:
		gear_root.queue_free()
	gear_root = null
	state = gear_ret
	hub_dirty = true


func gear_toggle() -> void:
	var owned := gear_owned()
	if owned.is_empty():
		return
	var g: Dictionary = owned[clampi(gear_sel, 0, owned.size() - 1)]
	var slot := String(g["slot"])
	if equipped.get(slot, "") == g["id"]:
		equipped.erase(slot)
	else:
		equipped[slot] = g["id"]
	update_hud()
	refresh_gear()


func refresh_gear() -> void:
	if gear_root:
		gear_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	gear_root = Control.new()
	gear_root.size = vp
	ui_layer.add_child(gear_root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.1, 0.98)
	bg.size = vp
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_root.add_child(bg)
	var t := ui_label("GEAR", 40, Color.WHITE, italic_font, 8)
	t.position = Vector2(40, 18)
	gear_root.add_child(t)
	var sb := set_bonus()
	var st := ui_label("What you're wearing" + ("     ·     SET BONUS: +%d%% to all stats" % int(sb * 100) if sb > 0.0 else "") + "     ·     buy more at the Gear Shop", 15, Color(0.7, 0.8, 0.95), null, 3)
	st.position = Vector2(44, 70)
	gear_root.add_child(st)
	# Equipped slots on the left
	var slots: Array = []
	for g in GEAR:
		if not slots.has(String(g["slot"])):
			slots.append(String(g["slot"]))
	var y := 110.0
	for sl in slots:
		var g2 := gear_by_id(equipped.get(sl, ""))
		var box := slant(Color(0.08, 0.13, 0.28), Color(0.04, 0.07, 0.15), Vector2(420, 70), false, 8.0, Color(0.25, 0.35, 0.6), 1.5)
		box.position = Vector2(40, y)
		gear_root.add_child(box)
		var sl_l := ui_label(String(sl).to_upper(), 13, Color(0.55, 0.7, 0.95), italic_font, 3)
		sl_l.position = Vector2(16, 8)
		box.add_child(sl_l)
		var gn := ui_label(String(g2.get("name", "— empty —")), 19, Color.html(RARITY_COLORS.get(g2.get("rarity", ""), "#8890a0")), italic_font, 4)
		gn.position = Vector2(16, 26)
		box.add_child(gn)
		if not g2.is_empty():
			var gb := ui_label(gear_bonus_text(g2), 12, Color(0.8, 0.85, 0.95), null, 2)
			gb.position = Vector2(220, 32)
			gb.size = Vector2(190, 20)
			gb.clip_text = true
			box.add_child(gb)
		y += 78
	# Owned gear on the right
	var owned := gear_owned()
	gear_sel = clampi(gear_sel, 0, maxi(owned.size() - 1, 0))
	var ox := 500.0
	var oh := ui_label("YOUR GEAR  (%d)" % owned.size(), 18, GOLD_TXT, italic_font, 4)
	oh.position = Vector2(ox, 108)
	gear_root.add_child(oh)
	if owned.is_empty():
		var none := ui_label("You don't own any gear yet. Visit the Gear Shop on the map, or win games for loot drops.", 15, Color(0.75, 0.8, 0.9), null, 3)
		none.position = Vector2(ox, 146)
		none.size = Vector2(vp.x - ox - 40, 60)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		gear_root.add_child(none)
	var gy := 140.0
	for i in owned.size():
		var g3: Dictionary = owned[i]
		var on: bool = equipped.get(String(g3["slot"]), "") == g3["id"]
		var sel := i == gear_sel
		var row := ColorRect.new()
		row.color = Color(0.62, 0.07, 0.09) if sel else Color(0.06, 0.09, 0.18)
		row.size = Vector2(vp.x - ox - 40, 34)
		row.position = Vector2(ox, gy)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		gear_root.add_child(row)
		var rl := ui_label("%s   ·   %s" % [String(g3["name"]), String(g3["slot"])], 16, Color.html(RARITY_COLORS.get(g3["rarity"], "#ffffff")) if not sel else Color.WHITE, italic_font, 3)
		rl.position = Vector2(10, 6)
		row.add_child(rl)
		var rb := ui_label(gear_bonus_text(g3) + ("     EQUIPPED" if on else ""), 13, Color(0.5, 1.0, 0.6) if on else Color(0.8, 0.84, 0.94), null, 2)
		rb.size = Vector2(row.size.x - 20, 30)
		rb.position = Vector2(0, 8)
		rb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(rb)
		var idx := i
		var click := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if gear_sel == idx:
					gear_toggle()
				else:
					gear_sel = idx
					refresh_gear()
		row.gui_input.connect(click)
		gy += 38
		if gy > vp.y - 80:
			break
	var foot := ui_label("W / S  pick     ENTER  wear / take off     I or E  back", 15, Color(0.7, 0.78, 0.92), italic_font, 3)
	foot.position = Vector2(40, vp.y - 44)
	gear_root.add_child(foot)


# ================================================================== THEIR DRIVES: play-by-play + YOUR DEFENSE highlights in 3D

var def_highlights: Array = []   # [{type, slot}] plays worth showing from the last opponent drive
var ds_root: Node3D
var ds_cam: Camera3D
var ds_prev_cam: Camera3D
var ds_t := 0.0
var ds_idx := 0
var ds_list: Array = []
var ds_after: Callable = Callable()
var ds_actors: Array = []        # [{fig, keys:[[t, Vector2]], down_t}]
var ds_ball: Node3D
var ds_ball_keys: Array = []     # [[t, Vector2, height]]
var ds_caption: Label
var ds_look := Vector3.ZERO
const DS_DUR := 3.6


func def_name(slot: String) -> String:
	return String(player_info(String(lineup.get(slot, "")))["name"])


## Simulates the other team's drive play by play. The outcome odds are the same as before
## (your defense vs their rating); the plays in between are written to fit that outcome.
func sim_opp_drive(opp: String) -> String:
	def_highlights = []
	var team_off := 0.0
	for slot in ["LG", "C", "RG", "QB", "WR1", "WR2"]:
		var pid: String = lineup[slot]
		team_off += float(level if pid == "you" else mate_level(pid))
	team_off /= 6.0
	var dfn := team_defense()
	var p_td := clampf(0.26 + opp_rating() * 0.003 - team_off * 0.006 - (dfn - 1.0) * 0.018, 0.06, 0.55)
	var p_int := clampf(0.08 + (dfn - 1.0) * 0.012, 0.05, 0.2)
	var r := randf()
	var outcome := "punt"
	if r < p_td:
		outcome = "td"
	elif r < p_td + 0.18:
		outcome = "fg"
	elif r < p_td + 0.18 + p_int:
		outcome = "int"
	var lines: Array = ["THEIR DRIVE — %s ball at their 25:" % opp.to_upper()]
	var ball := 25
	var down := 1
	var togo := FIRST_DOWN_YDS
	var n := randi_range(3, 5) if outcome in ["punt", "int"] else randi_range(4, 6)
	var shown := 0
	for i in n:
		var last := i == n - 1
		var dd := "%s & %d" % [["1st", "2nd", "3rd", "4th"][clampi(down - 1, 0, 3)], togo]
		var line := ""
		var gain := 0
		if last and outcome == "int":
			var who := "CB1" if randf() < 0.6 else "FS"
			line = "%s: Pass... INTERCEPTED by %s!" % [dd, def_name(who)]
			def_highlights.append({"type": "pick", "slot": who})
			lines.append(line)
			break
		if last and outcome == "td":
			lines.append("%s: TOUCHDOWN %s! %d-yard %s." % [dd, opp.to_upper(), 100 - ball, ["run", "pass"].pick_random()])
			break
		if last and outcome == "fg":
			lines.append("%s: Pass incomplete. Field goal from %d yards is GOOD." % [dd, 100 - ball + 17])
			break
		if last and outcome == "punt":
			lines.append("4th & %d: Punt." % togo)
			break
		var roll := randf()
		var good_d := clampf(0.3 + (dfn - opp_rating() / 12.0) * 0.04, 0.15, 0.55)
		if outcome in ["td", "fg"]:
			good_d *= 0.5
		if roll < good_d * 0.35:
			var sk: String = ["RE", "LE", "DT"].pick_random() if randf() < 0.75 else "MLB"
			gain = -randi_range(4, 9)
			line = "%s: SACK! %s drops the QB for %d." % [dd, def_name(sk), gain]
			if shown < 2:
				def_highlights.append({"type": "sack", "slot": sk})
				shown += 1
		elif roll < good_d * 0.7:
			var lb: String = ["MLB", "WLB", "SLB", "NT"].pick_random()
			gain = randi_range(-2, 1)
			line = "%s: Run stuffed by %s for %d." % [dd, def_name(lb), gain]
			if shown < 2:
				def_highlights.append({"type": "stuff", "slot": lb})
				shown += 1
		elif roll < good_d:
			var cb: String = ["CB1", "CB2", "SS"].pick_random()
			line = "%s: Pass broken up by %s." % [dd, def_name(cb)]
			if shown < 2:
				def_highlights.append({"type": "breakup", "slot": cb})
				shown += 1
		else:
			gain = randi_range(4, 16) if outcome in ["td", "fg"] else randi_range(1, 9)
			var tk: String = DEF_SLOTS.pick_random()
			line = "%s: %s for %d. Tackle by %s." % [dd, ["Run up the middle", "Pass complete", "Run outside", "Screen pass"].pick_random(), gain, def_name(tk)]
		ball = clampi(ball + gain, 1, 95)
		togo -= gain
		down += 1
		if togo <= 0:
			down = 1
			togo = FIRST_DOWN_YDS
			line += "  First down."
		elif down > 4:
			down = 4
		lines.append(line)
	match outcome:
		"td":
			away_score += 7
			lines.append("Extra point is good. %s %d." % [opp, away_score])
		"fg":
			away_score += 3
			lines.append("Your defense held in the red zone.")
		"int":
			lines.append("Your defense gets the ball back!")
		_:
			lines.append("Your defense forced a punt.")
	if def_highlights.is_empty() and outcome != "td":
		def_highlights.append({"type": ["stuff", "sack", "breakup"].pick_random(), "slot": ""})
	return "\n".join(PackedStringArray(lines))


## Show up to 2 of your defense's best plays from their drive, then carry on.
func play_def_show(after: Callable) -> void:
	ds_list = def_highlights.slice(0, 2)
	def_highlights = []
	if ds_list.is_empty() or in_camp:
		after.call()
		return
	ds_after = after
	state = "def_show"
	center.hide()
	if book_panel:
		book_panel.visible = false
	for arr in [defenders, linemen, receivers]:
		for x in arr:
			var f: Dictionary = x.get("fig", {})
			if f.has("root") and is_instance_valid(f["root"]):
				(f["root"] as Node3D).visible = false
	if rb_fig.has("root"):
		(rb_fig["root"] as Node3D).visible = false
	if ball_node:
		ball_node.visible = false
	ds_prev_cam = get_viewport().get_camera_3d()
	ds_cam = Camera3D.new()
	ds_cam.fov = 48.0
	add_child(ds_cam)
	ds_cam.make_current()
	ds_caption = Label.new()
	ds_caption.add_theme_font_size_override("font_size", 44)
	ds_caption.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	ds_caption.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1))
	ds_caption.add_theme_constant_override("outline_size", 14)
	if head_font:
		ds_caption.add_theme_font_override("font", head_font)
	ds_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var vp := get_viewport().get_visible_rect().size
	ds_caption.size = Vector2(vp.x, 140)
	ds_caption.position = Vector2(0, vp.y - 170)
	ui_layer.add_child(ds_caption)
	anime_banner("YOUR DEFENSE", Color(0.4, 0.75, 1.0))
	ds_idx = 0
	start_ds_play()


func ds_add(fig: Dictionary, keys: Array, down_t: float = -1.0) -> void:
	ds_actors.append({"fig": fig, "keys": keys, "down_t": down_t})


func start_ds_play() -> void:
	if ds_root:
		ds_root.queue_free()
	ds_root = Node3D.new()
	add_child(ds_root)
	ds_actors = []
	ds_t = 0.0
	var h: Dictionary = ds_list[ds_idx]
	var typ := String(h["type"])
	var slot := String(h.get("slot", ""))
	if slot == "":
		slot = {"stuff": "MLB", "sack": "RE", "breakup": "CB1", "pick": "CB1"}[typ]
	var L := 50.0
	var mid := FIELD_W * 0.5
	var oc := opp_color()
	var oh := oc.darkened(0.45)
	var hero_slot := slot
	# their offense (moving toward smaller x)
	var ol_off := [-5.2, -2.6, 0.0, 2.6, 5.2]
	for i in 5:
		var o: float = ol_off[i]
		ds_add(make_lineman(oc, oh, 60 + i, ds_root), [[0.0, Vector2(L + 0.5, mid + o)], [0.6, Vector2(L + 0.1, mid + o)], [DS_DUR, Vector2(L - 0.2, mid + o)]])
	var qb_keys: Array = [[0.0, Vector2(L + 1.5, mid)]]
	var rb_keys: Array = [[0.0, Vector2(L + 5.0, mid)]]
	var wr_keys: Array = [[0.0, Vector2(L + 0.5, mid - 14.0)], [1.2, Vector2(L - 4.0, mid - 14.0)], [2.3, Vector2(L - 9.5, mid - 11.5)], [DS_DUR, Vector2(L - 11.0, mid - 11.0)]]
	ds_ball_keys = [[0.0, Vector2(L + 1.5, mid), 1.0]]
	var qb_down := -1.0
	var rb_down := -1.0
	var wr_down := -1.0
	var hero_keys: Array = []
	var hero_down := -1.0
	var caption := ""
	var who := def_name(hero_slot)
	match typ:
		"stuff":
			qb_keys += [[0.5, Vector2(L + 2.2, mid - 0.4)], [DS_DUR, Vector2(L + 3.0, mid - 0.6)]]
			rb_keys += [[0.6, Vector2(L + 2.2, mid - 0.4)], [1.7, Vector2(L - 1.4, mid + 2.0)], [2.1, Vector2(L - 1.9, mid + 2.2)]]
			rb_down = 1.75
			ds_ball_keys += [[0.6, Vector2(L + 2.2, mid - 0.4), 1.1], [1.7, Vector2(L - 1.4, mid + 2.0), 1.1], [2.1, Vector2(L - 1.9, mid + 2.2), 0.3]]
			hero_keys = [[0.0, Vector2(L - 4.5, mid)], [0.4, Vector2(L - 4.2, mid + 0.5)], [1.7, Vector2(L - 1.7, mid + 2.0)], [2.0, Vector2(L - 2.3, mid + 2.3)]]
			hero_down = 1.8
			caption = "%s STUFFS THE RUN!" % who.to_upper()
		"sack":
			qb_keys += [[1.2, Vector2(L + 6.5, mid)], [2.15, Vector2(L + 6.6, mid + 0.2)], [2.5, Vector2(L + 7.4, mid + 0.4)]]
			qb_down = 2.2
			rb_keys += [[0.8, Vector2(L + 4.0, mid - 2.0)], [DS_DUR, Vector2(L + 4.0, mid - 2.0)]]
			ds_ball_keys += [[1.2, Vector2(L + 6.5, mid), 1.2], [2.15, Vector2(L + 6.6, mid + 0.2), 1.2], [2.5, Vector2(L + 7.4, mid + 0.4), 0.3]]
			var side := 3.9 if hero_slot in ["RE", "NT"] else -3.9
			hero_keys = [[0.0, Vector2(L - 0.8, mid + side)], [0.9, Vector2(L + 1.6, mid + side * 1.3)], [2.15, Vector2(L + 6.5, mid + 0.5)], [2.5, Vector2(L + 7.3, mid + 0.6)]]
			hero_down = 2.25
			caption = "%s SACKS THE QB!" % who.to_upper()
		"breakup", "pick":
			qb_keys += [[1.0, Vector2(L + 6.0, mid)], [DS_DUR, Vector2(L + 6.2, mid)]]
			rb_keys += [[1.0, Vector2(L + 4.5, mid + 2.5)], [DS_DUR, Vector2(L + 4.5, mid + 2.5)]]
			var catch_pt := Vector2(L - 9.2, mid - 11.3)
			hero_keys = [[0.0, Vector2(L - 6.0, mid - 14.0)], [1.0, Vector2(L - 6.6, mid - 13.4)], [2.3, catch_pt]]
			ds_ball_keys += [[1.0, Vector2(L + 6.0, mid), 1.5], [1.4, Vector2(L + 6.0, mid), 1.8], [1.85, (Vector2(L + 6.0, mid) + catch_pt) * 0.5, 7.0], [2.3, catch_pt, 1.6]]
			if typ == "pick":
				hero_keys += [[3.4, Vector2(L + 1.0, mid - 7.0)]]
				ds_ball_keys += [[3.4, Vector2(L + 1.0, mid - 7.0), 1.1]]
				caption = "%s PICKS IT OFF!" % who.to_upper()
			else:
				hero_keys += [[2.8, catch_pt + Vector2(-1.0, 0.6)]]
				ds_ball_keys += [[2.75, catch_pt + Vector2(-2.0, 2.0), 0.1]]
				wr_down = 2.4
				caption = "%s BREAKS IT UP!" % who.to_upper()
	ds_add(make_skill(oc, oh, 7, ds_root), qb_keys, qb_down)
	ds_add(make_skill(oc, oh, 28, ds_root), rb_keys, rb_down)
	ds_add(make_skill(oc, oh, 11, ds_root), wr_keys, wr_down)
	ds_add(make_skill(oc, oh, 84, ds_root), [[0.0, Vector2(L + 0.5, mid + 14.0)], [2.0, Vector2(L - 8.0, mid + 13.0)], [DS_DUR, Vector2(L - 9.0, mid + 12.0)]])
	# your defense
	var spots := {"LE": Vector2(L - 0.8, mid - 3.9), "DT": Vector2(L - 0.8, mid - 1.3), "NT": Vector2(L - 0.8, mid + 1.3), "RE": Vector2(L - 0.8, mid + 3.9),
		"WLB": Vector2(L - 4.5, mid - 4.0), "MLB": Vector2(L - 4.5, mid), "SLB": Vector2(L - 4.5, mid + 4.0),
		"CB1": Vector2(L - 6.0, mid - 14.0), "CB2": Vector2(L - 6.0, mid + 14.0), "FS": Vector2(L - 12.0, mid - 5.0), "SS": Vector2(L - 10.0, mid + 5.0)}
	for sl in DEF_SLOTS:
		var pid := String(lineup.get(sl, ""))
		var num := int(player_info(pid).get("num", 0))
		var role := String(SLOT_POS.get(sl, "LB"))
		var fig: Dictionary
		match role:
			"DL":
				fig = make_lineman(HOME_JERSEY, HOME_HELMET, num, ds_root)
			"LB":
				fig = make_lineman(HOME_JERSEY, HOME_HELMET, num, ds_root, 0.88, 0.97)
			_:
				fig = make_skill(HOME_JERSEY, HOME_HELMET, num, ds_root)
		var p0: Vector2 = spots[sl]
		if sl == hero_slot and not hero_keys.is_empty():
			ds_add(fig, hero_keys, hero_down)
			var tag := Label3D.new()
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.no_depth_test = true
			tag.text = "★ " + def_name(sl)
			small_tag(tag)
			tag.modulate = Color(0.5, 0.85, 1.0)
			tag.position = Vector3(0, 2.8, 0)
			(fig["root"] as Node3D).add_child(tag)
		else:
			ds_add(fig, [[0.0, p0], [0.8, p0 + Vector2(0.6, 0.0)], [DS_DUR, p0 + Vector2(2.5 if role != "DL" else 0.5, 0.0)]])
	# ball
	ds_ball = MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.16
	bm.height = 0.32
	(ds_ball as MeshInstance3D).mesh = bm
	(ds_ball as MeshInstance3D).scale = Vector3(1.6, 1.0, 1.0)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.45, 0.22, 0.1)
	(ds_ball as MeshInstance3D).material_override = bmat
	ds_root.add_child(ds_ball)
	ds_caption.text = ""
	ds_caption.set_meta("text", caption)
	ds_look = Vector3(L, 0.5, mid)
	ds_cam.position = Vector3(L + 13.0, 11.0, mid + 19.0)
	ds_cam.look_at(ds_look)
	update_def_show(0.0)


func ds_interp(keys: Array, t: float) -> Vector2:
	if keys.size() == 1 or t <= float(keys[0][0]):
		return keys[0][1]
	for i in range(1, keys.size()):
		var a: Array = keys[i - 1]
		var b: Array = keys[i]
		if t <= float(b[0]):
			var k := (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001)
			return (a[1] as Vector2).lerp(b[1], k)
	return keys[keys.size() - 1][1]


func update_def_show(delta: float) -> void:
	if state != "def_show" or ds_root == null:
		return
	ds_t += delta
	for a in ds_actors:
		var keys: Array = a["keys"]
		var p := ds_interp(keys, ds_t)
		var p2 := ds_interp(keys, ds_t + 0.05)
		var v := (p2 - p) / 0.05
		var down: bool = float(a["down_t"]) >= 0.0 and ds_t >= float(a["down_t"])
		animate_fig(a["fig"], p, v, down, maxf(delta, 0.016))
	# ball
	var bp := ds_interp(ds_ball_keys, ds_t)
	var bh := 1.0
	for i in range(1, ds_ball_keys.size()):
		var k0: Array = ds_ball_keys[i - 1]
		var k1: Array = ds_ball_keys[i]
		if ds_t <= float(k1[0]):
			var f := clampf((ds_t - float(k0[0])) / maxf(float(k1[0]) - float(k0[0]), 0.001), 0.0, 1.0)
			bh = lerpf(float(k0[2]), float(k1[2]), f)
			break
		bh = float(k1[2])
	ds_ball.position = Vector3(bp.x, bh, bp.y)
	ds_look = ds_look.lerp(Vector3(bp.x, 0.6, bp.y), minf(1.0, maxf(delta, 0.016) * 3.0))
	ds_cam.position = ds_cam.position.lerp(Vector3(bp.x + 12.0, 10.0, bp.y + 17.0), minf(1.0, maxf(delta, 0.016) * 2.0))
	ds_cam.look_at(ds_look)
	if ds_t > 1.9 and ds_caption.text == "":
		ds_caption.text = String(ds_caption.get_meta("text", ""))
		cam_shake = 0.3
		play_sfx("smack", 0.1, -4.0)
	if ds_t >= DS_DUR:
		next_ds_play()


func next_ds_play() -> void:
	ds_idx += 1
	if ds_idx < ds_list.size():
		start_ds_play()
	else:
		end_def_show()


func end_def_show() -> void:
	if ds_root:
		ds_root.queue_free()
	ds_root = null
	if ds_caption:
		ds_caption.queue_free()
	ds_caption = null
	if ds_cam:
		ds_cam.queue_free()
	ds_cam = null
	if ds_prev_cam and is_instance_valid(ds_prev_cam):
		ds_prev_cam.make_current()
	if ball_node:
		ball_node.visible = true
	state = "after_play"
	var cb := ds_after
	ds_after = Callable()
	if cb.is_valid():
		cb.call()


# ================================================================== FIRST-TIME COACH TIPS (playtest onboarding)

var tips_seen := {}   # saved: each tip shows once per career
var tip_panel: Label
var tip_t := 0.0


## A coach's tip in the corner, shown once per career. Doesn't pause anything; fades after a while.
const COACH_TIPS_ON := false   # turned off for now


func coach_tip(id: String, text: String, secs: float = 16.0) -> void:
	if not COACH_TIPS_ON or tips_seen.has(id):
		return
	tips_seen[id] = true
	if tip_panel == null:
		tip_panel = Label.new()
		tip_panel.add_theme_font_size_override("font_size", 16)
		tip_panel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip_panel.custom_minimum_size = Vector2(430, 0)
		tip_panel.size = Vector2(430, 0)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.03, 0.06, 0.12, 0.94)
		sb.border_color = Color(0.4, 0.85, 0.5)
		sb.set_border_width_all(2)
		sb.border_width_left = 6
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(14)
		tip_panel.add_theme_stylebox_override("normal", sb)
		ui_layer.add_child(tip_panel)
	tip_panel.text = "COACH'S TIP\n" + text
	tip_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	tip_panel.position = Vector2(vp.x - 446.0, vp.y * 0.5 - tip_panel.size.y * 0.5)
	tip_panel.modulate.a = 1.0
	tip_panel.show()
	tip_t = secs


func update_tip(real: float) -> void:
	if tip_panel == null or not tip_panel.visible:
		return
	if not COACH_TIPS_ON:
		tip_panel.hide()
		return
	tip_t -= real
	if tip_t < 1.0:
		tip_panel.modulate.a = maxf(tip_t, 0.0)
	if tip_t <= 0.0:
		tip_panel.hide()


func town_tips() -> void:
	if in_camp:
		return
	coach_tip("town", "Hearthfield is your home base between games.\n• ENERGY: you get 3 every week. Each Practice Field session costs 1: Weight Room = +1 stat point, Drills = +60 XP and +10% stats next game.\n• Energy refills after every game, so use it all.\n• When you're ready, pick the STADIUM on the map for the next game.", 24.0)
	if points > 0 or tree_points > 0:
		coach_tip("points", "You have points to spend!\n• STAT POINTS (P): raise your core stats. Each point makes you better on every play.\n• SKILL POINTS (T): unlock perks in your skill tree. You get one per level.\n• POWERS path: upgrade Blink and Haste.", 22.0)


# ================================================================== PLAY NOW: league select

var exhibition := false   # Play Now in a league other than your career's: don't save
var lp_root: Control

const LEAGUE_LOOK = DataLeagues.LEAGUE_LOOK   # data/leagues.gd


func show_league_pick() -> void:
	state = "league_pick"
	center.hide()
	close_league_pick()
	var vp := get_viewport().get_visible_rect().size
	lp_root = Control.new()
	lp_root.size = vp
	ui_layer.add_child(lp_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.06, 0.9)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lp_root.add_child(dim)
	var title := ui_label("CHOOSE YOUR LEAGUE", 64, GOLD_TXT, italic_font, 14)
	title.size = Vector2(vp.x, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, vp.y * 0.07)
	lp_root.add_child(title)
	var sub := ui_label("PLAY NOW  ·  click a league or press its number", 18, Color(0.75, 0.8, 0.95), null, 5)
	sub.size = Vector2(vp.x, 30)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(0, vp.y * 0.07 + 88)
	lp_root.add_child(sub)
	var sv := save_info()
	var career_lg := int(sv.get("league_idx", -1)) if not sv.is_empty() else -1
	var n := LEAGUES.size()
	var cw := minf(300.0, (vp.x - 120.0) / float(n) - 24.0)
	var ch := 380.0
	var total := cw * n + 24.0 * (n - 1)
	var x0 := (vp.x - total) * 0.5
	var y0 := vp.y * 0.3
	for i in n:
		var lg: Dictionary = LEAGUES[i]
		var look: Dictionary = LEAGUE_LOOK[i]
		var lc: Color = look["col"]
		var card := SlantBox.new()
		card.size = Vector2(cw, ch)
		card.position = Vector2(x0 + i * (cw + 24.0), y0)
		card.c1 = Color(lc.r * 0.25, lc.g * 0.25, lc.b * 0.3, 0.95)
		card.c2 = Color(0.02, 0.03, 0.08, 0.95)
		card.border = lc
		card.border_w = 3.0
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		lp_root.add_child(card)
		var num := ui_label(str(i + 1), 72, lc, italic_font, 12)
		num.position = Vector2(26, 6)
		card.add_child(num)
		var tag := ui_label(String(look["tag"]), 16, Color.BLACK, null, 0)
		var tag_bg := ColorRect.new()
		tag_bg.color = lc
		tag_bg.size = Vector2(96, 24)
		tag_bg.position = Vector2(cw - 120, 26)
		tag_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tag_bg)
		tag.size = Vector2(96, 24)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.position = Vector2(cw - 120, 27)
		card.add_child(tag)
		var nm := ui_label(String(lg["name"]).to_upper(), 30, Color.WHITE, italic_font, 8)
		nm.position = Vector2(24, 100)
		nm.size = Vector2(cw - 40, 40)
		card.add_child(nm)
		for pp in n:   # difficulty pips
			var pip := ColorRect.new()
			pip.color = lc if pp <= i else Color(1, 1, 1, 0.12)
			pip.size = Vector2(30, 10)
			pip.position = Vector2(26 + pp * 36, 150)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(pip)
		var bl := ui_label(String(look["blurb"]), 15, Color(0.85, 0.88, 0.95), null, 3)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.size = Vector2(cw - 48, 70)
		bl.position = Vector2(24, 178)
		card.add_child(bl)
		var teams := ""
		var tl: Array = lg["teams"]
		for t in 4:
			teams += String(tl[t]) + "\n"
		teams += "+ %d more" % (tl.size() - 4)
		var tlab := ui_label(teams, 13, Color(0.65, 0.7, 0.82), null, 3)
		tlab.position = Vector2(24, 252)
		card.add_child(tlab)
		if i == career_lg:
			var yours := ui_label("YOUR CAREER", 14, Color(0.4, 1.0, 0.5), null, 4)
			yours.position = Vector2(24, ch - 30)
			card.add_child(yours)
		var idx := i
		var on_click := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				pick_league(idx)
		card.gui_input.connect(on_click)
		var on_enter := func() -> void:
			card.glow = 1.0
			card.queue_redraw()
		var on_exit := func() -> void:
			card.glow = 0.0
			card.queue_redraw()
		card.mouse_entered.connect(on_enter)
		card.mouse_exited.connect(on_exit)
	var foot := ui_label("A league other than your career's is an exhibition: nothing gets saved.     [Esc] Back", 15, Color(0.6, 0.65, 0.78), null, 4)
	foot.size = Vector2(vp.x, 24)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.position = Vector2(0, y0 + ch + 36)
	lp_root.add_child(foot)


func close_league_pick() -> void:
	if lp_root and is_instance_valid(lp_root):
		lp_root.queue_free()
	lp_root = null


func pick_league(i: int) -> void:
	if state != "league_pick":
		return
	close_league_pick()
	play_now(i)


# ================================================================== TOUCH vs BULLET passes

var throw_power := 0.5
var throw_arc := 3.0
var charge_key := 0        # receiver key being held (0 = not charging)
var charge_t := 0.0
var power_bar: ProgressBar
var power_lbl: Label
const CHARGE_FULL := 0.55  # seconds of holding for a full-power bullet


func start_throw_charge(key: int) -> void:
	if charge_key != 0 or receiver_with_key(key).is_empty():
		return
	charge_key = key
	charge_t = 0.0
	if power_bar == null:
		power_bar = ProgressBar.new()
		power_bar.show_percentage = false
		power_bar.min_value = 0.0
		power_bar.max_value = 1.0
		power_bar.custom_minimum_size = Vector2(320, 22)
		power_bar.add_theme_stylebox_override("background", flat_box(Color(0.02, 0.035, 0.07, 0.85), GOLD, 2, 8, 0))
		power_bar.add_theme_stylebox_override("fill", flat_box(Color(0.5, 0.85, 1.0), Color(0, 0, 0, 0), 0, 6, 0))
		power_bar.anchor_left = 0.5
		power_bar.anchor_right = 0.5
		power_bar.anchor_top = 0.72
		power_bar.anchor_bottom = 0.72
		power_bar.offset_left = -160
		power_bar.offset_right = 160
		ui_layer.add_child(power_bar)
		power_lbl = Label.new()
		power_lbl.add_theme_font_size_override("font_size", 18)
		power_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		power_lbl.add_theme_constant_override("outline_size", 6)
		power_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		power_lbl.anchor_left = 0.5
		power_lbl.anchor_right = 0.5
		power_lbl.anchor_top = 0.72
		power_lbl.anchor_bottom = 0.72
		power_lbl.offset_left = -160
		power_lbl.offset_right = 160
		power_lbl.offset_top = -30
		power_lbl.offset_bottom = -4
		ui_layer.add_child(power_lbl)
	power_bar.value = 0.0
	power_bar.visible = true
	power_lbl.visible = true
	power_lbl.text = "LOB"


func throw_key_held(key: int) -> bool:
	return Input.is_physical_key_pressed(KEY_1 + key - 1) or Input.is_physical_key_pressed(KEY_KP_1 + key - 1)


func update_throw_charge(delta: float) -> void:
	if charge_key == 0:
		return
	if pass_state != "qb_pocket" or state != "play":
		cancel_throw_charge()   # sacked or the play ended mid wind-up
		return
	if ult_freeze:
		return   # hold the wind-up while the game is frozen
	charge_t += delta / maxf(Engine.time_scale, 0.01)
	var p := clampf(charge_t / CHARGE_FULL, 0.0, 1.0)
	power_bar.value = p
	var fill := Color(0.5, 0.85, 1.0).lerp(Color(1.0, 0.45, 0.15), p)
	(power_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = fill
	power_lbl.text = "LOB" if p < 0.3 else ("BULLET!" if p > 0.75 else "TOUCH")
	if not throw_key_held(charge_key):
		var key := charge_key
		cancel_throw_charge()
		throw_power = p
		qb_throw(key)


func cancel_throw_charge() -> void:
	charge_key = 0
	charge_t = 0.0
	if power_bar:
		power_bar.visible = false
		power_lbl.visible = false


# ---- hand-built lineman clips (bone rotations on top of the model's rest pose)

func line_bone_short(bn: String) -> String:
	var sh := bn
	for pre in ["mixamorig:", "mixamorig_", "mixamorig"]:
		if sh.begins_with(pre):
			sh = sh.substr(pre.length())
			break
	return sh


## Bone -> list of [axis, degrees] applied in order, plus "_dy" (hip drop, rig units).
## t goes 0..1 over one cycle. Engaged = punching and driving his feet.
func line_pose(t: float, engaged: bool) -> Dictionary:
	var pu := 0.0
	if engaged:
		pu = smoothstep(0.12, 0.32, t) - smoothstep(0.62, 0.92, t)
	var step := sin(t * TAU) * (1.0 if engaged else 0.25)
	var hip := 52.0
	var knee := 80.0
	var lean := 11.0 + 5.0 * pu
	var X := Vector3.RIGHT
	var Y := Vector3.UP
	var Z := Vector3.BACK
	var arm_x := lerpf(48.0, 110.0, pu)
	var arm_y := lerpf(38.0, 26.0, pu)
	var arm_z := lerpf(-10.0, -6.0, pu)
	var elbow := lerpf(75.0, 12.0, pu)
	var dy := -20.0 - 3.5 * (1.0 - absf(sin(t * TAU))) if engaged else -23.0
	return {
		"LeftUpLeg": [[X, -(hip + 7.0 * step)], [Z, -9.0]],
		"RightUpLeg": [[X, -(hip - 7.0 * step)], [Z, 9.0]],
		"LeftLeg": [[X, knee + 8.0 * step]],
		"RightLeg": [[X, knee - 8.0 * step]],
		"LeftFoot": [[X, -(knee - hip) - step]],
		"RightFoot": [[X, -(knee - hip) + step]],
		"Spine": [[X, lean]],
		"Spine1": [[X, lean]],
		"Spine2": [[X, lean * 0.7]],
		"Neck": [[X, -lean * 1.2]],
		"Head": [[X, -lean]],
		"LeftArm": [[X, arm_x], [Y, arm_y], [Z, arm_z]],
		"RightArm": [[X, arm_x], [Y, -arm_y], [Z, -arm_z]],
		"LeftForeArm": [[X, elbow]],
		"RightForeArm": [[X, elbow]],
		"_dy": dy,
	}


func make_line_clip(skel: Skeleton3D, prefix: String, engaged: bool, length: float) -> Animation:
	var anim := Animation.new()
	anim.length = length
	anim.loop_mode = Animation.LOOP_LINEAR
	var frames := 16
	var tracks := {}
	var hips := -1
	for b in skel.get_bone_count():
		var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr, NodePath(prefix + ":" + skel.get_bone_name(b)))
		tracks[b] = tr
		if line_bone_short(skel.get_bone_name(b)) == "Hips":
			hips = b
	var ptr := -1
	if hips >= 0:
		ptr = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(ptr, NodePath(prefix + ":" + skel.get_bone_name(hips)))
	for f in frames + 1:
		var t := float(f) / float(frames)
		var pose := line_pose(fmod(t, 1.0), engaged)
		for b in skel.get_bone_count():
			var q := skel.get_bone_rest(b).basis.get_rotation_quaternion()
			var short := line_bone_short(skel.get_bone_name(b))
			if pose.has(short):
				for pair in pose[short]:
					q = q * Quaternion((pair[0] as Vector3), deg_to_rad(float(pair[1])))
			anim.rotation_track_insert_key(tracks[b], t * length, q)
		if ptr >= 0:
			anim.position_track_insert_key(ptr, t * length, skel.get_bone_rest(hips).origin + Vector3(0.0, float(pose["_dy"]), 0.0))
	return anim


# ================================================================== AI receiver after the catch

var ai_carrier := false
var ai_dir := Vector2(1, 0)
var ai_move_cd := 0.0


## Steers the receiver after a catch: north toward the end zone, sliding away
## from defenders in front of him, staying off the sideline, and throwing in
## the odd juke or spin when someone closes in.
func ai_carrier_input(delta: float) -> Vector2:
	var want := Vector2(1.0, 0.0)
	var closest := 99.0
	for d in defenders:
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		var dp: Vector2 = d["pos"]
		if dp.x < pos.x - 1.5:
			continue   # already behind him
		var away := pos - dp
		var dist := away.length()
		if dist > 9.0 or dist < 0.01:
			continue
		closest = minf(closest, dist)
		var w := (9.0 - dist) / 9.0
		w = w * w * 2.4
		# Mostly cut sideways around him, a little bit of backing off
		var lat := Vector2(away.x * 0.25, away.y if absf(away.y) > 0.3 else (1.0 if pos.y < FIELD_W * 0.5 else -1.0))
		want += lat.normalized() * w
	if pos.y < 4.0:
		want.y += (4.0 - pos.y) * 0.6
	elif pos.y > FIELD_W - 4.0:
		want.y -= (pos.y - (FIELD_W - 4.0)) * 0.6
	want.x = maxf(want.x, 0.35)   # always keep gaining ground
	ai_dir = ai_dir.lerp(want.normalized(), minf(1.0, delta * 7.0)).normalized()
	ai_move_cd = maxf(ai_move_cd - delta, 0.0)
	if closest < 2.4 and ai_move_cd <= 0.0 and catch_grace <= 0.0:
		ai_move_cd = 1.2
		if randf() < 0.55:
			try_spin()
	return ai_dir


# ================================================================== COLLISION (players bump instead of overlapping)

## Every player is a circle. Overlapping circles are pushed apart, heavier
## players moving less, so linemen form a real wall, defenders have to run
## around blockers and the runner squeezes through gaps. The runner and
## defenders don't push each other (that contact is a tackle attempt), and a
## blocker and the man he's locked onto keep the spacing the block sets.
func resolve_collisions() -> void:
	var bodies: Array = []   # [kind, ref, radius, mass]  kind 0 = you/the ball carrier
	bodies.append([0, null, 0.42, 1.4 + stat_val("break_tackle") * 0.01])
	for d in defenders:
		if float(d["stun"]) > 0.0:
			continue   # beaten or on the ground
		var big := String(d.get("role", "")) == "DL"
		bodies.append([1, d, 0.5 if big else 0.42, 2.2 if big else 1.2])
	for ol in linemen:
		bodies.append([2, ol, 0.5, 2.4])
	for r in receivers:
		bodies.append([3, r, 0.4, 0.9])
	var n := bodies.size()
	for _pass in 2:
		for i in n:
			for k2 in range(i + 1, n):
				var a: Array = bodies[i]
				var b: Array = bodies[k2]
				var ka: int = a[0]
				var kb: int = b[0]
				if (ka == 0 and kb == 1) or (ka == 1 and kb == 0):
					continue
				if ka == 2 and kb == 1 and engaged_pair(a[1], b[1]):
					continue
				if ka == 1 and kb == 2 and engaged_pair(b[1], a[1]):
					continue
				var pa := body_pos(a)
				var pb := body_pos(b)
				var dvec := pb - pa
				var dist := dvec.length()
				var min_d: float = float(a[2]) + float(b[2])
				if dist >= min_d:
					continue
				var nrm := dvec / dist if dist > 0.001 else Vector2(0, 1)
				var over := min_d - dist
				var ma: float = a[3]
				var mb: float = b[3]
				# Teammates make room for the ball carrier rather than walling him in
				if ka == 0 and kb >= 2:
					ma = 5.0
				elif kb == 0 and ka >= 2:
					mb = 5.0
				set_body_pos(a, pa - nrm * over * (mb / (ma + mb)))
				set_body_pos(b, pb + nrm * over * (ma / (ma + mb)))
				# The runner slides along whoever he bumps instead of sticking
				if ka == 0 and vel.dot(nrm) > 0.0:
					vel -= nrm * vel.dot(nrm)
				elif kb == 0 and vel.dot(-nrm) > 0.0:
					vel += nrm * vel.dot(-nrm)


func engaged_pair(ol: Dictionary, d: Dictionary) -> bool:
	if ol.get("lead", false):
		return bool(ol.get("engaged", false)) and is_same(ol.get("def"), d)
	return String(ol.get("state", "")) == "locked" and is_same(ol.get("target"), d)


func body_pos(b: Array) -> Vector2:
	if int(b[0]) == 0:
		return pos
	return (b[1] as Dictionary)["pos"]


func set_body_pos(b: Array, p: Vector2) -> void:
	if int(b[0]) == 0:
		pos = p
	else:
		(b[1] as Dictionary)["pos"] = p


# ================================================================== MANA + ABILITIES

const MANA_MAX := 100.0
const MANA_REGEN := 7.0     # per second during a play
const ABILITIES = DataSkills.ABILITIES   # data/skills.gd
var mana := MANA_MAX
var iron_t := 0.0
var iron_fx := false
var haste_t := 0.0
var mana_bar: ProgressBar
var ability_lbl: RichTextLabel


func abilities_usable() -> bool:
	if state != "play" or ai_carrier:
		return false
	if career_pos == "QB" and (pass_state == "qb_air" or pass_state == "ball_ctrl"):
		return false
	return true


func try_ability(k: int) -> bool:
	for ab in ABILITIES:
		if int(ab["key"]) != k:
			continue
		if not abilities_usable():
			return true
		var aid := String(ab["id"])
		if aid == "blink" and blink_left <= 0:
			popup(pos, "Blink used up (" + ("this drive" if rank("blink_charge") >= 1 else "this game: upgrade it in the POWERS skill path") + ")", Color(0.7, 0.6, 1.0))
			return true
		if aid == "shock" and not shock_unlocked():
			popup(pos, "Shockwave is locked: RBs unlock it deep in the POWER skill path" if career_pos == "RB" else "Shockwave is a running back power", Color(1.0, 0.6, 0.35))
			return true
		if aid == "ki":
			if career_pos != "RB":
				popup(pos, "Ki Blast is a running back power", Color(1.0, 0.85, 0.3))
				return true
			if float(ab_cd.get("ki", 0.0)) > 0.0 or ki_charging:
				return true
			if rank("spirit_cannon") > 0 and not ki_beam_used:
				ki_start_charge()   # hold to charge the beam, tap for a normal blast
			else:
				ab_cd["ki"] = ABILITY_CD["ki"]
				cast_ki()
			return true
		if aid == "haste" and haste_used:
			popup(pos, "Haste used " + ("this play" if rank("second_wind") > 0 else "this drive"), Color(0.5, 1.0, 0.9))
			return true
		if float(ab_cd.get(aid, 0.0)) > 0.0:
			popup(pos, "%s: %ds" % [ab["name"], int(ceil(float(ab_cd[aid])))], Color(0.7, 0.75, 0.9))
			return true
		if ABILITY_CD.has(aid):
			ab_cd[aid] = ABILITY_CD[aid]
		match String(ab["id"]):
			"blink":
				blink_left -= 1
				cast_blink()
			"shock":
				cast_shockwave()
			"iron":
				iron_t = 2.5
				popup(pos, "IRON SKIN", Color(1.0, 0.85, 0.3))
				play_sfx("chime", 0.05, -4.0)
			"haste":
				haste_used = true
				haste_t = haste_dur()
				popup(pos, "HASTE", Color(0.5, 1.0, 0.9))
				play_sfx("whoosh", 0.1, -3.0)
		return true
	return false


## Teleport 3.5 yards where you're heading. Anyone right next to you loses you.
func cast_blink() -> void:
	var dir := read_move_input()
	if dir.length() < 0.2:
		dir = vel.normalized() if vel.length() > 0.5 else Vector2(1, 0)
	dir = dir.normalized()
	var from := pos
	dust(from, 10, 1.2, 0.6)
	pos += dir * blink_dist()
	pos.y = clampf(pos.y, 0.3, FIELD_W - 0.3)
	var stun_r := 3.0 if rank("blink_master") > 0 else 1.2
	for d in defenders:
		if (d["pos"] as Vector2).distance_to(from) < stun_r and float(d["stun"]) <= 0.0:
			d["stun"] = 0.9 if rank("blink_master") > 0 else 0.3
	dust(pos, 10, 1.2, 0.6)
	popup(pos, "BLINK!", Color(0.7, 0.6, 1.0))
	play_sfx("whoosh", 0.15, -2.0)
	impact(0.03)


## Slam the ground: everyone within 3.6 yards is blown back and knocked down.
## SHOCKWAVE (RB only, POWER path). A cinematic: the game freezes, black bars slide in,
## the camera drops to a low angle while Josh gathers energy, then he slams the ground:
## white flash, a triple ring of force rips outward in slow motion, cracks split the turf,
## rocks fly and every defender within 4 yards is launched off his feet.
func shock_unlocked() -> bool:
	return career_pos == "RB" and rank("shockwave") > 0


const SHOCK_RADIUS := 4.0
const SHOCK_CHARGE := 0.62    # seconds (real time) of frozen wind-up before the slam
const SHOCK_TOTAL := 1.9      # whole cinematic, real time

var shock_t := -1.0           # < 0 = no cinematic running
var shock_ms := 0
var shock_root: Node3D
var shock_ui: Control
var shock_parts: Array = []   # [{n, kind, ...}]
var shock_center := Vector2.ZERO
var shock_slammed := false
var shock_cam_from := Vector3.ZERO


func cast_shockwave() -> void:
	if shock_t >= 0.0:
		return
	shock_t = 0.0
	shock_ms = Time.get_ticks_msec()
	shock_slammed = false
	shock_center = pos
	shock_cam_from = cam.position
	# Freeze the play while he winds up (same guard the ultimate uses, so nothing else unfreezes it)
	Engine.time_scale = 0.0
	ult_freeze = true
	var safety := func() -> void:
		if ult_freeze and shock_t >= 0.0:
			ult_freeze = false
			Engine.time_scale = 1.0
	get_tree().create_timer(3.5, true, false, true).timeout.connect(safety)
	build_shock_fx()
	play_sfx("whoosh", 0.0, -2.0)
	play_sfx("roar", 0.0, -14.0)


func shock_mat(c: Color, alpha: float, add := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if add:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.no_depth_test = false
	return m


func build_shock_fx() -> void:
	if shock_root:
		shock_root.queue_free()
	shock_parts = []
	shock_root = Node3D.new()
	add_child(shock_root)
	var c3 := Vector3(shock_center.x, 0.0, shock_center.y)
	shock_root.position = c3
	# Charge-up: a glowing core in his chest + a column of light + sparks being pulled in
	var core := MeshInstance3D.new()
	var cs := SphereMesh.new()
	cs.radius = 0.5
	cs.height = 1.0
	core.mesh = cs
	core.material_override = shock_mat(Color(1.0, 0.6, 0.2), 0.9)
	core.position = Vector3(0, 1.1, 0)
	core.scale = Vector3.ONE * 0.05
	shock_root.add_child(core)
	shock_parts.append({"n": core, "kind": "core"})
	var col := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.55
	cyl.bottom_radius = 0.9
	cyl.height = 9.0
	cyl.radial_segments = 24
	cyl.cap_top = false
	cyl.cap_bottom = false
	col.mesh = cyl
	col.material_override = shock_mat(Color(1.0, 0.55, 0.15), 0.0)
	col.position = Vector3(0, 4.5, 0)
	shock_root.add_child(col)
	shock_parts.append({"n": col, "kind": "column"})
	for i in 26:
		var sp := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.05, 0.05, 0.42)
		sp.mesh = bm
		sp.material_override = shock_mat(Color(1.0, 0.85, 0.45), 0.95)
		var a := randf() * TAU
		var r := randf_range(2.5, 4.5)
		var start := Vector3(cos(a) * r, randf_range(0.2, 2.6), sin(a) * r)
		sp.position = start
		shock_root.add_child(sp)
		sp.look_at_from_position(start + c3, c3 + Vector3(0, 1.1, 0), Vector3.UP)
		sp.position = start
		shock_parts.append({"n": sp, "kind": "spark", "from": start, "delay": randf() * 0.25})
	# Slam pieces (hidden until the slam): 3 rings, a dome, a ground scorch and radial cracks
	var ring_cols := [Color(1.0, 0.95, 0.8), Color(1.0, 0.55, 0.15), Color(1.0, 0.3, 0.1)]
	for i in 3:
		var rg := MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = 0.82
		tor.outer_radius = 1.0
		tor.rings = 48
		tor.ring_segments = 8
		rg.mesh = tor
		rg.material_override = shock_mat(ring_cols[i], 0.95)
		rg.position = Vector3(0, 0.25 + i * 0.12, 0)
		rg.visible = false
		shock_root.add_child(rg)
		shock_parts.append({"n": rg, "kind": "ring", "delay": i * 0.07, "speed": [1.0, 0.82, 0.66][i]})
	var dome := MeshInstance3D.new()
	var ds := SphereMesh.new()
	ds.radius = 1.0
	ds.height = 1.0
	ds.is_hemisphere = true
	ds.radial_segments = 32
	ds.rings = 12
	dome.mesh = ds
	dome.material_override = shock_mat(Color(1.0, 0.7, 0.35), 0.35)
	dome.visible = false
	shock_root.add_child(dome)
	shock_parts.append({"n": dome, "kind": "dome"})
	var scorch := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = 1.0
	disk.bottom_radius = 1.0
	disk.height = 0.01
	disk.radial_segments = 32
	scorch.mesh = disk
	var sm := shock_mat(Color(0.12, 0.07, 0.03), 0.0, false)
	scorch.material_override = sm
	scorch.position = Vector3(0, 0.03, 0)
	scorch.scale = Vector3(1.6, 1, 1.6)
	scorch.visible = false
	shock_root.add_child(scorch)
	shock_parts.append({"n": scorch, "kind": "scorch"})
	for i in 12:
		var cr := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(1.0, 0.02, 0.09)
		cr.mesh = cb
		cr.material_override = shock_mat(Color(1.0, 0.5, 0.1), 0.95)
		var a2 := TAU * float(i) / 12.0 + randf_range(-0.2, 0.2)
		cr.rotation.y = -a2
		cr.position = Vector3(0, 0.04, 0)
		cr.visible = false
		shock_root.add_child(cr)
		shock_parts.append({"n": cr, "kind": "crack", "a": a2, "len": randf_range(2.2, 4.2)})
	# 2D layer: letterbox bars, vignette, title card
	if shock_ui:
		shock_ui.queue_free()
	var vp := get_viewport().get_visible_rect().size
	shock_ui = Control.new()
	shock_ui.size = vp
	shock_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(shock_ui)
	var vig := ColorRect.new()
	vig.color = Color(0.25, 0.06, 0.0, 0.0)
	vig.size = vp
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shock_ui.add_child(vig)
	var bar_h := vp.y * 0.12
	var top := ColorRect.new()
	top.color = Color(0, 0, 0, 0.96)
	top.size = Vector2(vp.x, bar_h)
	top.position = Vector2(0, -bar_h)
	shock_ui.add_child(top)
	var bot := ColorRect.new()
	bot.color = Color(0, 0, 0, 0.96)
	bot.size = Vector2(vp.x, bar_h)
	bot.position = Vector2(0, vp.y)
	shock_ui.add_child(bot)
	var tag := ui_label("POWER SKILL  ›››", 22, GOLD_TXT, italic_font, 6)
	tag.position = Vector2(vp.x * 0.06, vp.y - bar_h + 14)
	tag.modulate.a = 0.0
	shock_ui.add_child(tag)
	var title := ui_label("SHOCKWAVE", 104, Color(1.0, 0.62, 0.2), italic_font, 20)
	title.add_theme_color_override("font_outline_color", Color(0.25, 0.04, 0.0))
	title.reset_size()
	title.pivot_offset = title.size * 0.5
	title.position = Vector2(vp.x * 0.5 - title.size.x * 0.5, vp.y * 0.62)
	title.rotation = -0.06
	title.scale = Vector2(2.4, 2.4)
	title.modulate.a = 0.0
	shock_ui.add_child(title)
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(top, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(bot, "position:y", vp.y - bar_h, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(vig, "color:a", 0.35, 0.3)
	tw.tween_property(tag, "modulate:a", 1.0, 0.15).set_delay(0.12)
	tw.tween_property(title, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(SHOCK_CHARGE - 0.02)
	tw.tween_property(title, "modulate:a", 1.0, 0.06).set_delay(SHOCK_CHARGE - 0.02)
	tw.tween_property(vig, "color:a", 0.0, 0.5).set_delay(SHOCK_CHARGE)
	tw.tween_property(title, "position:x", title.position.x + 60.0, 0.9).set_delay(SHOCK_CHARGE + 0.2)
	tw.tween_property(title, "modulate:a", 0.0, 0.25).set_delay(SHOCK_TOTAL - 0.55)
	tw.tween_property(tag, "modulate:a", 0.0, 0.2).set_delay(SHOCK_TOTAL - 0.5)
	tw.tween_property(top, "position:y", -bar_h, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(SHOCK_TOTAL - 0.35)
	tw.tween_property(bot, "position:y", vp.y, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(SHOCK_TOTAL - 0.35)


## The moment of impact: knock everyone back, start the slow-mo, light up the rings.
func shock_slam() -> void:
	shock_slammed = true
	var hit := 0
	for d in defenders:
		var dp: Vector2 = d["pos"]
		var away := dp - shock_center
		if away.length() > SHOCK_RADIUS:
			continue
		var strength := 1.0 - away.length() / SHOCK_RADIUS * 0.6
		d["blocked"] = 0.0
		d["stun"] = 1.8
		d["kb"] = (away.normalized() if away.length() > 0.01 else Vector2(1, 0)) * 13.0 * strength
		d["air_v"] = 7.5 * strength   # launched off his feet
		d["air_h"] = 0.01
		hit += 1
	ult_freeze = false
	Engine.time_scale = 0.22   # slow motion while the wave rips outward
	slowmo_t = 0.75
	flash_rect.color = Color(1.0, 0.92, 0.75, 0.7)
	cam_shake = 0.9
	speed_amt = 1.0
	crowd_hype = 1.0
	play_sfx("smack", 0.0, 2.0)
	play_sfx("roar", 0.05, -6.0)
	popup(shock_center, "SHOCKWAVE!  x%d" % hit if hit > 0 else "SHOCKWAVE!", Color(1.0, 0.55, 0.25))
	# Rocks flung out of the crater
	var bm := BoxMesh.new()
	bm.size = Vector3(0.22, 0.18, 0.2)
	for i in 22:
		var a := randf() * TAU
		var v := Vector3(cos(a) * randf_range(3.0, 7.0), randf_range(4.0, 9.0), sin(a) * randf_range(3.0, 7.0))
		spawn_fx(bm, fx_mat(Color(0.42, 0.33, 0.22).lerp(Color(0.3, 0.5, 0.25), randf() * 0.5)), Vector3(shock_center.x, 0.3, shock_center.y), v,
			randf_range(0.9, 1.4), 16.0, 0.0, randf_range(6, 14))
	dust(shock_center, 34, 2.6, 0.05)
	for e in shock_parts:
		var k := String(e["kind"])
		if k in ["ring", "dome", "scorch", "crack"]:
			(e["n"] as Node3D).visible = true


## Runs every frame from features_process (real time, so it works while the game is frozen).
func update_shockwave() -> void:
	if shock_t < 0.0:
		return
	var now := Time.get_ticks_msec()
	shock_t = float(now - shock_ms) / 1000.0
	var t := shock_t
	if not shock_slammed and t >= SHOCK_CHARGE:
		shock_slam()
	var tc := clampf(t / SHOCK_CHARGE, 0.0, 1.0)
	var ts := maxf(t - SHOCK_CHARGE, 0.0)   # time since the slam
	if not rb_fig.is_empty() and is_instance_valid(rb_fig["body"]):
		var body: Node3D = rb_fig["body"]
		if t < SHOCK_CHARGE:
			body.position.y = sin(tc * PI * 0.5) * 0.35   # rises as he gathers power...
		elif ts < 0.12:
			body.position.y = lerpf(0.35, -0.12, ts / 0.12)   # ...and slams down
		else:
			body.position.y = lerpf(body.position.y, 0.0, 0.2)
	for e in shock_parts:
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			continue
		var mat := (n as MeshInstance3D).material_override as StandardMaterial3D
		match String(e["kind"]):
			"core":
				if t < SHOCK_CHARGE:
					n.scale = Vector3.ONE * (0.1 + tc * 0.9) * (1.0 + 0.12 * sin(t * 50.0))
				else:
					n.scale = Vector3.ONE * (1.0 + ts * 10.0)
					mat.albedo_color.a = maxf(0.0, 0.9 - ts * 4.0)
			"column":
				if t < SHOCK_CHARGE:
					mat.albedo_color.a = tc * 0.4
					n.scale = Vector3(1.0 - tc * 0.6, 1.0, 1.0 - tc * 0.6)
				else:
					n.scale = Vector3(0.4 + ts * 6.0, 1.0 + ts * 0.5, 0.4 + ts * 6.0)
					mat.albedo_color.a = maxf(0.0, 0.5 - ts * 2.5)
			"spark":
				var k := clampf((t - float(e["delay"])) / maxf(SHOCK_CHARGE - float(e["delay"]), 0.05), 0.0, 1.0)
				var from: Vector3 = e["from"]
				n.position = from.lerp(Vector3(0, 1.1, 0), k * k)
				n.visible = k < 1.0
			"ring":
				var rt := ts - float(e["delay"])
				if rt <= 0.0:
					n.scale = Vector3.ONE * 0.01
				else:
					var r := SHOCK_RADIUS * 1.6 * (1.0 - exp(-rt * 4.0 * float(e["speed"])))
					n.scale = Vector3(maxf(r, 0.01), maxf(1.0 + 1.2 * (1.0 - rt), 0.2), maxf(r, 0.01))
					mat.albedo_color.a = clampf(1.0 - rt * 0.9, 0.0, 0.95)
			"dome":
				var r2 := SHOCK_RADIUS * 1.3 * (1.0 - exp(-ts * 5.0))
				n.scale = Vector3(maxf(r2, 0.01), maxf(r2 * 0.55, 0.01), maxf(r2, 0.01))
				mat.albedo_color.a = clampf(0.4 - ts * 0.45, 0.0, 0.4)
			"scorch":
				mat.albedo_color.a = clampf(ts * 3.0, 0.0, 0.35) * clampf((SHOCK_TOTAL + 1.2 - t) / 1.2, 0.0, 1.0)
			"crack":
				var grow := clampf(ts / 0.25, 0.0, 1.0)
				var ln := float(e["len"]) * grow
				var a2 := float(e["a"])
				n.scale = Vector3(maxf(ln, 0.01), 1.0, 1.0)
				n.position = Vector3(cos(a2) * ln * 0.5, 0.04, sin(a2) * ln * 0.5)
				mat.albedo_color = Color(1.0, 0.5, 0.1).lerp(Color(0.15, 0.08, 0.04), clampf(ts / 1.2, 0.0, 1.0))
				mat.albedo_color.a = clampf((SHOCK_TOTAL + 1.2 - t) / 1.2, 0.0, 0.95)
	if t >= SHOCK_TOTAL + 1.2:
		end_shockwave()


func end_shockwave() -> void:
	shock_t = -1.0
	if ult_freeze:
		ult_freeze = false
		Engine.time_scale = 1.0
	if shock_root:
		shock_root.queue_free()
		shock_root = null
	if shock_ui:
		shock_ui.queue_free()
		shock_ui = null
	shock_parts = []
	if not rb_fig.is_empty() and is_instance_valid(rb_fig["body"]):
		(rb_fig["body"] as Node3D).position.y = 0.0


## Cinematic camera: low angle in front of him during the wind-up, then it whips up and back
## to watch the wave tear across the field. Returns false once it's done (normal camera takes over).
func shock_camera() -> bool:
	if shock_t < 0.0 or shock_t > SHOCK_TOTAL:
		return false
	var c3 := Vector3(shock_center.x, 0.0, shock_center.y)
	var t := shock_t
	var want_pos: Vector3
	var want_look: Vector3
	if t < SHOCK_CHARGE:
		var k := t / SHOCK_CHARGE
		var a := lerpf(PI - 0.9, PI - 0.55, k)   # behind and beside him (away from the linemen), slow orbit
		var r := lerpf(5.2, 4.2, k)
		want_pos = c3 + Vector3(cos(a) * r, lerpf(1.1, 1.5, k), sin(a) * r)
		want_look = c3 + Vector3(0, 1.25, 0)
		cam.position = cam.position.lerp(want_pos, 0.35 if t > 0.05 else 1.0)
	else:
		var ts := t - SHOCK_CHARGE
		var k2 := clampf(ts / 0.6, 0.0, 1.0)
		k2 = 1.0 - pow(1.0 - k2, 3.0)
		want_pos = c3 + Vector3(-6.0, 1.6, 4.0).lerp(Vector3(-10.0, 9.0, 9.0), k2)
		want_look = c3 + Vector3(0, lerpf(1.0, 0.0, k2), 0)
		cam.position = cam.position.lerp(want_pos, 0.25)
	if cam_shake > 0.0:
		var amp := cam_shake * 0.45
		cam.position += Vector3(randf_range(-amp, amp), randf_range(-amp, amp), randf_range(-amp, amp))
		cam_shake = maxf(cam_shake - 0.016, 0.0)
	cam_look = cam_look.lerp(want_look, 0.4)
	cam.look_at(cam_look, Vector3.UP)
	return true


func update_abilities(delta: float) -> void:
	for k in ab_cd:
		ab_cd[k] = maxf(float(ab_cd[k]) - delta, 0.0)
	iron_t = maxf(iron_t - delta, 0.0)
	haste_t = maxf(haste_t - delta, 0.0)
	if not rb_fig.is_empty() and (iron_t > 0.0 or iron_fx):
		var body: Node3D = rb_fig["body"]
		# Shimmer while Iron Skin is up
		body.scale = Vector3.ONE * (1.0 + 0.04 * sin(play_time * 30.0)) if iron_t > 0.0 else Vector3.ONE
		iron_fx = iron_t > 0.0
	if haste_t > 0.0 and fmod(play_time, 0.12) < delta:
		dust(pos, 2, 0.5)


func update_ability_ui(vp: Vector2, in_play: bool) -> void:
	if mana_bar == null:
		mana_bar = ProgressBar.new()
		mana_bar.show_percentage = false
		mana_bar.min_value = 0.0
		mana_bar.max_value = MANA_MAX
		mana_bar.custom_minimum_size = Vector2(300, 14)
		mana_bar.size = Vector2(300, 14)
		mana_bar.add_theme_stylebox_override("background", flat_box(Color(0.02, 0.03, 0.08, 0.85), Color(0.4, 0.5, 1.0), 2, 7, 0))
		mana_bar.add_theme_stylebox_override("fill", flat_box(Color(0.3, 0.5, 1.0), Color(0, 0, 0, 0), 0, 6, 0))
		ui_layer.add_child(mana_bar)
		ability_lbl = RichTextLabel.new()
		ability_lbl.bbcode_enabled = true
		ability_lbl.fit_content = true
		ability_lbl.scroll_active = false
		ability_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		ability_lbl.custom_minimum_size = Vector2(760, 0)
		ability_lbl.add_theme_font_size_override("normal_font_size", 16)
		ability_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		ability_lbl.add_theme_constant_override("outline_size", 5)
		ui_layer.add_child(ability_lbl)
	var show_it := false   # replaced by the ability bar
	mana_bar.visible = show_it
	ability_lbl.visible = show_it
	if not show_it:
		return
	mana_bar.value = mana
	mana_bar.position = Vector2((vp.x - 300.0) * 0.5, vp.y - 104.0)
	var parts := []
	for ab in ABILITIES:
		var ok := mana >= float(ab["cost"]) and not (String(ab["id"]) == "blink" and blink_left <= 0)
		var active := (String(ab["id"]) == "iron" and iron_t > 0.0) or (String(ab["id"]) == "haste" and haste_t > 0.0)
		var col := "#ffd84d" if active else ("#9fd0ff" if ok else "#5a6070")
		var extra := " (%d left)" % blink_left if String(ab["id"]) == "blink" else ""
		parts.append("[color=%s][b][%s][/b] %s %d%s[/color]" % [col, ab["label"], ab["name"], int(ab["cost"]), extra])
	ability_lbl.text = "[center]" + "     ".join(PackedStringArray(parts)) + "[/center]"
	ability_lbl.size.x = 760
	ability_lbl.position = Vector2((vp.x - 760.0) * 0.5, vp.y - 86.0)


# ================================================================== DRIVES (1 per half, you play every snap)

const DRIVES_PER_GAME := 2
var drive_num := 1
var drive_play := 0


func drive_start_moment() -> Dictionary:
	quarter_clock = QUARTER_SECS
	shuffle_book()   # new drive, new order of play cards
	first_hit_used = false   # UNSTOPPABLE / SLIPPERY: once per drive
	if rank("blink_charge") >= 1:
		blink_left = blink_charges()   # with Blink Recharge, Blink refreshes every drive
	if rank("second_wind") <= 0:
		haste_used = false             # Haste: once per drive
	ki_beam_used = false               # Spirit Cannon: once per drive
	fg_used = 0                        # Field General: uses per drive
	var q := 2 if drive_num <= 1 else 4   # you play the start of the 2nd and the 4th quarter; the rest is simulated
	var names := ["2nd Quarter", "4th Quarter"]
	return {"title": "%s — Your Drive" % names[clampi(drive_num - 1, 0, 1)], "down": 1, "dist": FIRST_DOWN_YDS,
		"ball": 25, "goal": "first_down", "q": q,
		"challenge": NO_QUEST}


## "2ND QTR" / "4TH QTR" for the scoreboards.
func period_name() -> String:
	return q_label(int(cur.get("q", 1))) + " QTR"


## After each snap: move the chains, or end the drive (TD, pick, turnover on downs).
func drive_advance() -> void:
	if lab_mode:
		lab_next_play()
		return
	var lp := last_play
	var ball := int(cur["ball"])
	var yards := int(lp.get("yards", 0))
	var down := int(cur["down"])
	var dist := int(cur["dist"])
	var goal := String(cur["goal"])
	var result := ""
	var new_ball := clampi(ball + yards, 1, 99)
	sim_lines = []
	if not in_camp:
		if down == 3:
			tb("home", "third_att", 1)
			if lp.get("td", false) or yards >= dist:
				tb("home", "third_cv", 1)
		if not lp.get("td", false) and goal == "first_down" and yards >= dist:
			tb("home", "fd", 1)
	if lp.get("td", false):
		result = "td"
	elif lp.get("reason", "") in ["int", "fumble"]:
		result = String(lp["reason"])
	elif goal == "first_down" and yards >= dist:
		down = 1
		dist = FIRST_DOWN_YDS
		goal = "first_down"
		if new_ball + dist >= 100:
			goal = "td"
			dist = 0
		sim_lines.append("FIRST DOWN! Move the chains.")
	else:
		down += 1
		if goal == "first_down":
			dist = maxi(dist - yards, 1)
			if new_ball + dist >= 100:
				goal = "td"
				dist = 0
		if down > 4:
			result = "downs"
	if result == "" and quarter_clock <= 0.0:
		result = "time"
	if result == "":
		if sim_lines.is_empty():
			sim_lines.append("Last play: %s%d yard%s." % ["+" if yards > 0 else "", yards, "" if absi(yards) == 1 else "s"])
		drive_play += 1
		var m := {"title": String(cur["title"]).split("  ·")[0], "down": down, "dist": dist, "ball": new_ball,
			"goal": goal, "q": int(cur["q"]),
			"challenge": NO_QUEST}
		moments.append(m)
		moment_idx = moments.size() - 1
		setup_moment()
		return
	# ---- drive over
	sim_lines = ["— YOUR DRIVE —"]
	var opp := opponent_name().split(" ")[1]
	var opp_start := 25   # where their first simulated drive starts
	match result:
		"td":
			sim_lines.append("TOUCHDOWN DRIVE! Extra point is good.")
		"int":
			sim_lines.append("Intercepted. Drive over.")
		"fumble":
			sim_lines.append("FUMBLE! Drive over.")
		"downs", "time":
			if result == "time":
				sim_lines.append("TIME! The half ran out.")
			if new_ball >= 60:
				# In range: the kicker bails you out (or doesn't)
				var make := clampf(0.95 - (100 - new_ball) * 0.008, 0.45, 0.92)
				if randf() < make:
					score_pts("home", 3, int(cur.get("q", 2)), quarter_clock, "LEGENDS %d-yd field goal" % (100 - new_ball + 17))
					sim_lines.append("Drive stalled at their %d. FIELD GOAL is good (+3)." % (100 - new_ball))
				else:
					opp_start = clampi(100 - new_ball, 20, 80)
					sim_lines.append("Drive stalled. The field goal is NO GOOD.")
			else:
				opp_start = clampi(100 - new_ball, 5, 95)
				sim_lines.append("Turnover on downs." if result == "downs" else "Drive over.")
	if result in ["int", "fumble"]:
		opp_start = clampi(100 - new_ball, 5, 95)
	tb("home", "top", int(QUARTER_SECS - quarter_clock))
	# The rest of this quarter, simulated play by play (they get the ball first)
	var q := int(cur.get("q", 2))
	sim_clock = quarter_clock
	var rest := sim_rest_of_quarter(q, "away", opp_start)
	if not rest.is_empty():
		sim_lines.append("— REST OF THE %s QUARTER —" % q_label(q))
		sim_lines.append_array(rest)
	drive_num += 1
	if drive_num > DRIVES_PER_GAME:
		var fl := sim_lines.duplicate()
		sim_lines = []
		show_sim_recap("FINAL WHISTLE", fl, Callable(self, "finish_game"))
		return
	sim_lines.append("— HALFTIME —  LEGENDS %d, %s %d" % [home_score, opp.to_upper(), away_score])
	sim_clock = QUARTER_SECS
	var q3 := sim_rest_of_quarter(3, other_side(first_recv), 25)
	sim_lines.append("— 3RD QUARTER —")
	sim_lines.append_array(q3)
	sim_lines.append("End of Q3:  LEGENDS %d — %d %s.  Your offense takes the field." % [home_score, away_score, opp.to_upper()])
	drive_play = 0
	moments.append(drive_start_moment())
	moment_idx = moments.size() - 1
	var hl := sim_lines.duplicate()
	sim_lines = []
	show_sim_recap("HALFTIME REPORT", hl, Callable(self, "start_next_drive"))


func start_next_drive() -> void:
	anime_banner("4TH QUARTER" if drive_num >= 2 else "YOUR DRIVE", Color(1.0, 0.85, 0.2))
	setup_moment()


## Body sizes by position: DL full size, LB in between, DBs slim.
func def_figure(role: String, jersey: Color, helm: Color, number: int) -> Dictionary:
	match role:
		"DL":
			return make_lineman(jersey, helm, number)
		"LB":
			return make_lineman(jersey, helm, number, null, 0.88, 0.97)
		"CB", "S":
			return make_skill(jersey, helm, number)
	return make_figure(jersey, helm, number)


# ================================================================== BLINK CHARGES + TV SCORE BUG + GAME CLOCK

var blink_left := 1
const QUARTER_SECS := 360.0   # 6:00 per quarter, one drive each
const CLOCK_RUNOFF := 20.0    # seconds that tick off between plays
var quarter_clock := QUARTER_SECS
var bug_panel: PanelContainer
var bug_lbl: RichTextLabel


## Blinks per play: 1 at the start, 2 from level 5, 3 from level 10.
## Blink starts weak: 1 use per GAME. The POWERS skill path makes it refresh every drive and adds charges.
func blink_charges() -> int:
	return 1 + (1 if rank("blink_charge") >= 2 else 0) + (1 if bond_perks.has("coach4") else 0)


func blink_dist() -> float:
	return 1.5 + rank("blink_range") * 1.0 + (2.0 if rank("blink_master") > 0 else 0.0)


## Haste starts weak too: 1.2s at +20% speed, once a drive. Haste Training / Second Wind improve it.
func haste_dur() -> float:
	return 1.2 + rank("haste_train") * 0.4 + (1.0 if bond_perks.has("goku5") else 0.0)


func haste_mult() -> float:
	return 1.2 + rank("haste_train") * 0.05


func clock_text() -> String:
	var t := int(ceil(quarter_clock))
	return "%d:%02d" % [t / 60, t % 60]


## TV-style bar across the top: score, quarter + clock, down & distance, ball spot.
func update_score_bug() -> void:
	var show_it := false   # replaced by the anime scoreboard (update_game_ui)
	if bug_panel == null:
		if not show_it:
			return
		bug_panel = PanelContainer.new()
		bug_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.03, 0.08, 0.9), GOLD, 2, 10, 8))
		bug_lbl = RichTextLabel.new()
		bug_lbl.bbcode_enabled = true
		bug_lbl.fit_content = true
		bug_lbl.scroll_active = false
		bug_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		bug_lbl.custom_minimum_size = Vector2(720, 0)
		bug_lbl.add_theme_font_size_override("normal_font_size", 20)
		bug_lbl.add_theme_font_size_override("bold_font_size", 22)
		bug_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		bug_lbl.add_theme_constant_override("outline_size", 4)
		bug_panel.add_child(bug_lbl)
		ui_layer.add_child(bug_panel)
	bug_panel.visible = show_it
	if not show_it:
		return
	var opp := opponent_name().split(" ")[1].to_upper()
	var low_time := quarter_clock <= 60.0
	var clock_col := "#ff6b5a" if low_time else "#ffffff"
	var dd := down_and_dist()
	var gold_hex := "#ffd84d"
	bug_lbl.text = "[center][b]LEGENDS %d[/b]  [color=#8a93a8]–[/color]  [b]%d %s[/b]     [color=#8a93a8]|[/color]     %s  [color=%s][b]%s[/b][/color]     [color=#8a93a8]|[/color]     [color=%s][b]%s[/b][/color]     [color=#8a93a8]|[/color]     Ball on %s     [color=#8a93a8]|[/color]     Drive %d/%d[/center]" % [
		home_score, away_score, opp, period_name(), clock_col, clock_text(), gold_hex, dd.to_upper(), ball_spot().to_upper(), drive_num, DRIVES_PER_GAME]
	var vp := get_viewport().get_visible_rect().size
	bug_panel.reset_size()
	bug_panel.position = Vector2((vp.x - bug_panel.size.x) * 0.5, 10.0)


# ================================================================== PLAYBOOK (Blitz-style play cards)

const QB_BOOK = DataPlaybook.QB_BOOK   # data/playbook.gd
const RB_BOOK = DataPlaybook.RB_BOOK   # data/playbook.gd
var play_card: Dictionary = {}
var book_open := false
var book_panel: PanelContainer
var book_head: RichTextLabel
var book_intro: RichTextLabel
var book_cards: Array = []


var book_order: Array = []   # card order for this drive (shuffled each drive, GL-025)


func playbook() -> Array:
	var base: Array = QB_BOOK if career_pos == "QB" else RB_BOOK
	if book_order.size() != base.size():
		shuffle_book()
	var out: Array = []
	for i in book_order:
		out.append(base[int(i)])
	return out


func shuffle_book() -> void:
	var base: Array = QB_BOOK if career_pos == "QB" else RB_BOOK
	book_order = range(base.size())
	book_order.shuffle()


func open_book() -> void:
	play_card = {}
	book_open = true
	coach_tip("book", "Calling plays:\n• Press 1-6 to pick a card, or Enter to let the coach call it.\n• DEFENSE at the top is their look. Some plays beat it (GOOD CALL!), some get read (THEY READ IT!).\n• On QB plays, each line is a receiver's route. The number over his head on the field is his throw key (1-4).\n• COVERAGE stars = how tight the defense is. More stars = harder to throw.", 24.0)
	center.hide()
	if book_panel == null:
		book_panel = PanelContainer.new()
		book_panel.add_theme_stylebox_override("panel", flat_box(Color(0.02, 0.035, 0.08, 0.95), GOLD, 3, 14, 14))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		book_panel.add_child(v)
		book_head = RichTextLabel.new()
		book_head.bbcode_enabled = true
		book_head.fit_content = true
		book_head.scroll_active = false
		book_head.custom_minimum_size = Vector2(635, 0)
		book_head.add_theme_font_size_override("normal_font_size", 17)
		book_head.add_theme_font_size_override("bold_font_size", 18)
		v.add_child(book_head)
		# Cards in the middle, objective + side quest underneath
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		v.add_child(grid)
		for i in 6:
			var c := PlayCard.new()
			c.custom_minimum_size = Vector2(205, 150)
			c.font = head_font
			grid.add_child(c)
			book_cards.append(c)
		book_intro = RichTextLabel.new()
		book_intro.bbcode_enabled = true
		book_intro.fit_content = true
		book_intro.scroll_active = false
		book_intro.custom_minimum_size = Vector2(635, 0)
		book_intro.add_theme_font_size_override("normal_font_size", 16)
		book_intro.add_theme_font_size_override("bold_font_size", 16)
		v.add_child(book_intro)
		ui_layer.add_child(book_panel)
	var book := playbook()
	for i in book_cards.size():
		var c: PlayCard = book_cards[i]
		c.num = i + 1
		c.selected = false
		if i < book.size():
			fill_card(c, book[i])
			c.visible = true
		else:
			c.visible = false
		c.queue_redraw()
	# Keep it short: situation + the look on top, objective + side quest below
	var cov_txt := ""
	if career_pos == "QB":
		var cs := coverage_skill()
		var stars := 1 + int(cs * 4.99)
		var star_s := ""
		for i in 5:
			star_s += "★" if i < stars else "☆"
		cov_txt = "   ·   COVERAGE [color=#ffd84a]%s[/color] %s" % [star_s, ["LOOSE", "SHAKY", "SOLID", "TIGHT", "ELITE"][stars - 1]]
	book_head.text = "[center][b]%s[/b]   ·   ball on %s   ·   [color=#ff8a70][b]DEFENSE: %s[/b][/color]%s[/center]" % [
		down_and_dist().to_upper(), ball_spot(), cur_look, cov_txt]
	var obj := "Score a touchdown" if String(cur["goal"]) == "td" else "Get the first down (%d yds)" % int(cur["dist"])
	book_intro.text = "[center][color=#7fe0a0][b]OBJECTIVE:[/b] %s[/color]\n[color=#8a93a8]1–6 call the play   ·   Enter = coach calls it[/color][/center]" % obj
	book_panel.visible = true
	book_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	book_panel.position = Vector2(maxf(4.0, (vp.x - book_panel.size.x) * 0.5), maxf(60.0, (vp.y - book_panel.size.y) * 0.5 + 20.0))


func close_book() -> void:
	book_open = false
	if book_panel:
		book_panel.visible = false


## Turns a play into chalk: formation dots plus route / run / block lines.
func fill_card(c: PlayCard, play: Dictionary) -> void:
	c.title = String(play["name"])
	c.lines = []
	c.dots = []
	var ol := Color(1.0, 0.85, 0.2)
	var qb_c := Color(0.85, 0.35, 1.0)
	var rb_c := Color(1.0, 0.55, 0.15)
	var wr_c := Color(0.95, 0.95, 0.4)
	var block_c := Color(0.9, 0.9, 0.9)
	var line_x := [-5.2, -2.6, 0.0, 2.6, 5.2]
	if career_pos == "QB":
		var starts := {"WR1": Vector2(-14, 0), "WR2": Vector2(14, 0), "RB": Vector2(2.5, -4.5), "TE": Vector2(-5.5, 0)}
		var cols := {"WR1": Color(0.35, 0.9, 1.0), "WR2": Color(0.45, 1.0, 0.45), "RB": rb_c, "TE": Color(1.0, 0.45, 0.75)}
		var routes: Dictionary = play["routes"]
		for slot in ["WR1", "WR2", "RB", "TE"]:
			var st: Vector2 = starts[slot]
			var rname: String = routes.get(slot, "check")
			var pts := [st]
			if rname == "screen":
				pts.append(Vector2(-3.5, -3.2))
				pts.append(Vector2(-8.5, -2.2))
			elif ROUTES.has(rname):
				var side := 1.0 if st.x > 0.0 else -1.0
				var inward := -side
				for o in ROUTES[rname]:
					var ov: Vector2 = o
					var dy := ov.y * inward if not (rname in ["flat", "wheel"]) else -ov.y * side
					pts.append(Vector2(st.x + dy, st.y + ov.x))
			c.lines.append({"pts": pts, "col": cols[slot], "w": 3.0, "end": "arrow"})
		var is_screen := String(routes.get("RB", "")) == "screen"
		var wall := [Vector2(-6.0, 0.8), Vector2(-8.0, 1.4), Vector2(-10.0, 1.0), Vector2(-12.0, 0.6), Vector2(-14.0, 1.2)]
		for li in line_x.size():
			var lx: float = line_x[li]
			if is_screen:
				c.lines.append({"pts": [Vector2(lx, -0.3), Vector2(lx, -1.2), wall[li]], "col": block_c, "w": 2.0, "end": "block"})
			else:
				c.lines.append({"pts": [Vector2(lx, -0.3), Vector2(lx, -1.6)], "col": block_c, "w": 2.0, "end": "block"})
			c.dots.append({"p": Vector2(lx, -0.3), "col": ol, "sq": true})
		c.dots.append({"p": Vector2(0, -4.5), "col": qb_c})
		for slot in ["WR1", "WR2", "RB", "TE"]:
			c.dots.append({"p": starts[slot], "col": (cols[slot] as Color)})
	else:
		var side: float = play.get("side", 1.0)
		var rb := Vector2(0, -5)
		var path := [rb]
		var olv := Vector2(0, 2.2)
		match String(play["call"]):
			"DIVE":
				path.append(Vector2(0.8, -1))
				path.append(Vector2(1.3, 10))
			"SWEEP":
				path.append(Vector2(5.5 * side, -4.5))
				path.append(Vector2(10.0 * side, -1))
				path.append(Vector2(12.0 * side, 9))
				olv = Vector2(2.2 * side, 1.2)
			"COUNTER":
				path.append(Vector2(2.0 * side, -4))
				path.append(Vector2(-1.5 * side, -0.5))
				path.append(Vector2(-4.5 * side, 9))
				olv = Vector2(1.8 * side, 1.4)
			"DRAW":
				path.append(Vector2(0, -6.5))
				path.append(Vector2(0, -1))
				path.append(Vector2(-0.8, 10))
				olv = Vector2(0, -1.4)   # pass set: they sit back
		c.lines.append({"pts": path, "col": rb_c, "w": 3.5, "end": "arrow"})
		for lx in line_x:
			c.lines.append({"pts": [Vector2(lx, -0.3), Vector2(lx, -0.3) + olv], "col": block_c, "w": 2.0, "end": "block"})
			c.dots.append({"p": Vector2(lx, -0.3), "col": ol, "sq": true})
		for wx in [-14.0, 14.0, -5.0]:
			c.lines.append({"pts": [Vector2(wx, 0), Vector2(wx * 0.92, 4.5)], "col": block_c, "w": 2.0, "end": "block"})
			c.dots.append({"p": Vector2(wx, 0), "col": wr_c if absf(wx) > 10.0 else Color(1.0, 0.45, 0.75)})
		c.dots.append({"p": Vector2(0, -1.6), "col": qb_c})
		c.dots.append({"p": rb, "col": rb_c})


## At the snap, after the call's normal effects: exact routes / the play's direction.
func apply_card() -> void:
	if play_card.is_empty():
		return
	var mid := FIELD_W * 0.5
	if career_pos == "QB":
		var routes: Dictionary = play_card.get("routes", {})
		for slot in routes:
			if String(routes[slot]) == "screen":
				continue   # the SCREEN call already set the RB's screen path
			reroute_all({slot: [routes[slot]]})
		return
	var side: float = play_card.get("side", 1.0)
	if side >= 0.0:
		return
	# Mirror the play to the left
	match play_call:
		"SWEEP":
			pos = Vector2(los - 4.5, mid - 4.5)
		"COUNTER":
			for d in defenders:
				if d.has("fake_to"):
					var dp: Vector2 = d["pos"]
					d["fake_to"] = Vector2((d["fake_to"] as Vector2).x, dp.y - 7.0)
			popup(pos, "Fake left... cut RIGHT!", Color(1, 0.85, 0.3), 3.2)


# ================================================================== CATCHING: reach pose + defenders playing the ball

## Hands up together in front of the facemask, eyes on the ball (checked on the model).
func catch_pose(k: float) -> Dictionary:
	var X := Vector3.RIGHT
	var Y := Vector3.UP
	var Z := Vector3.BACK
	var ax := lerpf(55.0, 125.0, k)
	var ay := lerpf(30.0, 30.0, k)
	var az := lerpf(-8.0, -15.0, k)
	var el := lerpf(60.0, 40.0, k)
	return {
		"LeftArm": [[X, ax], [Y, ay], [Z, az]],
		"RightArm": [[X, ax], [Y, -ay], [Z, -az]],
		"LeftForeArm": [[X, el]],
		"RightForeArm": [[X, el]],
		"Spine1": [[X, -4.0 * k]],
		"Spine2": [[X, -4.0 * k]],
		"Neck": [[X, -9.0 * k]],
		"Head": [[X, -18.0 * k]],
		"LeftUpLeg": [[X, -12.0 * k]],
		"LeftLeg": [[X, 18.0 * k]],
		"RightUpLeg": [[X, 8.0 * k]],
		"RightLeg": [[X, 10.0 * k]],
		"_dy": -2.0 * k,
	}


func make_catch_clip(skel: Skeleton3D, prefix: String) -> Animation:
	var anim := Animation.new()
	anim.length = 0.6
	anim.loop_mode = Animation.LOOP_NONE
	var tracks := {}
	var hips := -1
	for b in skel.get_bone_count():
		var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr, NodePath(prefix + ":" + skel.get_bone_name(b)))
		tracks[b] = tr
		if line_bone_short(skel.get_bone_name(b)) == "Hips":
			hips = b
	var ptr := -1
	if hips >= 0:
		ptr = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(ptr, NodePath(prefix + ":" + skel.get_bone_name(hips)))
	for f in 7:
		var t := float(f) * 0.1
		var k := smoothstep(0.0, 0.25, t)   # reach fast, then hold
		var pose := catch_pose(k)
		for b in skel.get_bone_count():
			var q := skel.get_bone_rest(b).basis.get_rotation_quaternion()
			var short := line_bone_short(skel.get_bone_name(b))
			if pose.has(short):
				for pair in pose[short]:
					q = q * Quaternion((pair[0] as Vector3), deg_to_rad(float(pair[1])))
			anim.rotation_track_insert_key(tracks[b], t, q)
		if ptr >= 0:
			anim.position_track_insert_key(ptr, t, skel.get_bone_rest(hips).origin + Vector3(0.0, float(pose["_dy"]), 0.0))
	return anim


func release_catch_pose(r: Dictionary) -> void:
	if r.is_empty():
		return
	var f: Dictionary = r["fig"]
	var done := func() -> void:
		if String(f.get("force", "")) == "catch":
			f.erase("force")
	get_tree().create_timer(0.3).timeout.connect(done)


## The ball can't fly through people. Any defender standing under its flight
## path, where it's low enough to reach (about 2.6 yards up), gets a hand on it:
## sometimes a pick, usually a deflection. Lobs sail over, bullets can get batted.
func ball_hits_defender() -> bool:
	if god_mode or has_perk("heavens_arrow"):
		return false
	var bp := ball_node.position
	if bp.y > 3.1:
		return false
	var b2 := Vector2(bp.x, bp.z)
	for d in defenders:
		if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
			continue
		var dp: Vector2 = d["pos"]
		var big := String(d["role"]) == "DL"
		if bp.y > (2.6 if big else lerpf(2.6, 3.1, cov_skill)):
			continue   # sailed over his reach (good DBs and linebackers jump higher)
		if dp.distance_to(b2) > (lerpf(0.7, 0.9, cov_skill) if big else lerpf(0.75, 1.1, cov_skill)):
			continue
		if dp.distance_to(qb_pos if career_pos != "QB" else pos) < 1.0:
			continue   # not the guy the ball is leaving from
		target_ring.visible = false
		ball_node.visible = false
		release_catch_pose(throw_target)
		var pick_c := 0.3 if String(d["role"]) in ["CB", "S", "LB"] else 0.08
		if randf() < pick_c:
			popup(dp, "PICKED OFF!", Color(1, 0.3, 0.3))
			impact(0.1)
			pass_state = "done"
			end_play("int")
		else:
			popup(dp, "BATTED DOWN!" if String(d["role"]) == "DL" else "DEFLECTED!", Color(1, 0.55, 0.45))
			play_sfx("smack", 0.2, -6.0)
			pass_state = "done"
			end_play("incomplete")
		return true
	return false


# ================================================================== RESULT DELAY, TACKLE DIVES, THE FOOTBALL

var result_token := 0
var ball_trail: CPUParticles3D
var ball_spin := 0.0


## Arms out wide wrapping forward, back flat, head up (checked on the model).
func tackle_pose(k: float) -> Dictionary:
	var X := Vector3.RIGHT
	var Y := Vector3.UP
	var Z := Vector3.BACK
	return {
		"LeftArm": [[X, lerpf(40.0, 95.0, k)], [Y, -18.0 * k], [Z, -10.0 * k]],
		"RightArm": [[X, lerpf(40.0, 95.0, k)], [Y, 18.0 * k], [Z, 10.0 * k]],
		"LeftForeArm": [[X, lerpf(50.0, 25.0, k)]],
		"RightForeArm": [[X, lerpf(50.0, 25.0, k)]],
		"Spine": [[X, 15.0 * k]],
		"Spine1": [[X, 12.0 * k]],
		"Spine2": [[X, 8.0 * k]],
		"Neck": [[X, -25.0 * k]],
		"Head": [[X, -30.0 * k]],
		"LeftUpLeg": [[X, 28.0 * k]],
		"LeftLeg": [[X, 35.0 * k]],
		"RightUpLeg": [[X, -10.0 * k]],
		"RightLeg": [[X, 20.0 * k]],
		"_dy": 0.0,
	}


## A one-shot clip that eases from the rest pose into pose_fn(1.0) and holds.
func make_pose_clip(skel: Skeleton3D, prefix: String, pose_fn: Callable, reach: float) -> Animation:
	var anim := Animation.new()
	anim.length = reach + 0.3
	anim.loop_mode = Animation.LOOP_NONE
	var tracks := {}
	for b in skel.get_bone_count():
		var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr, NodePath(prefix + ":" + skel.get_bone_name(b)))
		tracks[b] = tr
	var frames := 6
	for f in frames + 1:
		var t := anim.length * float(f) / float(frames)
		var pose: Dictionary = pose_fn.call(smoothstep(0.0, reach, t))
		for b in skel.get_bone_count():
			var q := skel.get_bone_rest(b).basis.get_rotation_quaternion()
			var short := line_bone_short(skel.get_bone_name(b))
			if pose.has(short):
				for pair in pose[short]:
					q = q * Quaternion((pair[0] as Vector3), deg_to_rad(float(pair[1])))
			anim.rotation_track_insert_key(tracks[b], t, q)
	return anim


## The tackler launches at the runner; a teammate close by piles on a beat later.
## The runner goes down backwards if he was hit head-on, forwards if from behind.
func start_tackle_dive(d: Dictionary) -> void:
	var divers := [d]
	for o in defenders:
		if is_same(o, d) or float(o["stun"]) > 0.0:
			continue
		if (o["pos"] as Vector2).distance_to(pos) < 2.6:
			divers.append(o)
			break
	var delay := 0.0
	for dv in divers:
		var f: Dictionary = dv["fig"]
		f["force"] = "tackle"
		f["tackle_t"] = -delay
		dv["dive_from"] = dv["pos"]
		var dir: Vector2 = (pos - (dv["pos"] as Vector2))
		(f["root"] as Node3D).rotation.y = atan2(-dir.y, dir.x)
		delay += 0.15
	if not rb_fig.is_empty():
		var hit_dir: Vector2 = pos - (d["pos"] as Vector2)
		var face := Vector2(cos((rb_fig["root"] as Node3D).rotation.y), -sin((rb_fig["root"] as Node3D).rotation.y))
		rb_fig["fall_sign"] = 1.0 if hit_dir.normalized().dot(face) > -0.2 else -1.0


func update_tackle_dives(delta: float) -> void:
	for dv in defenders:
		var f: Dictionary = dv["fig"]
		if not f.has("tackle_t"):
			continue
		if state != "after_play":
			f.erase("tackle_t")
			if String(f.get("force", "")) == "tackle":
				f.erase("force")
			continue
		var t: float = float(f["tackle_t"]) + delta
		f["tackle_t"] = t
		if t <= 0.0 or not dv.has("dive_from"):
			continue
		# Fly at the runner and land half on top of him
		var from: Vector2 = dv["dive_from"]
		var to := pos + (from - pos).normalized() * 0.45
		dv["pos"] = from.lerp(to, smoothstep(0.0, 0.3, t))
	if not rb_fig.is_empty() and state != "after_play" and rb_fig.has("fall_sign"):
		rb_fig.erase("fall_sign")


## A leather football: tapered ends, pebbled brown leather, white laces. Long axis = X.
func make_football(parent: Node3D, length: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 18
	var segs := 20
	var half := length * 0.5
	var rad := length * 0.31
	var verts := []
	for i in rings + 1:
		var u := float(i) / float(rings)
		var x := lerpf(-half, half, u)
		var r := rad * pow(maxf(1.0 - pow(x / half, 2.0), 0.0), 0.62)
		var ring := []
		for j in segs + 1:
			var a := TAU * float(j) / float(segs)
			ring.append(Vector3(x, cos(a) * r, sin(a) * r))
		verts.append(ring)
	for i in rings:
		for j in segs:
			var a: Vector3 = verts[i][j]
			var b: Vector3 = verts[i + 1][j]
			var c: Vector3 = verts[i + 1][j + 1]
			var d: Vector3 = verts[i][j + 1]
			for v in [a, b, c, a, c, d]:
				var vv: Vector3 = v
				st.set_normal(Vector3(vv.x * 0.35, vv.y, vv.z).normalized())
				st.set_uv(Vector2(vv.x / length + 0.5, atan2(vv.z, vv.y) / TAU + 0.5))
				st.add_vertex(vv)
	var mesh := st.commit()
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.47, 0.2, 0.07)
	leather.roughness = 0.55
	leather.metallic_specular = 0.45
	var nt := NoiseTexture2D.new()
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	nt.as_normal_map = true
	nt.bump_strength = 2.5
	var fn := FastNoiseLite.new()
	fn.frequency = 0.25
	nt.noise = fn
	leather.normal_enabled = true
	leather.normal_texture = nt
	leather.uv1_scale = Vector3(3, 3, 1)
	leather.next_pass = outline_mat(0.012)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = leather
	parent.add_child(mi)
	# Laces along the top seam: one strip and eight cross stitches
	var lace := mat(Color(0.97, 0.96, 0.92), 0.6)
	var top := rad * 0.98
	add_mesh(parent, box(length * 0.36, length * 0.025, length * 0.03), lace, Vector3(0, top, 0))
	for k in 8:
		var lx := lerpf(-length * 0.15, length * 0.15, float(k) / 7.0)
		add_mesh(parent, box(length * 0.018, length * 0.03, length * 0.11), lace, Vector3(lx, top + length * 0.005, 0))


func make_ball_trail() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 40
	p.lifetime = 0.35
	p.local_coords = false
	p.emitting = false
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.2
	p.scale_amount_min = 0.25
	p.scale_amount_max = 0.35
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	var q := QuadMesh.new()
	q.size = Vector2(0.5, 0.5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(1.0, 1.0, 1.0, 0.35)
	m.vertex_color_use_as_albedo = true
	q.material = m
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.5))
	g.set_color(1, Color(0.8, 0.9, 1.0, 0.0))
	p.color_ramp = g
	return p


## Nose along the flight path, spiralling around its long axis; trail while in the air.
func aim_ball(step: Vector3, spin_rate: float, delta: float) -> void:
	ball_spin += spin_rate * delta
	if step.length() > 0.0001:
		var horiz := Vector2(step.x, step.z).length()
		var yaw := atan2(-step.z, step.x)
		var pitch := atan2(step.y, horiz)
		ball_node.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, pitch) * Basis(Vector3.RIGHT, ball_spin)
	if ball_trail:
		ball_trail.emitting = ball_node.visible
		if perfect_pass:
			ball_trail.color_ramp.set_color(0, Color(1.0, 0.85, 0.3, 0.8))
		else:
			ball_trail.color_ramp.set_color(0, Color(1, 1, 1, 0.5))


# ================================================================== LEVEL UPS: banked during the game, own screen after it

var game_live := false
var game_xp_bank := 0
var level_at_kickoff := 1
var points_at_kickoff := 0
var tree_at_kickoff := 0
var levelup_seen := false
var levelup_panel: PanelContainer


func show_levelup() -> void:
	show_levelup_fancy()
	return
	state = "levelup"
	center.hide()
	var gained := level - level_at_kickoff
	if levelup_panel == null:
		levelup_panel = PanelContainer.new()
		levelup_panel.add_theme_stylebox_override("panel", flat_box(Color(0.03, 0.04, 0.1, 0.96), GOLD, 4, 18, 28))
		var lbl := RichTextLabel.new()
		lbl.name = "Text"
		lbl.bbcode_enabled = true
		lbl.fit_content = true
		lbl.scroll_active = false
		lbl.custom_minimum_size = Vector2(560, 0)
		lbl.add_theme_font_size_override("normal_font_size", 22)
		lbl.add_theme_font_size_override("bold_font_size", 26)
		if head_font:
			lbl.add_theme_font_override("bold_font", head_font)
		levelup_panel.add_child(lbl)
		ui_layer.add_child(levelup_panel)
	var unlocks := []
	for lv in range(level_at_kickoff + 1, level + 1):
		if lv == 5 or lv == 10:
			unlocks.append("Blink Step: +1 charge per play (%d now)" % blink_charges())
	var t := "[center][font_size=54][b][color=#ffd84a]LEVEL UP![/color][/b][/font_size]\n\n"
	t += "[font_size=34][b]Level %d  →  Level %d[/b][/font_size]\n\n" % [level_at_kickoff, level]
	t += "[color=#9fd0ff]+%d stat points[/color]     [color=#c9a0ff]+%d skill tree point%s[/color]\n" % [
		gained * POINTS_PER_LEVEL, gained, "" if gained == 1 else "s"]
	for u in unlocks:
		t += "\n[color=#7fe0a0]NEW: %s[/color]" % u
	t += "\n\n[color=#8a93a8]Spend them in town:  P = build your player   ·   T = skill tree[/color]\n\n[b][Enter] Continue[/b][/center]"
	(levelup_panel.get_node("Text") as RichTextLabel).text = t
	levelup_panel.visible = true
	levelup_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	levelup_panel.position = (vp - levelup_panel.size) * 0.5
	levelup_panel.scale = Vector2(0.6, 0.6)
	levelup_panel.pivot_offset = levelup_panel.size * 0.5
	var tw := create_tween()
	tw.tween_property(levelup_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	play_sfx("chime", 0.05, 0.0)
	confetti(Vector3(pos.x, 2.0, pos.y), 60)


func close_levelup() -> void:
	if levelup_panel:
		levelup_panel.visible = false
	if lu_root:
		lu_root.queue_free()
		lu_root = null


# ================================================================== ANIME GAME UI (scoreboard, player card, commands, ult gauge, cutaway)

const CIRCLE_SHADER := """
shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = distance(UV, vec2(0.5));
	c.a *= smoothstep(0.5, 0.465, d);
	COLOR = c;
}
"""

var gui_root: Control
var sb_home: SlantBox
var sb_away: SlantBox
var sb_mid: SlantBox
var sb_down: SlantBox
var sb_home_name: Label
var sb_home_score: Label
var sb_away_name: Label
var sb_away_score: Label
var sb_clock: Label
var sb_dd: Label
var pc_root: Control
var pc_face: TextureRect
var pc_name: Label
var pc_sub: Label
var pc_xp: ProgressBar
var pc_xp_lbl: Label
var pc_ep: ProgressBar
var pc_ep_lbl: Label
var party: Array = []   # [{"face": TextureRect, "bar": ProgressBar, "tag": Label}]
var cmd_root: VBoxContainer
var cmd_rows: Array = []   # [{"box": SlantBox, "lbl": RichTextLabel}]
var ug_root: SlantBox
var ug_segs: Array = []
var ug_pct: Label
var italic_font: FontVariation
var hero_portrait: Texture2D
var portrait_vp: SubViewport


func ui_label(txt: String, size_: int, col: Color, font: Font = null, outline: int = 6) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size_)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", outline)
	if font:
		l.add_theme_font_override("font", font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func ui_bar(col: Color, w: float, h: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(w, h)
	b.size = Vector2(w, h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.02, 0.03, 0.07, 0.9)
	bg.border_color = Color(0.3, 0.35, 0.5)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(3)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fill)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func slant(c1: Color, c2: Color, sz: Vector2, flip := false, skew := 16.0, border := GOLD, bw := 2.0) -> SlantBox:
	var b := SlantBox.new()
	b.c1 = c1
	b.c2 = c2
	b.size = sz
	b.custom_minimum_size = sz
	b.flip = flip
	b.skew = skew
	b.border = border
	b.border_w = bw
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func build_game_ui() -> void:
	italic_font = FontVariation.new()
	italic_font.base_font = head_font if head_font else ThemeDB.fallback_font
	italic_font.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.22, 1), Vector2.ZERO)
	italic_font.variation_embolden = 0.5
	gui_root = Control.new()
	gui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(gui_root)
	ui_layer.move_child(gui_root, 0)
	# ---- scoreboard
	sb_home = slant(HOME_JERSEY.lightened(0.15), HOME_JERSEY.darkened(0.55), Vector2(330, 50), false, 18.0)
	gui_root.add_child(sb_home)
	sb_home_name = ui_label("LEGENDS", 18, Color.WHITE, italic_font)
	sb_home_name.position = Vector2(66, 13)
	sb_home_name.size = Vector2(180, 26)
	sb_home_name.clip_text = true
	sb_home_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sb_home.add_child(sb_home_name)
	sb_home_score = ui_label("0", 36, Color.WHITE, italic_font, 8)
	sb_home_score.position = Vector2(258, 0)
	sb_home.add_child(sb_home_score)
	var em := ui_label("L", 26, GOLD_TXT, italic_font, 6)
	em.position = Vector2(30, 7)
	sb_home.add_child(em)
	sb_mid = slant(Color(0.03, 0.04, 0.1, 0.95), Color(0.06, 0.08, 0.18, 0.95), Vector2(190, 50), false, 18.0)
	gui_root.add_child(sb_mid)
	sb_clock = ui_label("1ST  6:00", 22, Color.WHITE, italic_font)
	sb_clock.position = Vector2(0, 10)
	sb_clock.size = Vector2(190, 30)
	sb_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sb_mid.add_child(sb_clock)
	sb_down = slant(Color(0.03, 0.04, 0.1, 0.95), Color(0.03, 0.04, 0.1, 0.95), Vector2(160, 28), false, 12.0)
	gui_root.add_child(sb_down)
	sb_dd = ui_label("1st & 30", 17, GOLD_TXT, null, 5)
	sb_dd.position = Vector2(0, 3)
	sb_dd.size = Vector2(160, 24)
	sb_dd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sb_down.add_child(sb_dd)
	sb_away = slant(Color(0.5, 0.05, 0.06), Color(0.2, 0.02, 0.03), Vector2(330, 50), true, 18.0)
	gui_root.add_child(sb_away)
	sb_away_score = ui_label("0", 36, Color.WHITE, italic_font, 8)
	sb_away_score.position = Vector2(28, 0)
	sb_away.add_child(sb_away_score)
	sb_away_name = ui_label("RAVENS", 18, Color.WHITE, italic_font)
	sb_away_name.position = Vector2(100, 13)
	sb_away_name.size = Vector2(205, 26)
	sb_away_name.clip_text = true
	sb_away_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sb_away.add_child(sb_away_name)
	# ---- player card
	pc_root = Control.new()
	pc_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gui_root.add_child(pc_root)
	var plate := slant(Color(0.05, 0.08, 0.2, 0.94), Color(0.02, 0.03, 0.08, 0.9), Vector2(300, 92), false, 14.0)
	plate.position = Vector2(70, 18)
	pc_root.add_child(plate)
	pc_name = ui_label("JOSH", 22, Color.WHITE, italic_font)
	pc_name.position = Vector2(66, 2)
	plate.add_child(pc_name)
	pc_sub = ui_label("RB  #12  Lv. 1", 14, Color(0.75, 0.82, 1.0), null, 4)
	pc_sub.position = Vector2(170, 9)
	plate.add_child(pc_sub)
	pc_xp = ui_bar(Color(0.3, 0.85, 0.35), 200, 15)
	pc_xp.position = Vector2(70, 36)
	plate.add_child(pc_xp)
	pc_xp_lbl = ui_label("XP", 12, Color.WHITE, null, 4)
	pc_xp_lbl.position = Vector2(74, 35)
	plate.add_child(pc_xp_lbl)
	pc_ep = ui_bar(Color(0.6, 0.35, 1.0), 200, 15)
	pc_ep.position = Vector2(64, 60)
	plate.add_child(pc_ep)
	pc_ep_lbl = ui_label("EP", 12, Color.WHITE, null, 4)
	pc_ep_lbl.position = Vector2(68, 59)
	plate.add_child(pc_ep_lbl)
	pc_face = TextureRect.new()
	pc_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pc_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pc_face.size = Vector2(120, 120)
	var cm := ShaderMaterial.new()
	var csh := Shader.new()
	csh.code = CIRCLE_SHADER
	cm.shader = csh
	pc_face.material = cm
	pc_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_root.add_child(pc_face)
	var ring := RingFrame.new()
	ring.size = Vector2(120, 120)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_root.add_child(ring)
	for i in 4:
		var fr := slant(Color(0.05, 0.08, 0.2, 0.94), Color(0.02, 0.03, 0.08, 0.94), Vector2(64, 64), false, 8.0, Color(0.45, 0.55, 0.85), 1.5)
		fr.position = Vector2(float(i) * 72.0, 130)
		pc_root.add_child(fr)
		var f := TextureRect.new()
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		f.size = Vector2(46, 46)
		f.position = Vector2(9, 3)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_child(f)
		var bar := ui_bar(Color(0.3, 0.85, 0.35), 54, 6)
		bar.position = Vector2(5, 52)
		fr.add_child(bar)
		var tag := ui_label("", 11, Color.WHITE, null, 4)
		tag.position = Vector2(4, 36)
		fr.add_child(tag)
		party.append({"face": f, "bar": bar, "tag": tag})
	# ---- command list
	cmd_root = VBoxContainer.new()
	cmd_root.add_theme_constant_override("separation", 5)
	cmd_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gui_root.add_child(cmd_root)
	for i in 6:
		var b := slant(Color(0.06, 0.08, 0.16, 0.9), Color(0.02, 0.03, 0.08, 0.9), Vector2(250, 34), false, 12.0, Color(0.35, 0.42, 0.62), 1.5)
		cmd_root.add_child(b)
		var l := RichTextLabel.new()
		l.bbcode_enabled = true
		l.scroll_active = false
		l.fit_content = true
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.position = Vector2(22, 6)
		l.size = Vector2(225, 26)
		l.add_theme_font_size_override("normal_font_size", 16)
		l.add_theme_font_size_override("bold_font_size", 16)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 4)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		cmd_rows.append({"box": b, "lbl": l})
	# ---- ultimate gauge
	ug_root = slant(Color(0.05, 0.06, 0.12, 0.94), Color(0.02, 0.03, 0.07, 0.94), Vector2(380, 46), false, 16.0)
	gui_root.add_child(ug_root)
	var ugl := ui_label("ULTIMATE GAUGE", 13, GOLD_TXT, italic_font, 4)
	ugl.position = Vector2(26, 2)
	ug_root.add_child(ugl)
	for i in 10:
		var seg := ColorRect.new()
		seg.size = Vector2(23, 14)
		seg.position = Vector2(24 + float(i) * 25.0, 24)
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ug_root.add_child(seg)
		ug_segs.append(seg)
	ug_pct = ui_label("0%", 24, Color.WHITE, italic_font, 6)
	ug_pct.position = Vector2(290, 10)
	ug_root.add_child(ug_pct)
	make_hero_portrait()


## Renders the real Josh model's head and shoulders once, for the card and the cutaway.
func make_hero_portrait() -> void:
	hero_portrait = hero_face_tex()
	if hero_template == null:
		return
	portrait_vp = SubViewport.new()
	portrait_vp.size = Vector2i(512, 512)
	portrait_vp.transparent_bg = true
	portrait_vp.own_world_3d = true
	portrait_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(portrait_vp)
	var model := hero_template.duplicate() as Node3D
	portrait_vp.add_child(model)
	var ms: Array = []
	collect_meshes(model, ms)
	for mi in ms:
		var mesh_i: MeshInstance3D = mi
		for si in mesh_i.mesh.get_surface_count():
			var m := mesh_i.get_active_material(si)
			if m is BaseMaterial3D:
				var dup := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
				dup.metallic = 0.0
				dup.metallic_texture = null
				dup.roughness = 0.85
				dup.roughness_texture = null
				if hero_builtin_ball:
					dup.vertex_color_use_as_albedo = true
				mesh_i.set_surface_override_material(si, dup)
	var cam := Camera3D.new()
	cam.fov = 26.0
	portrait_vp.add_child(cam)
	cam.position = Vector3(0.42, 1.44, 1.15)
	cam.look_at_from_position(cam.position, Vector3(0.02, 1.38, 0.0), Vector3.UP)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, 35, 0)
	sun.light_energy = 1.6
	portrait_vp.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-10, 200, 0)
	rim.light_energy = 1.4
	rim.light_color = Color(0.6, 0.75, 1.0)
	portrait_vp.add_child(rim)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.75)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.environment = env
	portrait_vp.add_child(we)
	hero_portrait = portrait_vp.get_texture()
	# Render a few frames for the pose to settle, then freeze it
	var freeze := func() -> void:
		portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	get_tree().create_timer(0.6).timeout.connect(freeze)


func update_game_ui(_delta: float) -> void:
	var in_game := not in_camp and drill_kind == "" and state in ["pre_snap", "play", "after_play"] and not cur.is_empty()
	if gui_root == null:
		if not in_game:
			return
		build_game_ui()
	gui_root.visible = in_game
	if not in_game:
		return
	# The old field HUD pieces are replaced by this one
	hud_panel.visible = false
	if ult_bar:
		ult_bar.visible = false
		ult_label.visible = false
	if mana_bar:
		mana_bar.visible = false
		ability_lbl.visible = false
	moves_label.visible = false
	var vp := get_viewport().get_visible_rect().size
	var t := Time.get_ticks_msec() / 1000.0
	# ---- scoreboard
	var total_w := 330.0 + 190.0 + 330.0 - 28.0
	var x0 := (vp.x - total_w) * 0.5
	sb_home.position = Vector2(x0, 8)
	sb_mid.position = Vector2(x0 + 316, 8)
	sb_away.position = Vector2(x0 + 316 + 176, 8)
	sb_down.position = Vector2(x0 + 316 + 15, 56)
	var oc := opp_color()
	sb_away.c1 = oc.lightened(0.05)
	sb_away.c2 = oc.darkened(0.6)
	sb_away.queue_redraw()
	sb_home_score.text = str(home_score)
	sb_away_score.text = str(away_score)
	sb_away_name.text = opponent_name().to_upper()
	sb_home_name.text = "HEARTHFIELD"
	sb_clock.text = "%s   %s" % [period_name(), clock_text()]
	sb_clock.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4) if quarter_clock <= 60.0 else Color.WHITE)
	sb_dd.text = down_and_dist()
	# ---- player card
	pc_root.position = Vector2(14, vp.y - 214)
	if pc_face.texture != hero_portrait:
		pc_face.texture = hero_portrait
	pc_sub.text = "%s  #%d  Lv. %d" % [career_pos, int(player_info("you")["num"]), level]
	pc_xp.max_value = xp_to_next()
	pc_xp.value = xp
	pc_xp_lbl.text = "XP   %d / %d" % [xp, xp_to_next()] + ("   (+%d banked)" % game_xp_bank if game_xp_bank > 0 else "")
	pc_ep.max_value = MANA_MAX
	pc_ep.value = mana
	pc_ep_lbl.text = "EP   %d / %d" % [int(mana), int(MANA_MAX)]
	var mates := ["QB", "WR1", "WR2", "C"] if career_pos == "RB" else ["RB", "WR1", "WR2", "C"]
	for i in 4:
		var pid: String = lineup[mates[i]]
		var pe: Dictionary = party[i]
		(pe["face"] as TextureRect).texture = face_tex(pid)
		var lv := mate_level(pid)
		(pe["bar"] as ProgressBar).max_value = 10.0
		(pe["bar"] as ProgressBar).value = float(lv)
		(pe["tag"] as Label).text = "%s %d" % [mates[i], lv]
	update_ability_bar(vp, t)
	cmd_root.visible = false
	ug_root.visible = true
	ug_root.position = Vector2((vp.x - 380.0) * 0.5, vp.y - 62)
	var filled_u := int(floor(ult / 10.0))
	for i in 10:
		var seg_u: ColorRect = ug_segs[i]
		seg_u.color = (Color(1.0, 0.82, 0.25) if ult < 100.0 else Color(1.0, 0.82 + 0.15 * sin(t * 8.0), 0.3)) if i < filled_u else Color(0.15, 0.17, 0.25)
	ug_pct.text = "%d%%" % int(ult)
	ug_root.glow = (0.5 + 0.5 * sin(t * 6.0)) if ult >= 100.0 else 0.0
	ug_root.queue_redraw()
	pc_ep.visible = false
	pc_ep_lbl.visible = false
	if true:
		return
	# ---- commands (old)
	cmd_root.position = Vector2(vp.x - 268, vp.y - 270)
	var rows := []
	if career_pos == "QB":
		rows.append(["Pass", "1·2·3·4", charge_key == 0 and pass_state == "qb_pocket", false])
	rows.append(["Spin", ";", spin_cd <= 0.0, false])
	rows.append(["Truck", "2", truck_cd <= 0.0, false])
	rows.append(["Skills", "5·6·7", mana >= 25.0, false])
	rows.append(["Ultimate  " + ult_name(), "9", ult >= 100.0, true])
	rows.append(["Taunt", "8", true, false])
	if career_pos != "QB":
		rows.append(["Camera", "C", true, false])
	for i in cmd_rows.size():
		var cr: Dictionary = cmd_rows[i]
		var b: SlantBox = cr["box"]
		var l: RichTextLabel = cr["lbl"]
		if i >= rows.size():
			b.visible = false
			continue
		b.visible = true
		var row: Array = rows[i]
		var ready_: bool = row[2]
		var is_ult: bool = row[3]
		var name_col := "#ffffff" if ready_ else "#6a7288"
		if is_ult and ready_:
			b.c1 = Color(0.55, 0.35, 0.05, 0.95)
			b.c2 = Color(0.2, 0.1, 0.02, 0.95)
			b.border = GOLD
			b.glow = 0.5 + 0.5 * sin(t * 6.0)
			name_col = "#ffe28a"
		else:
			b.c1 = Color(0.06, 0.08, 0.16, 0.9)
			b.c2 = Color(0.02, 0.03, 0.08, 0.9)
			b.border = Color(0.35, 0.42, 0.62)
			b.glow = 0.0
		b.queue_redraw()
		l.text = "[color=%s][b]%s[/b][/color]   [color=#ffd84a][%s][/color]" % [name_col, row[0], row[1]]
	# ---- ultimate gauge
	ug_root.position = Vector2((vp.x - 380.0) * 0.5, vp.y - 62)
	var filled := int(floor(ult / 10.0))
	for i in 10:
		var seg: ColorRect = ug_segs[i]
		if i < filled:
			seg.color = Color(1.0, 0.82, 0.25) if ult < 100.0 else Color(1.0, 0.82 + 0.15 * sin(t * 8.0), 0.3)
		else:
			seg.color = Color(0.15, 0.17, 0.25)
	ug_pct.text = "%d%%" % int(ult)
	ug_root.glow = (0.5 + 0.5 * sin(t * 6.0)) if ult >= 100.0 else 0.0
	ug_root.queue_redraw()


## Ultimate cutaway: screen freezes, slanted bands sweep in with Josh's portrait,
## a close-up strip across the top, lightning, and the skill name slammed in.
func ult_cutaway(skill: String) -> void:
	for c in cutin.get_children():
		c.queue_free()
	var vp := get_viewport().get_visible_rect().size
	cutin.size = vp
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.05, 0.55)
	dim.size = vp
	cutin.add_child(dim)
	# Close-up "eyes" strip across the top
	var strip := Control.new()
	strip.clip_contents = true
	strip.size = Vector2(vp.x * 1.3, vp.y * 0.22)
	strip.position = Vector2(-vp.x * 0.15, vp.y * 0.1)
	strip.rotation = -0.08
	cutin.add_child(strip)
	var strip_bg := ColorRect.new()
	strip_bg.color = Color(0.12, 0.15, 0.4, 0.9)
	strip_bg.size = strip.size
	strip.add_child(strip_bg)
	var eyes := TextureRect.new()
	eyes.texture = hero_portrait
	eyes.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	eyes.stretch_mode = TextureRect.STRETCH_SCALE
	eyes.size = Vector2(vp.x * 0.9, vp.x * 0.9)
	eyes.position = Vector2(vp.x * 0.35, -vp.x * 0.27)
	eyes.modulate = Color(0.7, 0.8, 1.2, 0.85)
	strip.add_child(eyes)
	# Main slanted band
	var band := slant(Color(0.08, 0.1, 0.35, 0.96), Color(0.02, 0.03, 0.1, 0.96), Vector2(vp.x * 1.5, vp.y * 0.38), false, 60.0, GOLD, 5.0)
	band.position = Vector2(-vp.x * 0.25, vp.y * 0.36)
	band.rotation = -0.08
	cutin.add_child(band)
	var hot := slant(Color(1.0, 0.75, 0.2, 0.95), Color(1.0, 0.5, 0.1, 0.0), Vector2(vp.x * 1.5, 10), false, 10.0, Color(0, 0, 0, 0), 0.0)
	hot.position = Vector2(0, -14)
	band.add_child(hot)
	var hot2 := hot.duplicate() as SlantBox
	hot2.position = Vector2(0, vp.y * 0.38 + 4)
	band.add_child(hot2)
	# Lightning bolts
	for k in 5:
		var bolt := Line2D.new()
		bolt.width = randf_range(2.0, 5.0)
		bolt.default_color = Color(0.6, 0.85, 1.0, 0.9) if k % 2 == 0 else Color(1.0, 0.85, 0.35, 0.9)
		var x := randf_range(vp.x * 0.3, vp.x * 1.3)
		var y := 0.0
		bolt.add_point(Vector2(x, y))
		for _s in 6:
			x += randf_range(-50.0, 50.0)
			y += vp.y * 0.38 / 6.0
			bolt.add_point(Vector2(x, y))
		band.add_child(bolt)
	# Portrait, big, on the left
	var face := TextureRect.new()
	face.texture = hero_portrait
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var fs := vp.y * 0.62
	face.size = Vector2(fs, fs)
	face.position = Vector2(-fs * 0.15, vp.y * 0.18)
	cutin.add_child(face)
	# Text
	var tag := slant(Color(0.2, 0.12, 0.02, 0.95), Color(0.05, 0.03, 0.0, 0.95), Vector2(330, 46), false, 14.0, GOLD, 3.0)
	tag.position = Vector2(vp.x * 0.48, vp.y * 0.39)
	tag.rotation = -0.08
	cutin.add_child(tag)
	var tl := ui_label("ULTIMATE SKILL  ›››", 26, GOLD_TXT, italic_font, 6)
	tl.position = Vector2(22, 6)
	tag.add_child(tl)
	var words := skill.split(" ")
	var big1 := ui_label(words[0], 92, Color(0.96, 0.97, 1.0), italic_font, 18)
	big1.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.3))
	big1.position = Vector2(vp.x * 0.42, vp.y * 0.45)
	big1.rotation = -0.08
	cutin.add_child(big1)
	var big2 := ui_label(" ".join(words.slice(1)) if words.size() > 1 else "", 92, Color(1.0, 0.78, 0.2), italic_font, 18)
	big2.add_theme_color_override("font_outline_color", Color(0.3, 0.1, 0.0))
	big2.position = Vector2(vp.x * 0.52, vp.y * 0.58)
	big2.rotation = -0.08
	cutin.add_child(big2)
	cutin.show()
	# Animate: bands sweep in, text slams, hold, everything flies out
	Engine.time_scale = 0.0   # full freeze: nothing moves while the cutaway covers the field
	ult_freeze = true
	slowmo_t = 0.0
	var safety := func() -> void:   # never leave the game stuck frozen
		if ult_freeze:
			ult_freeze = false
			Engine.time_scale = 1.0
			cutin.hide()
			cutin.modulate.a = 1.0
	get_tree().create_timer(3.0, true, false, true).timeout.connect(safety)
	band.position.x = -vp.x * 1.8
	strip.position.x = vp.x * 1.2
	face.position.x = -fs * 1.2
	for l in [big1, big2, tag]:
		(l as Control).scale = Vector2(2.2, 2.2)
		(l as Control).modulate.a = 0.0
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(band, "position:x", -vp.x * 0.25, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(strip, "position:x", -vp.x * 0.15, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(face, "position:x", -fs * 0.15, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.05)
	for i in 3:
		var l: Control = [tag, big1, big2][i]
		tw.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.14 + i * 0.08)
		tw.tween_property(l, "modulate:a", 1.0, 0.08).set_delay(0.14 + i * 0.08)
	tw.tween_property(face, "position:x", -fs * 0.08, 1.1).set_delay(0.3)
	var resume := func() -> void:
		flash_rect.color = Color(1.0, 0.95, 0.7, 0.8)
		ult_freeze = false
		Engine.time_scale = 1.0
	var finish := func() -> void:
		cutin.hide()
		cutin.modulate.a = 1.0
	# Fade the cutaway away first, THEN unfreeze, so you see the field before anything moves
	tw.chain().tween_property(cutin, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(finish)
	tw.chain().tween_callback(resume)
	play_sfx("roar", 0.0, -2.0)
	flash_rect.color.a = 0.45


# ================================================================== BALL HOLDER, COOLDOWNS, ABILITY BAR

const NO_QUEST := {"id": "none", "text": "", "xp": 0}
const ABILITY_CD := {"shock": 12.0, "iron": 16.0, "ki": 2.0}   # seconds of play time
var ab_cd := {}
var haste_used := false
var ball_holder: Dictionary = {}
var ab_slots: Array = []
var ab_ult: Control
var ab_root: Control
var ab_ultbar: Array = []
var ab_gems: Array = []


## Puts the football in this player's right hand (and takes it from whoever had it).
func give_ball(fig: Dictionary) -> void:
	if not ball_holder.is_empty() and ball_holder.has("ball"):
		var old: Node3D = ball_holder["ball"]
		if is_instance_valid(old):
			old.visible = false
	ball_holder = fig
	if fig.is_empty() or not fig.has("skel"):
		return
	if not fig.has("ball") or not is_instance_valid(fig["ball"]):
		if fig.get("hero", false) and hero_builtin_ball:
			return
		var skel: Skeleton3D = fig["skel"]
		var bone := ""
		for bn in ["RightHand", "mixamorig_RightHand", "mixamorig:RightHand", "Hand_R", "hand_r", "hand.R"]:
			if skel.find_bone(bn) >= 0:
				bone = bn
				break
		if bone == "":
			return
		var ba := BoneAttachment3D.new()
		ba.bone_name = bone
		skel.add_child(ba)
		var gs := skel.global_transform.basis.get_scale()
		var inner := Node3D.new()
		inner.scale = Vector3.ONE / Vector3(maxf(gs.x, 0.0001), maxf(gs.y, 0.0001), maxf(gs.z, 0.0001))
		ba.add_child(inner)
		var fb := Node3D.new()
		fb.position = Vector3(0, 0.08, 0.05)
		fb.rotation_degrees = Vector3(0, 0, 90)
		inner.add_child(fb)
		make_football(fb, 0.42)
		fig["ball"] = inner
	(fig["ball"] as Node3D).visible = true


func build_ability_bar() -> void:
	ab_root = Control.new()
	ab_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gui_root.add_child(ab_root)
	var kinds := ["ki", "blink", "shock", "haste"]
	for i in 4:
		var sl := AbilitySlot.new()
		sl.kind = kinds[i]
		sl.key = str(4 + i)
		sl.font = head_font
		sl.size = Vector2(56, 80)
		sl.position = Vector2(float(i - 1) * 60.0, 10)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab_root.add_child(sl)
		ab_slots.append(sl)
	var u := AbilitySlot.new()
	u.kind = "ult"
	u.key = "9"
	u.big = true
	u.font = head_font
	u.size = Vector2(76, 100)
	u.position = Vector2(184, -10)
	u.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ab_root.add_child(u)
	ab_ult = u
	# Ultimate gauge: five purple segments under the slots
	pass   # the ultimate gauge is its own bar again (bottom center)
	# Gems above the ultimate = Blink charges left this drive
	for i in 3:
		var g := Label.new()
		g.text = "◆"
		g.add_theme_font_size_override("font_size", 14)
		g.add_theme_color_override("font_outline_color", Color.BLACK)
		g.add_theme_constant_override("outline_size", 4)
		g.position = Vector2(198 + float(i) * 16.0, -30)
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ab_root.add_child(g)
		ab_gems.append(g)


func update_ability_bar(vp: Vector2, t: float) -> void:
	if ab_root == null:
		build_ability_bar()
	ab_root.position = Vector2(vp.x - 280.0, vp.y - 104.0)
	var usable := abilities_usable() or state != "play"
	for sl in ab_slots:
		var a: AbilitySlot = sl
		a.note = ""
		a.frac = 0.0
		a.secs = 0.0
		match a.kind:
			"blink":
				if blink_left <= 0:
					a.note = "NEXT DRIVE"
			"haste":
				if haste_t > 0.0:
					a.frac = haste_t / haste_dur()
				elif haste_used:
					a.note = "NEXT PLAY"
			"ki":
				a.visible = career_pos == "RB"
				var kcd: float = ab_cd.get("ki", 0.0)
				if ki_charging:
					a.note = "AIM"
				elif kcd <= 0.0 and rank("spirit_cannon") > 0 and not ki_beam_used:
					a.note = "HOLD"
				elif kcd > 0.0:
					a.frac = kcd / float(ABILITY_CD["ki"])
					a.secs = kcd
			"shock":
				a.visible = career_pos == "RB"
				if not shock_unlocked():
					a.note = "LOCKED"
				else:
					var cds: float = ab_cd.get("shock", 0.0)
					if cds > 0.0:
						a.frac = cds / float(ABILITY_CD["shock"])
						a.secs = cds
			_:
				var cdv: float = ab_cd.get(a.kind, 0.0)
				if cdv > 0.0:
					a.frac = cdv / float(ABILITY_CD[a.kind])
					a.secs = cdv
		a.modulate = Color(1, 1, 1, 1.0 if usable else 0.6)
		a.queue_redraw()
	var u: AbilitySlot = ab_ult
	u.frac = 1.0 - ult / 100.0 if ult < 100.0 else 0.0
	u.glow = (0.5 + 0.5 * sin(t * 6.0)) if ult >= 100.0 else 0.0
	u.queue_redraw()
	pass
	var charges := blink_charges()
	for i in 3:
		var g: Label = ab_gems[i]
		g.visible = i < charges
		g.add_theme_color_override("font_color", Color(0.72, 0.4, 1.0) if i < blink_left else Color(0.15, 0.15, 0.2))


# ================================================================== TOUCHDOWN REPLAY

var replay_frames: Array = []   # {"t", "figs": {id: [pos, yaw, anim, body_rot, ball_vis]}, "ball": [vis, xform], "focus"}
var replay_figs := {}           # root instance id -> fig dict
var rec_accum := 0.0
var replay_t := 0.0
var replay_end := 0.0
var replay_focus := Vector3.ZERO
var replay_ui: Control


func replay_all_figs() -> Array:
	var out := []
	for f in [rb_fig, qb_fig]:
		if not (f as Dictionary).is_empty():
			out.append(f)
	for d in defenders:
		out.append(d["fig"])
	for o in linemen:
		out.append(o["fig"])
	for r in receivers:
		out.append(r["fig"])
	return out


func record_frame(delta: float) -> void:
	if drill_kind != "" or in_camp:
		return
	rec_accum += delta
	if rec_accum < 1.0 / 30.0:
		return
	rec_accum = 0.0
	var fr := {"t": play_time, "figs": {}, "ball": [ball_node.visible, ball_node.transform], "focus": Vector3(pos.x, 0.0, pos.y)}
	for f in replay_all_figs():
		var fig: Dictionary = f
		if not fig.has("root") or not is_instance_valid(fig["root"]):
			continue
		var root: Node3D = fig["root"]
		var id := root.get_instance_id()
		replay_figs[id] = fig
		var bv := fig.has("ball") and is_instance_valid(fig["ball"]) and (fig["ball"] as Node3D).visible
		(fr["figs"] as Dictionary)[id] = [root.position, root.rotation.y, String(fig.get("anim", "idle")), (fig["body"] as Node3D).rotation, bv]
	replay_frames.append(fr)


func fig_anims(fig: Dictionary) -> Dictionary:
	if fig.get("hero", false):
		return hero_anims
	if fig.has("anims"):
		return fig["anims"]
	return human_anims


func start_replay() -> void:
	if replay_frames.size() < 6:
		advance()
		return
	state = "replay"
	center.hide()
	celebrate_t = 0.0
	for d in defenders:
		var f: Dictionary = d["fig"]
		f.erase("tackle_t")
	for f in replay_all_figs():
		(f as Dictionary).erase("force")
	var last_t: float = replay_frames[replay_frames.size() - 1]["t"]
	replay_end = last_t + 0.6
	replay_t = maxf(0.0, last_t - 8.0)   # just the last 8 seconds of the play
	if replay_ui == null:
		replay_ui = Control.new()
		replay_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(replay_ui)
		for top in [true, false]:
			var bar := ColorRect.new()
			bar.name = "Top" if top else "Bottom"
			bar.color = Color(0, 0, 0, 0.85)
			replay_ui.add_child(bar)
		var tag := slant(Color(0.75, 0.08, 0.1, 0.95), Color(0.35, 0.02, 0.04, 0.95), Vector2(190, 44), false, 14.0, Color.WHITE, 2.0)
		tag.name = "Tag"
		replay_ui.add_child(tag)
		var tl := ui_label("●  REPLAY", 24, Color.WHITE, italic_font, 6)
		tl.position = Vector2(24, 6)
		tag.add_child(tl)
		var skip := ui_label("Enter to skip", 15, Color(0.75, 0.78, 0.9), null, 4)
		skip.name = "Skip"
		replay_ui.add_child(skip)
	var vp := get_viewport().get_visible_rect().size
	(replay_ui.get_node("Top") as ColorRect).size = Vector2(vp.x, 56)
	var bot := replay_ui.get_node("Bottom") as ColorRect
	bot.size = Vector2(vp.x, 56)
	bot.position = Vector2(0, vp.y - 56)
	(replay_ui.get_node("Tag") as Control).position = Vector2(28, 70)
	(replay_ui.get_node("Skip") as Control).position = Vector2(vp.x - 140, vp.y - 40)
	replay_ui.show()
	flash_rect.color = Color(1, 1, 1, 0.6)
	replay_process(0.0)


func replay_process(delta: float) -> void:
	replay_t += delta
	if replay_t >= replay_end:
		end_replay()
		return
	var i := 0
	while i < replay_frames.size() - 2 and float(replay_frames[i + 1]["t"]) <= replay_t:
		i += 1
	var a: Dictionary = replay_frames[i]
	var b: Dictionary = replay_frames[mini(i + 1, replay_frames.size() - 1)]
	var span := maxf(float(b["t"]) - float(a["t"]), 0.0001)
	var k := clampf((replay_t - float(a["t"])) / span, 0.0, 1.0)
	replay_focus = (a["focus"] as Vector3).lerp(b["focus"], k)
	var fa: Dictionary = a["figs"]
	var fb: Dictionary = b["figs"]
	for id in fa:
		if not replay_figs.has(id):
			continue
		var fig: Dictionary = replay_figs[id]
		if not is_instance_valid(fig["root"]):
			continue
		var ra: Array = fa[id]
		var rb_: Array = fb.get(id, ra)
		var root: Node3D = fig["root"]
		root.position = (ra[0] as Vector3).lerp(rb_[0], k)
		root.rotation.y = lerp_angle(float(ra[1]), float(rb_[1]), k)
		(fig["body"] as Node3D).rotation = (ra[3] as Vector3).lerp(rb_[3], k)
		var want: String = ra[2]
		var an := fig_anims(fig)
		if String(fig.get("anim", "")) != want and an.has(want):
			var ap: AnimationPlayer = fig["ap"]
			ap.play(an[want], 0.15)
			fig["anim"] = want
		if fig.has("ball") and is_instance_valid(fig["ball"]):
			(fig["ball"] as Node3D).visible = bool(ra[4])
	var bl: Array = a["ball"]
	ball_node.visible = bool(bl[0])
	if ball_node.visible:
		ball_node.transform = (bl[1] as Transform3D).interpolate_with((b["ball"] as Array)[1], k)


func end_replay() -> void:
	if state != "replay":
		return
	if replay_ui:
		replay_ui.hide()
	ball_node.visible = false
	state = "after_play"
	advance()


# ================================================================== BONDS (Rosa, Kira, Coach Stone, Goku) + STORY BEATS

const BOND_XP := [0, 30, 80, 150, 250, 400]   # points needed for Lv 0..5
const BOND_CHARS = DataStory.BOND_CHARS   # data/story.gd
const BOND_STORIES = DataStory.BOND_STORIES   # data/story.gd
const SEASON_STORIES = DataStory.SEASON_STORIES   # data/story.gd

var bonds := {"rosa": 0, "kira": 0, "coach": 0, "goku": 0}
var bond_week := {}         # id -> games_played when you last hung out
var bond_perks := []        # e.g. "rosa3"
var story_seen := []
var story_queue: Array = []
var story_i := 0
var bond_npcs_built := {}


func bond_level(id: String) -> int:
	var pts: int = bonds.get(id, 0)
	var lv := 0
	for i in BOND_XP.size():
		if pts >= int(BOND_XP[i]):
			lv = i
	return lv


func bond_bar(id: String) -> String:
	var lv := bond_level(id)
	var pts: int = bonds.get(id, 0)
	var s := ""
	for i in 5:
		s += "♥" if i < lv else "♡"
	if lv >= 5:
		return "%s  MAX" % s
	return "%s   %d / %d" % [s, pts, int(BOND_XP[lv + 1])]


func can_hang(id: String) -> bool:
	return int(bond_week.get(id, -1)) != games_played and bond_level(id) < 5


func add_bond(id: String, amount: int) -> void:
	var before := bond_level(id)
	bonds[id] = int(bonds.get(id, 0)) + amount
	var after := bond_level(id)
	for lv in range(before + 1, after + 1):
		var msg := bond_reward(id, lv)
		anime_banner("♥ BOND UP!  %s  Lv %d" % [String(BOND_CHARS[id]["name"]).to_upper(), lv], Color(1.0, 0.55, 0.75))
		popup(Vector2(TOWN_ORIGIN.x, TOWN_ORIGIN.z) + town_pos, msg, Color(1.0, 0.75, 0.85), TOWN_ORIGIN.y + 3.0)
		if BOND_STORIES.has("%s%d" % [id, lv]):
			story_queue_add("%s%d" % [id, lv])
	refresh_tags()
	update_hud()


## What Josh gets at each bond level.
func bond_reward(id: String, lv: int) -> String:
	var text: String = (BOND_CHARS[id]["rewards"] as Array)[lv - 1]
	var key := "%s%d" % [id, lv]
	match key:
		"rosa1":
			gold += 150
		"rosa2", "kira4", "goku2", "coach5":
			var it := roll_loot(true)
			text += ": " + String(it.get("name", "gear"))
		"rosa3", "rosa5", "kira3", "coach4", "goku3", "goku5":
			if not bond_perks.has(key):
				bond_perks.append(key)
		"rosa4":
			points += 3
		"kira1":
			gold += 100
		"kira2":
			points += 2
		"kira5":
			gold += 250
		"coach1":
			points += 2
		"coach2":
			tree_points += 1
		"coach3":
			gold += 150
		"goku1":
			gold += 50
		"goku4":
			points += 2
	return text


func refresh_bond_npcs() -> void:
	var wanted := {"rosa": park_done, "kira": interview_done}
	var spots := {"rosa": Vector2(12.5, -5.0), "kira": Vector2(-12.0, -5.0)}
	for id in wanted:
		if not wanted[id] or bond_npcs_built.has(id):
			continue
		var fig: Dictionary
		if id == "rosa":
			fig = civilian(make_figure(Color(0.85, 0.3, 0.45), Color(0.35, 0.18, 0.1), -1, town_root))
		else:
			fig = civilian(make_figure(Color(0.22, 0.26, 0.38), Color(0.1, 0.08, 0.06), -1, town_root))
		var bc: Dictionary = BOND_CHARS[id]
		var data := {"id": id, "name": bc["name"], "pos": bc["title"], "num": -1, "spot": spots[id], "lines": bc["lines"]}
		var tag := Label3D.new()
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		small_tag(tag)
		tag.position = Vector3((spots[id] as Vector2).x, 2.9, (spots[id] as Vector2).y)
		town_root.add_child(tag)
		town_mates.append({"data": data, "fig": fig, "tag": tag})
		town_obstacles.append({"c": spots[id], "r": 0.7})
		animate_fig(fig, spots[id], Vector2.ZERO, false, 0.0)
		bond_npcs_built[id] = true
	refresh_tags()


func show_bond_dialog(m: Dictionary, extra: String) -> void:
	var id := String(m["id"])
	var bc: Dictionary = BOND_CHARS[id]
	var lines: Array = bc["lines"]
	var t := "%s  —  %s\n♥ BOND Lv %d   %s\n\n\"%s\"" % [bc["name"], bc["title"], bond_level(id), bond_bar(id), lines[dialog_line % lines.size()]]
	var lv := bond_level(id)
	if lv < 5:
		t += "\n\nNext bond reward: " + String((bc["rewards"] as Array)[lv])
	t += "\n\n[1] Keep talking     "
	if can_hang(id):
		t += "[2] Hang out (1 energy, ♥ +25)     "
	elif lv < 5:
		t += "(You already hung out this week)     "
	t += "[E] Leave"
	if extra != "":
		t += "\n\n" + extra
	dialog_label.text = t
	dialog_label.show()
	dialog_label.reset_size()
	set_portrait(String(bc["portrait"]), String(bc["name"]).to_upper())
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func hang_out(id: String) -> void:
	if not can_hang(id):
		return
	if energy <= 0:
		show_dialog("You're out of energy. Play a game to recharge.")
		return
	energy -= 1
	bond_week[id] = games_played
	var bc: Dictionary = BOND_CHARS[id]
	var what: String = (bc["hang"] as Array).pick_random()
	add_bond(id, 25)
	show_dialog(what + "   ♥ +25")
	if not story_queue.is_empty():
		var go := func() -> void:
			if state == "dialog":
				close_dialog()
			start_story(story_queue.pop_front())
		get_tree().create_timer(1.6).timeout.connect(go)


func story_queue_add(key: String) -> void:
	if not story_seen.has(key) and not story_queue.has(key):
		story_queue.append(key)


func pending_story() -> String:
	for g in SEASON_STORIES:
		var key := "season%d" % int(g)
		if games_played >= int(g) and not story_seen.has(key):
			return key
	if not story_queue.is_empty():
		return story_queue.pop_front()
	return ""


func story_lines(key: String) -> Array:
	if key.begins_with("season"):
		return SEASON_STORIES.get(int(key.substr(6)), [])
	return BOND_STORIES.get(key, [])


## A short scene with portraits; Enter moves through the lines.
func start_story(key: String) -> void:
	var lines := story_lines(key)
	if lines.is_empty():
		return
	if not story_seen.has(key):
		story_seen.append(key)
	story_lines_cur = lines
	story_i = 0
	state = "story"
	show_story_line()


var story_lines_cur: Array = []


func show_story_line() -> void:
	var ln: Array = story_lines_cur[story_i]
	var spk: String = ln[0]
	var txt: String = ln[2]
	dialog_label.text = ("%s\n\n%s" % [spk, txt] if spk != "" else "%s" % txt) + "\n\n[Enter] ▸"
	dialog_label.show()
	dialog_label.reset_size()
	if String(ln[1]) != "":
		set_portrait(String(ln[1]), spk)
	else:
		set_portrait("", "")
	var vp := get_viewport().get_visible_rect().size
	dialog_label.position = Vector2((vp.x - dialog_label.size.x) * 0.5, vp.y - dialog_label.size.y - 24.0)


func story_next() -> void:
	story_i += 1
	if story_i >= story_lines_cur.size():
		dialog_label.hide()
		set_portrait("", "")
		state = "town"
		save_game()
		return
	show_story_line()


# ---- Soul Bonds screen (B in town)
const BOND_ORDER := ["rosa", "kira", "coach", "goku"]
const BOND_COL := {"rosa": Color(1.0, 0.45, 0.7), "kira": Color(0.35, 0.85, 0.95), "coach": Color(0.45, 0.9, 0.5), "goku": Color(1.0, 0.7, 0.3)}
const BOND_DESC := {
	"rosa": "Runs the bakery on Main Street. The first person in Hearthfield who believed in you, and she tells everyone.",
	"kira": "Hearthfield Herald reporter. Smart, nosy, and the only one still digging into what really happened.",
	"coach": "Head coach of the Legends. Tough as nails. She gave you your last shot and expects you to earn it.",
	"goku": "Your dog. Loyal, fast, and convinced every squirrel in the park is a defensive back.",
}
var bonds_root: Control
var bond_sel := 0


func bond_known(id: String) -> bool:
	return id == "coach" or id == "goku" or (id == "rosa" and park_done) or (id == "kira" and interview_done)


func bond_face(id: String) -> Texture2D:
	if id == "goku":
		return goku_tex()
	return portrait_tex(String(BOND_CHARS[id]["portrait"]))


## Little dog portrait for Goku.
func goku_tex() -> ImageTexture:
	if _faces.has("goku_dog"):
		return _faces["goku_dog"]
	var S := 64
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		img.fill_rect(Rect2i(0, y, S, 1), Color(1.0, 0.82, 0.55).lerp(Color(0.75, 0.38, 0.2), float(y) / S))
	var fur := Color(0.92, 0.62, 0.3)
	var cream := Color(1.0, 0.93, 0.8)
	_ellipse(img, Vector2(17, 20), Vector2(7, 13), fur.darkened(0.25), false)
	_ellipse(img, Vector2(47, 20), Vector2(7, 13), fur.darkened(0.25), false)
	_ellipse(img, Vector2(32, 36), Vector2(19, 18), fur, true)
	_ellipse(img, Vector2(32, 46), Vector2(11, 9), cream, false)
	_ellipse(img, Vector2(25, 33), Vector2(3, 3), Color(0.1, 0.07, 0.05), false)
	_ellipse(img, Vector2(39, 33), Vector2(3, 3), Color(0.1, 0.07, 0.05), false)
	_ellipse(img, Vector2(32, 42), Vector2(4, 3), Color(0.12, 0.08, 0.07), false)
	img.fill_rect(Rect2i(30, 49, 4, 5), Color(0.95, 0.4, 0.45))
	var tex := ImageTexture.create_from_image(img)
	_faces["goku_dog"] = tex
	return tex


func show_bonds() -> void:
	tips_seen["BONDS_seen"] = true
	dialog_mate = {}
	dialog_label.hide()
	set_portrait("", "")
	state = "bonds"
	refresh_bonds()


func close_bonds() -> void:
	if bonds_root:
		bonds_root.queue_free()
	bonds_root = null
	state = "town"


func refresh_bonds() -> void:
	if bonds_root:
		bonds_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	bonds_root = Control.new()
	bonds_root.size = vp
	ui_layer.add_child(bonds_root)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.03, 0.11, 0.96)
	bg.size = vp
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bonds_root.add_child(bg)
	var pink := Color(1.0, 0.55, 0.85)
	var gold := Color(0.98, 0.82, 0.45)
	var id: String = BOND_ORDER[bond_sel]
	var bc: Dictionary = BOND_CHARS[id]
	var known := bond_known(id)
	var col: Color = BOND_COL[id]
	var lv := bond_level(id)
	# Title
	var t := ui_label("♥ Soul Bonds", 44, pink, italic_font, 10)
	t.position = Vector2(28, 14)
	bonds_root.add_child(t)
	var st := ui_label("Deepen your bonds to unlock perks, gifts and story events.", 15, Color(0.85, 0.82, 0.92), null, 3)
	st.position = Vector2(34, 72)
	bonds_root.add_child(st)
	# Left: the people
	var ly := 108.0
	for i in BOND_ORDER.size():
		var cid: String = BOND_ORDER[i]
		var ck := bond_known(cid)
		var sel := i == bond_sel
		var ccol: Color = BOND_COL[cid]
		var card := slant(Color(0.24, 0.12, 0.3, 0.95) if sel else Color(0.12, 0.07, 0.17, 0.95), Color(0.08, 0.04, 0.12, 0.95),
			Vector2(330, 92), false, 10.0, gold if sel else Color(0.35, 0.25, 0.45), 3.0 if sel else 1.5)
		card.position = Vector2(24, ly)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		if sel:
			card.glow = 0.8
		bonds_root.add_child(card)
		var fc := TextureRect.new()
		fc.texture = bond_face(cid)
		fc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fc.size = Vector2(76, 76)
		fc.position = Vector2(16, 8)
		fc.modulate = Color.WHITE if ck else Color(0.1, 0.08, 0.14)
		fc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(fc)
		var nm := ui_label(String(BOND_CHARS[cid]["name"]) if ck else "???", 22, Color.WHITE, italic_font, 5)
		nm.position = Vector2(104, 10)
		card.add_child(nm)
		var rk := ui_label(("♥ Rank %d" % bond_level(cid)) if ck else "Not met yet", 15, ccol if ck else Color(0.55, 0.5, 0.62), null, 3)
		rk.position = Vector2(106, 40)
		card.add_child(rk)
		for sgi in 5:
			var sg := ColorRect.new()
			sg.color = ccol if (ck and sgi < bond_level(cid)) else Color(1, 1, 1, 0.12)
			sg.size = Vector2(34, 8)
			sg.position = Vector2(106 + sgi * 40, 66)
			sg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(sg)
		var ci := i
		var click := func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				bond_sel = ci
				refresh_bonds()
		card.gui_input.connect(click)
		ly += 102
	# Center: who they are, rank, effects
	var cx := 384.0
	var flag := slant(Color(0.55, 0.12, 0.2), Color(0.3, 0.05, 0.1), Vector2(56, 70), false, 0.0, gold, 2.0)
	flag.position = Vector2(cx, 104)
	bonds_root.add_child(flag)
	var fh := ui_label("♥", 34, gold, null, 4)
	fh.size = Vector2(56, 70)
	fh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fh.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	flag.add_child(fh)
	var big := ui_label(String(bc["name"]) if known else "???", 46, Color.WHITE, italic_font, 10)
	big.position = Vector2(cx + 72, 96)
	bonds_root.add_child(big)
	var ttl := ui_label(("◇ " + String(bc["title"])) if known else "◇ You haven't met them yet", 17, gold, italic_font, 4)
	ttl.position = Vector2(cx + 76, 150)
	bonds_root.add_child(ttl)
	var desc := ui_label(String(BOND_DESC[id]) if known else "Keep playing. Some people in Hearthfield are worth meeting.", 15, Color(0.86, 0.84, 0.92), null, 3)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size = Vector2(450, 44)
	desc.position = Vector2(cx, 184)
	bonds_root.add_child(desc)
	var heart := ui_label("♥", 86, Color(0.95, 0.35, 0.7) if known else Color(0.4, 0.3, 0.45), null, 8)
	heart.position = Vector2(cx - 4, 222)
	bonds_root.add_child(heart)
	var hn := ui_label(str(lv) if known else "?", 34, Color.WHITE, head_font, 6)
	hn.size = Vector2(70, 50)
	hn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hn.position = Vector2(cx + 4, 250)
	bonds_root.add_child(hn)
	var brt := ui_label("Bond Rank", 20, Color.WHITE, italic_font, 4)
	brt.position = Vector2(cx + 100, 236)
	bonds_root.add_child(brt)
	for sgi in 5:
		var sg2 := ColorRect.new()
		sg2.color = col if (known and sgi < lv) else Color(1, 1, 1, 0.12)
		sg2.size = Vector2(62, 14)
		sg2.position = Vector2(cx + 100 + sgi * 68, 268)
		bonds_root.add_child(sg2)
		var nl := ui_label(str(sgi + 1), 12, Color(0.75, 0.72, 0.82), null, 2)
		nl.size = Vector2(62, 16)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.position = Vector2(cx + 100 + sgi * 68, 286)
		bonds_root.add_child(nl)
	var pts: int = bonds.get(id, 0)
	var ptxt := "MAX BOND" if lv >= 5 else "%d / %d bond points to Rank %d" % [pts, int(BOND_XP[lv + 1]), lv + 1]
	var pl := ui_label(ptxt if known else "", 13, Color(0.8, 0.76, 0.88), null, 2)
	pl.position = Vector2(cx + 100, 306)
	bonds_root.add_child(pl)
	var be := ui_label("Bond Effects", 24, gold, italic_font, 5)
	be.position = Vector2(cx, 330)
	bonds_root.add_child(be)
	var rewards: Array = bc["rewards"]
	var ry := 366.0
	for r in rewards.size():
		var got := known and lv > r
		var row := slant(Color(0.2, 0.1, 0.26, 0.95) if got else Color(0.11, 0.06, 0.15, 0.95), Color(0.08, 0.04, 0.12, 0.95),
			Vector2(450, 50), false, 8.0, col if (known and r == lv) else Color(0.35, 0.25, 0.45), 2.0 if (known and r == lv) else 1.0)
		row.position = Vector2(cx, ry)
		bonds_root.add_child(row)
		var mark := ui_label("✓" if got else "·", 20, Color(0.55, 1.0, 0.6) if got else Color(0.6, 0.55, 0.68), null, 3)
		mark.position = Vector2(14, 12)
		row.add_child(mark)
		var rl := ui_label("Rank %d" % (r + 1), 16, Color.WHITE if got else Color(0.7, 0.66, 0.78), italic_font, 3)
		rl.position = Vector2(38, 14)
		row.add_child(rl)
		var txt := String(rewards[r])
		var head := txt
		var body := ""
		if txt.contains(":"):
			head = txt.split(":")[0]
			body = txt.substr(txt.find(":") + 1).strip_edges()
		var rh := ui_label(head if known else "???", 15, gold if got else Color(0.85, 0.8, 0.9), null, 3)
		rh.position = Vector2(118, 6)
		rh.size = Vector2(320, 20)
		rh.clip_text = true
		row.add_child(rh)
		if body != "" and known:
			var rb := ui_label(body, 12, Color(0.82, 0.8, 0.88), null, 2)
			rb.position = Vector2(118, 27)
			rb.size = Vector2(320, 18)
			rb.clip_text = true
			row.add_child(rb)
		if not got:
			var lk := lock_icon(Color(0.6, 0.55, 0.7))
			lk.position = Vector2(420, 15)
			row.add_child(lk)
		ry += 56
	# Right: big portrait + next rank
	var rx := 860.0
	var art := TextureRect.new()
	art.texture = bond_face(id)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.size = Vector2(minf(380.0, vp.x - rx - 20), minf(380.0, vp.x - rx - 20))
	art.position = Vector2(rx, 40)
	art.modulate = Color.WHITE if known else Color(0.06, 0.04, 0.08)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bonds_root.add_child(art)
	var np := slant(Color(0.16, 0.08, 0.22, 0.97), Color(0.08, 0.04, 0.12, 0.97), Vector2(minf(380.0, vp.x - rx - 20), 190), false, 10.0, gold, 2.0)
	np.position = Vector2(rx, 430)
	bonds_root.add_child(np)
	var nt := ui_label(("Next Rank (%d)" % (lv + 1)) if (known and lv < 5) else ("Max Rank" if known else "Locked"), 20, Color.WHITE, italic_font, 4)
	nt.position = Vector2(18, 10)
	np.add_child(nt)
	var ev_txt := ""
	if not known:
		ev_txt = "Meet them in Hearthfield first."
	elif lv >= 5:
		ev_txt = "You two are as close as it gets. Every perk is unlocked."
	else:
		var story := "%s%d" % [id, lv + 1]
		ev_txt = "REWARD:  %s" % String(rewards[lv])
		if BOND_STORIES.has(story):
			ev_txt += "\n\nBOND EVENT: a new story scene unlocks at Rank %d." % (lv + 1)
		ev_txt += "\n\nHow: %s" % ("pet Goku in town (F)." if id == "goku" else "talk to %s in town and hang out (press 2, 1 energy, once a week)." % String(bc["name"]).split(" ")[0])
	var evl := ui_label(ev_txt, 14, Color(0.88, 0.85, 0.94), null, 2)
	evl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	evl.size = Vector2(np.size.x - 36, 140)
	evl.position = Vector2(18, 44)
	np.add_child(evl)
	# Bottom: overall bonus + buttons
	var perks: Array = []
	for bid in BOND_ORDER:
		var rw: Array = BOND_CHARS[bid]["rewards"]
		for r2 in mini(bond_level(bid), rw.size()):
			var tx := String(rw[r2])
			if tx.contains(":") and tx.split(":")[0] == tx.split(":")[0].to_upper():
				perks.append(tx.substr(tx.find(":") + 1).strip_edges())
	var ob := slant(Color(0.2, 0.1, 0.24, 0.97), Color(0.08, 0.04, 0.12, 0.97), Vector2(820, 64), false, 14.0, gold, 2.0)
	ob.position = Vector2(24, vp.y - 80)
	bonds_root.add_child(ob)
	var obt := ui_label("Overall Bond Bonus", 18, gold, italic_font, 4)
	obt.position = Vector2(20, 6)
	ob.add_child(obt)
	var obl := ui_label("   |   ".join(PackedStringArray(perks)) if not perks.is_empty() else "No permanent perks yet. Reach Rank 3 with someone to unlock one.", 13, Color.WHITE, null, 2)
	obl.position = Vector2(22, 34)
	obl.size = Vector2(780, 22)
	obl.clip_text = true
	ob.add_child(obl)
	var keys := ui_label("W / S  select     CLICK  a card     B  back", 15, Color(0.8, 0.76, 0.9), italic_font, 3)
	keys.position = Vector2(vp.x - 380, vp.y - 50)
	bonds_root.add_child(keys)


const CONTEST_R := 2.4   # yards: a defender this close to the catch point contests it


# ================================================================== PASS DEFENSE PROGRESSION

var cov_skill := 0.3


## How good this defense is in coverage, 0 (loose) to 1 (elite).
## Rises with the opponent's rating (Iron League ~0.1 ... Legends League ~0.9),
## and your QB's vision/accuracy plus your receivers' levels push it back down.
func coverage_skill() -> float:
	var raw := opp_rating() / 85.0
	var qb := (stat_val("vision") + stat_val("accuracy")) * 0.5 / 99.0
	var mates := 0.0
	for slot in ["WR1", "WR2", "TE"]:
		mates += float(mate_level(lineup[slot]))
	mates = (mates / 3.0 - 1.0) / 9.0
	var style_bonus := 0.12 if opp_style() == "ballhawk" else (0.05 if opp_style() == "swarm" else 0.0)
	return clampf(raw + 0.12 + style_bonus - 0.22 * qb - 0.15 * mates, 0.0, 1.0)


## After his route, a receiver keeps hunting for open grass: every second or so he
## picks a spot that's away from defenders, in front of the QB, within throwing range,
## not on top of a teammate, and leaning the way the QB is scrambling.
func improv_target(r: Dictionary, delta: float) -> Vector2:
	var t: float = float(r.get("improv_t", 0.0)) - delta
	r["improv_t"] = t
	if t > 0.0 and r.has("improv_to"):
		return r["improv_to"]
	r["improv_t"] = randf_range(0.8, 1.2)
	var rp: Vector2 = r["pos"]
	var is_back := String(r["slot"]) == "RB"
	var max_x := los + (7.0 if is_back else 30.0)
	var best := rp
	var best_score := -999.0
	for i in 12:
		var a := TAU * float(i) / 12.0
		for dist in [4.0, 7.0]:
			var c: Vector2 = rp + Vector2(cos(a), sin(a)) * float(dist)
			c.x = clampf(c.x, los + 1.5, max_x)
			c.y = clampf(c.y, 2.0, FIELD_W - 2.0)
			var sep := 99.0
			for d in defenders:
				if float(d["stun"]) > 0.0:
					continue
				sep = minf(sep, (d["pos"] as Vector2).distance_to(c))
			var score := minf(sep, 8.0)
			var crowd := 99.0
			for o in receivers:
				if not is_same(o, r):
					crowd = minf(crowd, (o["pos"] as Vector2).distance_to(c))
			if crowd < 5.0:
				score -= (5.0 - crowd) * 0.8
			score -= maxf(c.distance_to(pos) - 28.0, 0.0) * 0.5   # stay in throwing range
			score += vel.normalized().dot((c - rp).normalized()) * 1.2 if vel.length() > 2.0 else 0.0   # drift with the scramble
			if score > best_score:
				best_score = score
				best = c
	r["improv_to"] = best
	return best


# ================================================================== PRESS CONFERENCE SCREEN

var press_root: Control
var press_q: RichTextLabel
var press_react: RichTextLabel
var press_cards: Array = []
var press_ticker: Label
var press_score: Label
var press_hint: Label
var speaker_plate: Label


func build_press() -> void:
	var vp := get_viewport().get_visible_rect().size
	press_root = Control.new()
	press_root.size = vp
	press_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(press_root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.12)
	bg.size = vp
	press_root.add_child(bg)
	# Step-and-repeat backdrop
	var wall := Label.new()
	var row := ""
	for i in 14:
		row += "HERALD  ✦  LEGENDS  ✦  "
	var txt := ""
	for j in 18:
		txt += ("            " if j % 2 == 1 else "") + row + "\n"
	wall.text = txt
	wall.add_theme_font_size_override("font_size", 22)
	wall.add_theme_color_override("font_color", Color(0.25, 0.35, 0.7, 0.18))
	if italic_font:
		wall.add_theme_font_override("font", italic_font)
	wall.position = Vector2(-60, -10)
	press_root.add_child(wall)
	var flashes := FlashField.new()
	flashes.size = vp
	flashes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	press_root.add_child(flashes)
	# Header: LIVE tag + title + final score
	var live := slant(Color(0.85, 0.08, 0.1), Color(0.5, 0.03, 0.05), Vector2(118, 40), false, 12.0, Color.WHITE, 2.0)
	live.position = Vector2(30, 24)
	press_root.add_child(live)
	var ll := ui_label("●  LIVE", 22, Color.WHITE, italic_font, 5)
	ll.position = Vector2(18, 5)
	live.add_child(ll)
	var title := ui_label("POST-GAME PRESS CONFERENCE", 30, GOLD_TXT, italic_font, 8)
	title.position = Vector2(166, 24)
	press_root.add_child(title)
	press_score = ui_label("", 22, Color.WHITE, italic_font, 6)
	press_score.position = Vector2(vp.x - 420, 30)
	press_score.size = Vector2(390, 30)
	press_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	press_root.add_child(press_score)
	# Kira on the left
	var kfr := slant(Color(0.12, 0.16, 0.35), Color(0.05, 0.07, 0.15), Vector2(250, 270), false, 20.0, GOLD, 3.0)
	kfr.position = Vector2(40, 110)
	press_root.add_child(kfr)
	var kf := TextureRect.new()
	kf.texture = portrait_tex("reporter")
	kf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kf.size = Vector2(200, 200)
	kf.position = Vector2(25, 12)
	kfr.add_child(kf)
	var kn := slant(Color(0.85, 0.65, 0.25), Color(0.55, 0.35, 0.1), Vector2(250, 48), false, 14.0, Color(0, 0, 0, 0), 0.0)
	kn.position = Vector2(0, 222)
	kfr.add_child(kn)
	var knl := ui_label("KIRA LANE", 22, Color(0.08, 0.05, 0.02), italic_font, 0)
	knl.position = Vector2(24, 2)
	kn.add_child(knl)
	var kns := ui_label("HEARTHFIELD HERALD", 12, Color(0.15, 0.08, 0.02), null, 0)
	kns.position = Vector2(26, 28)
	kn.add_child(kns)
	# Josh at the podium on the right
	var jfr := slant(Color(0.08, 0.12, 0.3), Color(0.03, 0.05, 0.12), Vector2(250, 270), true, 20.0, GOLD, 3.0)
	jfr.position = Vector2(vp.x - 290, 110)
	press_root.add_child(jfr)
	var jf := TextureRect.new()
	jf.texture = hero_portrait if hero_portrait else face_tex("you")
	jf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	jf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	jf.size = Vector2(210, 210)
	jf.position = Vector2(20, 8)
	jfr.add_child(jf)
	var jn := slant(HOME_JERSEY.lightened(0.2), HOME_JERSEY.darkened(0.4), Vector2(250, 48), true, 14.0, Color(0, 0, 0, 0), 0.0)
	jn.position = Vector2(0, 222)
	jfr.add_child(jn)
	var jnl := ui_label("JOSH  #%d" % int(player_info("you")["num"]), 22, Color.WHITE, italic_font, 5)
	jnl.position = Vector2(30, 2)
	jn.add_child(jnl)
	var jns := ui_label("HEARTHFIELD LEGENDS  ·  %s" % career_pos, 12, Color(0.85, 0.9, 1.0), null, 3)
	jns.position = Vector2(32, 28)
	jn.add_child(jns)
	# Mic stand in front of Josh
	var mic := ColorRect.new()
	mic.color = Color(0.15, 0.15, 0.18)
	mic.size = Vector2(6, 70)
	mic.position = Vector2(vp.x - 168, 408)
	press_root.add_child(mic)
	var mic_head := ColorRect.new()
	mic_head.color = Color(0.3, 0.3, 0.35)
	mic_head.size = Vector2(22, 30)
	mic_head.position = Vector2(vp.x - 176, 384)
	press_root.add_child(mic_head)
	# The question (and Kira's reaction to your last answer)
	var qbox := slant(Color(0.97, 0.96, 0.92, 0.97), Color(0.86, 0.85, 0.8, 0.97), Vector2(vp.x - 680, 230), false, 22.0, GOLD, 3.0)
	qbox.position = Vector2(320, 120)
	press_root.add_child(qbox)
	press_react = RichTextLabel.new()
	press_react.bbcode_enabled = true
	press_react.fit_content = true
	press_react.scroll_active = false
	press_react.position = Vector2(36, 16)
	press_react.size = Vector2(vp.x - 750, 60)
	press_react.add_theme_font_size_override("normal_font_size", 17)
	press_react.add_theme_color_override("default_color", Color(0.35, 0.3, 0.25))
	qbox.add_child(press_react)
	press_q = RichTextLabel.new()
	press_q.bbcode_enabled = true
	press_q.fit_content = true
	press_q.scroll_active = false
	press_q.position = Vector2(36, 76)
	press_q.size = Vector2(vp.x - 750, 140)
	press_q.add_theme_font_size_override("normal_font_size", 24)
	press_q.add_theme_font_size_override("bold_font_size", 24)
	press_q.add_theme_color_override("default_color", Color(0.06, 0.07, 0.12))
	qbox.add_child(press_q)
	# Answer cards
	for i in 3:
		var card := slant(Color(0.08, 0.12, 0.3, 0.96), Color(0.03, 0.05, 0.12, 0.96), Vector2(vp.x - 680, 58), false, 16.0, Color(0.45, 0.55, 0.85), 2.0)
		card.position = Vector2(320, 376 + float(i) * 68.0)
		press_root.add_child(card)
		var badge := slant(GOLD, GOLD.darkened(0.3), Vector2(52, 40), false, 8.0, Color(0, 0, 0, 0), 0.0)
		badge.position = Vector2(22, 9)
		card.add_child(badge)
		var bl := ui_label(str(i + 1), 24, Color(0.08, 0.05, 0.02), italic_font, 0)
		bl.position = Vector2(18, 4)
		badge.add_child(bl)
		var al := ui_label("", 16, Color.WHITE, null, 4)
		al.position = Vector2(90, 4)
		al.size = Vector2(vp.x - 920, 50)
		al.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		al.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		card.add_child(al)
		var tag := ui_label("", 12, GOLD_TXT, italic_font, 3)
		tag.position = Vector2(vp.x - 820, 8)
		tag.size = Vector2(130, 44)
		card.add_child(tag)
		press_cards.append({"card": card, "text": al, "tag": tag})
	press_hint = ui_label("Press Enter to continue", 22, Color.WHITE, italic_font, 6)
	press_hint.size = Vector2(vp.x - 680, 30)
	press_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	press_hint.position = Vector2(320, 372)
	press_hint.visible = false
	press_root.add_child(press_hint)
	# Headline ticker
	var tick_bg := ColorRect.new()
	tick_bg.color = Color(0.75, 0.06, 0.08)
	tick_bg.size = Vector2(vp.x, 36)
	tick_bg.position = Vector2(0, vp.y - 36)
	press_root.add_child(tick_bg)
	var tick_clip := Control.new()
	tick_clip.clip_contents = true
	tick_clip.size = Vector2(vp.x, 36)
	tick_clip.position = Vector2(0, vp.y - 36)
	press_root.add_child(tick_clip)
	press_ticker = ui_label("", 18, Color.WHITE, italic_font, 4)
	press_ticker.position = Vector2(vp.x, 6)
	tick_clip.add_child(press_ticker)


func press_show(reaction: String, question: String, answers: Array) -> void:
	if press_root == null:
		build_press()
	press_root.visible = true
	dialog_label.hide()
	set_portrait("", "")
	center.hide()
	var opp := opponent_name().split(" ")[1].to_upper()
	press_score.text = "FINAL   LEGENDS %d  –  %d %s" % [home_score, away_score, opp]
	press_react.text = ("[i]%s[/i]" % reaction) if reaction != "" else "[i]Kira Lane steps up to the front row, recorder in hand.[/i]"
	press_q.text = "[b]%s[/b]" % question
	var tones := {"morale": "WARM\n+5% stats next game", "morale_s": "HUMBLE\n+3% stats next game", "ult": "FIERY\nUlt starts at 50%",
		"vow": "BOLD\n+50 XP", "leave": "COLD\nEnds the interview", "none": "PLAIN\nNo effect"}
	for i in press_cards.size():
		var pc: Dictionary = press_cards[i]
		var card: SlantBox = pc["card"]
		if i < answers.size():
			var a: Array = answers[i]
			card.visible = true
			(pc["text"] as Label).text = String(a[0])
			(pc["tag"] as Label).text = String(tones.get(String(a[1]), ""))
			card.modulate.a = 0.0
			card.position.x = 360.0
			var tw := create_tween()
			tw.tween_property(card, "modulate:a", 1.0, 0.18).set_delay(0.08 * i)
			tw.parallel().tween_property(card, "position:x", 320.0, 0.22).set_delay(0.08 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			card.visible = false
	press_hint.visible = answers.is_empty()
	var head := ["DISGRACED STAR'S COMEBACK: \"I'm not done.\"", "LEGENDS FAN FAVORITE TALKS PAST, FUTURE",
		"HERALD EXCLUSIVE: ONE YEAR LATER", "IS HEARTHFIELD'S NEW #%d THE REAL DEAL?" % int(player_info("you")["num"])]
	press_ticker.text = "    ●    ".join(PackedStringArray(head)) + "    ●    " + "    ●    ".join(PackedStringArray(head))
	press_ticker.position.x = get_viewport().get_visible_rect().size.x
	var tk := create_tween()
	tk.tween_property(press_ticker, "position:x", -2600.0, 28.0)
	flash_rect.color = Color(1, 1, 1, 0.5)


func press_hide() -> void:
	if press_root:
		press_root.visible = false


# ================================================================== LEVEL-UP SCREEN (polished)

var lu_root: Control


func show_levelup_fancy() -> void:
	state = "levelup"
	center.hide()
	var vp := get_viewport().get_visible_rect().size
	var gained := level - level_at_kickoff
	lu_root = Control.new()
	lu_root.size = vp
	lu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(lu_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.06, 0.88)
	dim.size = vp
	lu_root.add_child(dim)
	var rays := Sunburst.new()
	rays.size = Vector2(vp.x * 1.4, vp.x * 1.4)
	rays.position = Vector2(vp.x * 0.5, vp.y * 0.34) - rays.size * 0.5
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lu_root.add_child(rays)
	# Title: gold with a hot shadow
	var sh := ui_label("LEVEL UP!", 110, Color(0.9, 0.35, 0.1), italic_font, 0)
	var tl := ui_label("LEVEL UP!", 110, Color(1.0, 0.86, 0.35), italic_font, 20)
	tl.add_theme_color_override("font_outline_color", Color(0.25, 0.08, 0.0))
	for l in [sh, tl]:
		var lbl: Label = l
		lbl.size = Vector2(vp.x, 140)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.position = Vector2(0, vp.y * 0.08)
		lbl.pivot_offset = Vector2(vp.x * 0.5, 70)
		lu_root.add_child(lbl)
	sh.position += Vector2(6, 7)
	# Big level number in a ring
	var ring := RingFrame.new()
	ring.col = GOLD
	ring.size = Vector2(190, 190)
	ring.position = Vector2(vp.x * 0.5 - 95, vp.y * 0.3)
	lu_root.add_child(ring)
	var lv_small := ui_label("LV", 22, GOLD_TXT, italic_font, 5)
	lv_small.size = Vector2(190, 30)
	lv_small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv_small.position = Vector2(0, 28)
	ring.add_child(lv_small)
	var lv_num := ui_label(str(level_at_kickoff), 84, Color.WHITE, italic_font, 10)
	lv_num.size = Vector2(190, 110)
	lv_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv_num.position = Vector2(0, 50)
	ring.add_child(lv_num)
	# XP bar for the new level
	var bar := ui_bar(Color(0.35, 0.9, 0.4), 420, 14)
	bar.position = Vector2(vp.x * 0.5 - 210, vp.y * 0.3 + 210)
	bar.max_value = xp_to_next()
	bar.value = 0
	lu_root.add_child(bar)
	var bar_l := ui_label("%d / %d XP to Level %d" % [xp, xp_to_next(), level + 1], 14, Color(0.8, 0.85, 1.0), null, 4)
	bar_l.size = Vector2(420, 20)
	bar_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar_l.position = Vector2(vp.x * 0.5 - 210, vp.y * 0.3 + 230)
	lu_root.add_child(bar_l)
	# Reward cards
	var cards := [["+%d" % (gained * POINTS_PER_LEVEL), "STAT POINTS", Color(0.3, 0.6, 1.0)],
		["+%d" % gained, "SKILL TREE POINT" + ("" if gained == 1 else "S"), Color(0.7, 0.4, 1.0)]]
	var cw := 220.0
	var total := cw * cards.size() + 20.0 * (cards.size() - 1)
	for i in cards.size():
		var cd: Array = cards[i]
		var col: Color = cd[2]
		var card := slant(col.darkened(0.35), col.darkened(0.75), Vector2(cw, 110), false, 16.0, col.lightened(0.3), 2.5)
		var fx := vp.x * 0.5 - total * 0.5 + float(i) * (cw + 20.0)
		card.position = Vector2(fx, vp.y + 40)
		lu_root.add_child(card)
		var big := ui_label(String(cd[0]), 46, Color.WHITE, italic_font, 8)
		big.size = Vector2(cw, 56)
		big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		big.position = Vector2(0, 8)
		card.add_child(big)
		var small := ui_label(String(cd[1]), 15, col.lightened(0.5), italic_font, 4)
		small.size = Vector2(cw, 24)
		small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		small.position = Vector2(0, 70)
		card.add_child(small)
		var tc := create_tween()
		tc.tween_property(card, "position:y", vp.y * 0.3 + 270.0, 0.4).set_delay(0.9 + 0.12 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var hint := ui_label("Spend them in town:  P = build your player   ·   T = skill tree", 15, Color(0.6, 0.65, 0.8), null, 4)
	hint.size = Vector2(vp.x, 24)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, vp.y - 92)
	lu_root.add_child(hint)
	var go := ui_label("PRESS ENTER", 24, Color.WHITE, italic_font, 6)
	go.size = Vector2(vp.x, 34)
	go.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	go.position = Vector2(0, vp.y - 60)
	lu_root.add_child(go)
	var pulse := go.create_tween().set_loops()
	pulse.tween_property(go, "modulate:a", 0.25, 0.6)
	pulse.tween_property(go, "modulate:a", 1.0, 0.6)
	# Animate: title slams in, number counts up with a tick per level, bar fills
	for l in [sh, tl]:
		(l as Control).scale = Vector2(2.6, 2.6)
		(l as Control).modulate.a = 0.0
		var tt := create_tween()
		tt.tween_property(l, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tt.parallel().tween_property(l, "modulate:a", 1.0, 0.15)
	var steps := maxi(gained, 1)
	for i in steps:
		var lvn := level_at_kickoff + i + 1
		var tick := func() -> void:
			if is_instance_valid(lv_num):
				lv_num.text = str(lvn)
				lv_num.pivot_offset = lv_num.size * 0.5
				lv_num.scale = Vector2(1.5, 1.5)
				var tp := create_tween()
				tp.tween_property(lv_num, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				play_sfx("chime", 0.05, -4.0)
				flash_rect.color = Color(1.0, 0.9, 0.5, 0.35)
		get_tree().create_timer(0.45 + 0.35 * i).timeout.connect(tick)
	var tb := create_tween()
	tb.tween_property(bar, "value", float(xp), 0.8).set_delay(0.6 + 0.35 * steps)
	confetti(Vector3(pos.x, 2.0, pos.y), 80)


# ================================================================== FULL GAME SIMULATION + BOX SCORE
# A game is 4 quarters of 6:00. You play one drive at the start of the 2nd quarter and one at the
# start of the 4th; everything else (both teams, play by play, with stats) is simulated around you.

const AWAY_FIRST := ["D.", "M.", "T.", "J.", "K.", "R.", "B.", "C.", "L.", "A.", "S.", "V."]
const AWAY_LAST := ["Harlow", "Okafor", "Brandt", "Castillo", "Wren", "Mbeki", "Holloway", "Sato", "Kessler", "Price",
	"Vance", "Ruiz", "Fontaine", "Achebe", "Lund", "Marsh", "Calder", "Ibarra", "Doyle", "Strand", "Kaine", "Novak"]
const SIM_GAIN := 1.8   # simulated gains scaled up for the arcade 30-yard first downs
const AWAY_SLOTS := ["QB", "RB", "WR1", "WR2", "TE", "DL1", "DL2", "LB1", "LB2", "CB1", "S1"]

var qscore := {"home": [0, 0, 0, 0, 0], "away": [0, 0, 0, 0, 0]}   # Q1..Q4, OT
var tstats := {"home": {}, "away": {}}
var away_roster := {}       # slot -> name
var away_stats := {}        # name -> {stat: n, "slot": slot}
var score_log: Array = []   # {q, clk, side, text, h, a}
var sim_q := 1
var sim_clock := QUARTER_SECS
var first_recv := "home"    # who got the opening kickoff
var box_root: Control


func reset_game_sim() -> void:
	qscore = {"home": [0, 0, 0, 0, 0], "away": [0, 0, 0, 0, 0]}
	tstats = {"home": {}, "away": {}}
	away_stats = {}
	score_log = []
	sim_q = 1
	sim_clock = QUARTER_SECS
	first_recv = "home" if randf() < 0.5 else "away"
	# Their roster: seeded by team + season so the same team keeps the same names
	away_roster = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(opponent_name() + str(season) + "roster")
	var used := {}
	for sl in AWAY_SLOTS:
		var nm := ""
		for tries in 20:
			nm = AWAY_FIRST[rng.randi_range(0, AWAY_FIRST.size() - 1)] + " " + AWAY_LAST[rng.randi_range(0, AWAY_LAST.size() - 1)]
			if not used.has(nm):
				break
		used[nm] = true
		away_roster[sl] = nm
	if not league_teams.is_empty():
		var tm: Dictionary = league_teams[opp_team_idx]
		var star := String(tm.get("star", ""))
		if star != "":
			var role := String(tm.get("star_role", "LB"))
			var slot: String = {"DL": "DL1", "LB": "LB1", "CB": "CB1", "S": "S1"}.get(role, "LB1")
			away_roster[slot] = star


func other_side(side: String) -> String:
	return "away" if side == "home" else "home"


func tb(side: String, key: String, n: int) -> void:
	var d: Dictionary = tstats[side]
	d[key] = int(d.get(key, 0)) + n


func tbv(side: String, key: String) -> int:
	return int((tstats[side] as Dictionary).get(key, 0))


func ast(slot: String, key: String, n: int) -> void:
	var nm := String(away_roster.get(slot, ""))
	if nm == "":
		return
	if not away_stats.has(nm):
		away_stats[nm] = {"slot": slot}
	var d: Dictionary = away_stats[nm]
	d[key] = int(d.get(key, 0)) + n


func opp_abbr() -> String:
	return opponent_name().split(" ")[1].to_upper()


func side_name(side: String) -> String:
	return "LEGENDS" if side == "home" else opp_abbr()


## Points on the board: score, line score and the scoring summary all in one place.
func score_pts(side: String, pts: int, q: int, clk: float, text: String) -> void:
	if side == "home":
		home_score += pts
	else:
		away_score += pts
	var arr: Array = qscore[side]
	arr[clampi(q - 1, 0, 4)] = int(arr[clampi(q - 1, 0, 4)]) + pts
	score_log.append({"q": q, "clk": int(clk), "side": side, "text": text, "h": home_score, "a": away_score})


func clk_str(secs: float) -> String:
	var t := maxi(int(ceil(secs)), 0)
	return "%d:%02d" % [t / 60, t % 60]


func q_label(q: int) -> String:
	return ["1ST", "2ND", "3RD", "4TH", "OT"][clampi(q - 1, 0, 4)]


## Team strength on a 1-10ish scale, used only by the simulation.
func sim_off_power(side: String) -> float:
	if side == "away":
		return opp_sim_power()
	var tot := 0.0
	var slots := ["QB", "RB", "WR1", "WR2", "TE", "LT", "LG", "C", "RG", "RT"]
	for sl in slots:
		var pid := String(lineup.get(sl, ""))
		tot += clampf(float(level if pid == "you" else mate_level(pid)), 1.0, 12.0)
	var p := tot / float(slots.size())
	if has_perk("leader"):
		p += 0.8
	return p + prep_bonus * 10.0


func sim_def_power(side: String) -> float:
	return opp_sim_power() if side == "away" else team_defense()


func opp_sim_power() -> float:
	return clampf(1.0 + opp_rating() * 0.1, 1.0, 11.0)


func home_def_slot(kind: String) -> String:
	var pool: Array
	match kind:
		"sack":
			pool = ["LE", "RE", "DT", "NT", "LE", "RE", "WLB", "MLB"]
		"int":
			pool = ["CB1", "CB2", "FS", "SS", "CB1", "CB2", "MLB"]
		_:
			pool = ["MLB", "MLB", "WLB", "SLB", "WLB", "SLB", "FS", "SS", "CB1", "CB2", "DT", "NT", "LE", "RE"]
	return String(lineup.get(String(pool.pick_random()), ""))


func away_def_slot(kind: String) -> String:
	var pool: Array
	match kind:
		"sack":
			pool = ["DL1", "DL2", "DL1", "DL2", "LB1", "LB2"]
		"int":
			pool = ["CB1", "S1", "CB1", "S1", "LB1"]
		_:
			pool = ["LB1", "LB1", "LB2", "LB2", "S1", "CB1", "DL1", "DL2"]
	# Their star shows up more
	if not league_teams.is_empty():
		var star := String((league_teams[opp_team_idx] as Dictionary).get("star", ""))
		for sl in pool.duplicate():
			if String(away_roster.get(sl, "")) == star:
				pool.append(sl)
				pool.append(sl)
	return String(pool.pick_random())


## Credit a tackle / sack / pick to whichever defense was on the field.
func credit_def(def_side: String, kind: String) -> String:
	var who := ""
	if def_side == "home":
		var id := home_def_slot(kind)
		who = "Josh" if id == "you" else String(player_info(id)["name"])
		add_stat(id, "tkl", 1 if kind != "int" else 0)
		if kind == "sack":
			add_stat(id, "sack", 1)
		elif kind == "int":
			add_stat(id, "int", 1)
	else:
		var sl := away_def_slot(kind)
		who = String(away_roster.get(sl, ""))
		ast(sl, "tkl", 1 if kind != "int" else 0)
		if kind == "sack":
			ast(sl, "sack", 1)
		elif kind == "int":
			ast(sl, "int", 1)
	if kind == "sack":
		tb(def_side, "sacks", 1)
	return who


## One offensive play's stats. who: "rb"/"fb" for runs, target slot for passes.
func credit_off(side: String, kind: String, who: String, yards: int, td: bool, extra := "") -> void:
	var tdn := 1 if td else 0
	if side == "home":
		var qb := String(lineup["QB"])
		match kind:
			"run":
				var rb := String(lineup[who])
				add_stat(rb, "rush_att", 1)
				add_stat(rb, "rush_yds", yards)
				add_stat(rb, "rush_td", tdn)
			"pass":
				add_stat(qb, "pass_att", 1)
				if extra == "cmp":
					var tg := String(lineup[who])
					add_stat(qb, "pass_cmp", 1)
					add_stat(qb, "pass_yds", yards)
					add_stat(qb, "pass_td", tdn)
					add_stat(tg, "rec", 1)
					add_stat(tg, "rec_yds", yards)
					add_stat(tg, "rec_td", tdn)
				elif extra == "int":
					add_stat(qb, "pass_int", 1)
	else:
		match kind:
			"run":
				ast("RB", "rush_att", 1)
				ast("RB", "rush_yds", yards)
				ast("RB", "rush_td", tdn)
			"pass":
				ast("QB", "pass_att", 1)
				if extra == "cmp":
					ast("QB", "pass_cmp", 1)
					ast("QB", "pass_yds", yards)
					ast("QB", "pass_td", tdn)
					ast(who, "rec", 1)
					ast(who, "rec_yds", yards)
					ast(who, "rec_td", tdn)
				elif extra == "int":
					ast("QB", "pass_int", 1)


func sim_player_name(side: String, slot: String) -> String:
	if side == "home":
		var id := String(lineup.get(slot, ""))
		return "Josh" if id == "you" else String(player_info(id)["name"])
	return String(away_roster.get(slot, "?"))


## Simulate one possession, play by play, until a score, a turnover, a punt or the quarter ends.
## Returns {"result", "plays", "yds", "secs", "next_ball", "desc"}.
func sim_possession(side: String, start_ball: int) -> Dictionary:
	var dside := other_side(side)
	var edge := sim_off_power(side) - sim_def_power(dside)
	var ball := start_ball
	var down := 1
	var togo := FIRST_DOWN_YDS
	var plays := 0
	var yds := 0
	var secs := 0.0
	var result := ""
	var desc := ""
	var next_ball := 25
	var me := home_score if side == "home" else away_score
	var them := away_score if side == "home" else home_score
	while result == "":
		if sim_clock <= 0.0:
			result = "end"
			break
		# 4th down: kick it, punt it, or go for it when desperate
		if down == 4:
			var late := sim_q == 4 and sim_clock < 150.0 and me < them
			var kick_ok := ball >= 62 and not (late and them - me > 3)
			if kick_ok:
				var dist := 100 - ball + 17
				var make := clampf(0.98 - float(dist - 20) * 0.013, 0.35, 0.97)
				secs += 5.0
				sim_clock -= 5.0
				if randf() < make:
					result = "fg"
					desc = "%d-yd field goal" % dist
					score_pts(side, 3, sim_q, sim_clock, "%s %d-yd field goal" % [side_name(side), dist])
				else:
					result = "miss"
					desc = "%d-yd field goal NO GOOD" % dist
					next_ball = clampi(100 - ball, 20, 80)
				break
			elif not late and not (togo <= 1 and ball >= 45):
				result = "punt"
				var net := randi_range(34, 48)
				next_ball = clampi(100 - (ball + net), 5, 40)
				if ball + net >= 100:
					next_ball = 20
				secs += 6.0
				sim_clock -= 6.0
				break
		plays += 1
		tb(side, "plays", 1)
		var is_pass := randf() < (0.62 if sim_q == 4 and me < them else 0.5)
		var gain := 0
		var t := randf_range(26.0, 40.0)
		var line_kind := "run"
		if is_pass:
			var r := randf()
			var p_sack := clampf(0.06 - edge * 0.006, 0.02, 0.14)
			var p_int := clampf(0.028 - edge * 0.003, 0.008, 0.07)
			var p_cmp := clampf(0.6 + edge * 0.03, 0.35, 0.85)
			if r < p_sack:
				gain = -randi_range(3, 9)
				credit_def(dside, "sack")
				line_kind = "sack"
			elif r < p_sack + p_int:
				credit_off(side, "pass", "", 0, false, "int")
				var picker := credit_def(dside, "int")
				tb(side, "to", 1)
				result = "int"
				desc = "picked off by %s" % picker
				next_ball = clampi(100 - ball - randi_range(0, 15), 5, 95)
				secs += 8.0
				sim_clock -= 8.0
				break
			elif r < p_sack + p_int + (1.0 - p_sack - p_int) * p_cmp:
				gain = randi_range(4, 15) + int(round(edge * 0.6))
				if randf() < 0.12:
					gain += randi_range(12, 38)
				gain = maxi(int(round(gain * SIM_GAIN)), 1)
				line_kind = "cmp"
			else:
				line_kind = "inc"
				t = randf_range(6.0, 9.0)
		else:
			gain = randi_range(-2, 7) + int(round(edge * 0.5))
			if randf() < 0.08:
				gain += randi_range(10, 40)
			if side == "home" and String(lineup["RB"]) == "you":
				gain += int(stat_val("speed") / 40.0)
			if gain > 0:
				gain = int(round(gain * SIM_GAIN))
			if randf() < 0.012:
				var fby := "FB" if randf() < 0.12 else "RB"
				credit_off(side, "run", fby, gain, false)
				credit_def(dside, "tkl")
				tb(side, "to", 1)
				tb(side, "rush_yds", gain)
				result = "fumble"
				desc = "Fumble, recovered by the defense"
				next_ball = clampi(100 - (ball + gain), 5, 95)
				secs += t
				sim_clock -= t
				break
		var td := ball + gain >= 100
		if td:
			gain = 100 - ball
		# Book the play
		match line_kind:
			"run":
				var who := "FB" if randf() < 0.12 else "RB"
				credit_off(side, "run", who, gain, td)
				tb(side, "rush_yds", gain)
				if not td:
					credit_def(dside, "tkl")
				if td:
					desc = "%s %d-yd TD run" % [sim_player_name(side, who), gain]
			"cmp":
				var roll := randf()
				var tgt := "WR1"
				for pr in [["WR1", 0.34], ["WR2", 0.27], ["TE", 0.2], ["RB", 0.13], ["FB", 0.06]]:
					roll -= float(pr[1])
					if roll <= 0.0:
						tgt = pr[0]
						break
				if side == "away" and tgt == "FB":
					tgt = "TE"
				credit_off(side, "pass", tgt, gain, td, "cmp")
				tb(side, "pass_yds", gain)
				if not td:
					credit_def(dside, "tkl")
				if td:
					desc = "%s %d-yd TD pass to %s" % [sim_player_name(side, "QB"), gain, sim_player_name(side, tgt)]
			"inc":
				credit_off(side, "pass", "", 0, false, "inc")
			"sack":
				tb(side, "pass_yds", gain)
		secs += t
		sim_clock -= t
		yds += gain
		if td:
			result = "td"
			score_pts(side, 7, sim_q, maxf(sim_clock, 0.0), desc)
			break
		ball = clampi(ball + gain, 1, 99)
		if down == 3:
			tb(side, "third_att", 1)
		if gain >= togo:
			if down == 3:
				tb(side, "third_cv", 1)
			tb(side, "fd", 1)
			down = 1
			togo = mini(FIRST_DOWN_YDS, 100 - ball)
		else:
			togo -= gain
			down += 1
			if down > 4:
				result = "downs"
				next_ball = clampi(100 - ball, 5, 95)
				break
	sim_clock = maxf(sim_clock, 0.0)
	tb(side, "top", int(secs))
	return {"result": result, "plays": plays, "yds": yds, "secs": secs, "next_ball": next_ball, "desc": desc}


func home_def_slot_name(kind: String) -> String:
	var pool: Array = ["CB1", "CB2", "FS", "SS"] if kind == "int" else ["MLB", "WLB", "SLB"]
	return String(pool.pick_random())


## One summary line for a simulated possession.
func poss_line(side: String, r: Dictionary) -> String:
	var res := String(r["result"])
	var what := ""
	match res:
		"td":
			what = "TOUCHDOWN — %s" % r["desc"]
		"fg":
			what = "FIELD GOAL (%s)" % r["desc"]
		"miss":
			what = "Missed FG (%s)" % r["desc"]
		"punt":
			what = "Punt"
		"int":
			what = "INTERCEPTED — %s" % r["desc"]
		"fumble":
			what = "FUMBLE — lost it"
		"downs":
			what = "Turnover on downs"
		_:
			what = "End of quarter"
	var d := "%d play%s, %d yd%s" % [int(r["plays"]), "" if int(r["plays"]) == 1 else "s", int(r["yds"]), "" if absi(int(r["yds"])) == 1 else "s"]
	return "%s %s   %s:  %s  ·  %s" % [q_label(sim_q), clk_str(sim_clock), side_name(side), d, what]


## Simulate from the current clock until the quarter ends. Returns the summary lines.
func sim_rest_of_quarter(q: int, side: String, start_ball: int) -> Array:
	var lines: Array = []
	sim_q = q
	var ball := start_ball
	var poss := side
	var guard := 0
	while sim_clock > 0.0 and guard < 12:
		guard += 1
		var r := sim_possession(poss, ball)
		lines.append(poss_line(poss, r))
		ball = int(r["next_ball"])
		poss = other_side(poss)
	return lines


## Q1 before your first drive.
func sim_first_quarter() -> void:
	sim_clock = QUARTER_SECS
	var lines := sim_rest_of_quarter(1, first_recv, 25)
	sim_lines = ["— 1ST QUARTER —"]
	sim_lines.append_array(lines)
	sim_lines.append("End of Q1:  LEGENDS %d — %d %s.  Your offense takes the field." % [home_score, away_score, opp_abbr()])


# ---------------------------------------------------------------- post-game BOX SCORE screen

func bs_label(page: Control, txt: String, sz: int, col: Color, at: Vector2, w := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT, font: Font = null, outline := 3) -> Label:
	var l := ui_label(txt, sz, col, font, outline)
	l.position = at
	if w > 0.0:
		l.size = Vector2(w, float(sz) + 8.0)
		l.horizontal_alignment = align
		l.clip_text = true
	page.add_child(l)
	return l


func bs_panel(page: Control, at: Vector2, sz: Vector2, title: String) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", flat_box(Color(0.05, 0.06, 0.1, 0.94), Color(0.25, 0.28, 0.38), 1, 10, 0))
	p.position = at
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(p)
	if title != "":
		var bar := ColorRect.new()
		bar.color = Color(0.7, 0.12, 0.14)
		bar.size = Vector2(4, 18)
		bar.position = Vector2(14, 13)
		p.add_child(bar)
		var tl := ui_label(title, 16, GOLD_TXT, italic_font, 3)
		tl.position = Vector2(26, 9)
		p.add_child(tl)
	return p


func best_of(tbl: Dictionary, stat_key: String, need_key: String) -> String:
	var best := ""
	var best_v := -99999
	for id in tbl:
		var d: Dictionary = tbl[id]
		if int(d.get(need_key, 0)) > 0 and int(d.get(stat_key, 0)) > best_v:
			best_v = int(d.get(stat_key, 0))
			best = String(id)
	return best


func best_defender(tbl: Dictionary) -> String:
	var best := ""
	var best_v := 0
	for id in tbl:
		var d: Dictionary = tbl[id]
		var v := int(d.get("tkl", 0)) + int(d.get("sack", 0)) * 3 + int(d.get("int", 0)) * 4
		if v > best_v:
			best_v = v
			best = String(id)
	return best


## Four leader lines for one team: [[tag, name, line], ...]
func leader_rows(tbl: Dictionary, home: bool) -> Array:
	var out: Array = []
	var nm := func(id: String) -> String:
		if not home:
			return id
		return "Josh" if id == "you" else String(player_info(id)["name"])
	var bp := best_of(tbl, "pass_yds", "pass_att")
	if bp != "":
		var d: Dictionary = tbl[bp]
		out.append(["PASS", nm.call(bp), "%d/%d, %d yds, %d TD%s" % [int(d.get("pass_cmp", 0)), int(d.get("pass_att", 0)), int(d.get("pass_yds", 0)),
			int(d.get("pass_td", 0)), (", %d INT" % int(d.get("pass_int", 0))) if int(d.get("pass_int", 0)) > 0 else ""]])
	var br := best_of(tbl, "rush_yds", "rush_att")
	if br != "":
		var d2: Dictionary = tbl[br]
		out.append(["RUSH", nm.call(br), "%d car, %d yds, %d TD" % [int(d2.get("rush_att", 0)), int(d2.get("rush_yds", 0)), int(d2.get("rush_td", 0))]])
	var bc := best_of(tbl, "rec_yds", "rec")
	if bc != "":
		var d3: Dictionary = tbl[bc]
		out.append(["REC", nm.call(bc), "%d rec, %d yds, %d TD" % [int(d3.get("rec", 0)), int(d3.get("rec_yds", 0)), int(d3.get("rec_td", 0))]])
	var bd := best_defender(tbl)
	if bd != "":
		var d4: Dictionary = tbl[bd]
		var parts := ["%d tkl" % int(d4.get("tkl", 0))]
		if int(d4.get("sack", 0)) > 0:
			parts.append("%d sack%s" % [int(d4["sack"]), "" if int(d4["sack"]) == 1 else "s"])
		if int(d4.get("int", 0)) > 0:
			parts.append("%d INT" % int(d4["int"]))
		out.append(["DEF", nm.call(bd), ", ".join(PackedStringArray(parts))])
	return out


func show_box_score() -> void:
	state = "box_score"
	center.hide()
	if book_panel:
		book_panel.visible = false
	if box_root:
		box_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	box_root = Control.new()
	box_root.size = vp
	box_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(box_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.9)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_root.add_child(dim)
	var W := 1180.0
	var H := 712.0
	var sc := minf(1.0, minf((vp.x - 24.0) / W, (vp.y - 16.0) / H))
	var page := Control.new()
	page.size = Vector2(W, H)
	page.scale = Vector2(sc, sc)
	page.position = (vp - Vector2(W, H) * sc) * 0.5
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_root.add_child(page)
	var hc := HOME_JERSEY.lightened(0.25)
	var ac := opp_color()
	var won := home_score > away_score
	var had_ot := int((qscore["home"] as Array)[4]) + int((qscore["away"] as Array)[4]) > 0

	# ---- header: big final score
	var head := Panel.new()
	head.add_theme_stylebox_override("panel", flat_box(Color(0.04, 0.05, 0.09, 0.97), Color(0.3, 0.32, 0.42), 1, 12, 0))
	head.size = Vector2(W, 112)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(head)
	var lstripe := slant(hc, hc.darkened(0.5), Vector2(420, 112), false, 26.0, hc, 0.0)
	head.add_child(lstripe)
	var rstripe := slant(ac.darkened(0.5), ac, Vector2(420, 112), true, 26.0, ac, 0.0)
	rstripe.position = Vector2(W - 420, 0)
	head.add_child(rstripe)
	bs_label(head, "HEARTHFIELD", 16, Color(1, 1, 1, 0.75), Vector2(26, 18), 0.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font)
	bs_label(head, "LEGENDS", 44, Color.WHITE, Vector2(24, 38), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 8)
	var on := opponent_name().split(" ")
	bs_label(head, on[0].to_upper(), 16, Color(1, 1, 1, 0.75), Vector2(W - 400, 18), 374.0, HORIZONTAL_ALIGNMENT_RIGHT, italic_font)
	bs_label(head, opp_abbr(), 44, Color.WHITE, Vector2(W - 420, 38), 394.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 8)
	bs_label(head, "FINAL / OT" if had_ot else "FINAL", 18, GOLD_TXT, Vector2(W * 0.5 - 100, 10), 200.0, HORIZONTAL_ALIGNMENT_CENTER, italic_font)
	var hs := bs_label(head, str(home_score), 64, Color.WHITE if won else Color(0.55, 0.58, 0.66), Vector2(W * 0.5 - 190, 26), 140.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 10)
	bs_label(head, "—", 40, Color(0.6, 0.62, 0.7), Vector2(W * 0.5 - 30, 40), 60.0, HORIZONTAL_ALIGNMENT_CENTER, head_font)
	var as_ := bs_label(head, str(away_score), 64, Color.WHITE if not won else Color(0.55, 0.58, 0.66), Vector2(W * 0.5 + 50, 26), 140.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 10)
	bs_label(head, "WIN" if won else "LOSS", 14, Color(0.4, 1.0, 0.55) if won else Color(1.0, 0.45, 0.4), Vector2(W * 0.5 - 100, 90), 200.0, HORIZONTAL_ALIGNMENT_CENTER, italic_font)

	# ---- line score
	var ls := bs_panel(page, Vector2(0, 124), Vector2(500, 132), "SCORING BY QUARTER")
	var cols := ["1", "2", "3", "4"]
	if had_ot:
		cols.append("OT")
	var cx := 190.0
	var cw := (500.0 - cx - 80.0) / float(cols.size())
	for i in cols.size():
		bs_label(ls, String(cols[i]), 14, Color(0.6, 0.64, 0.74), Vector2(cx + cw * i, 40), cw, HORIZONTAL_ALIGNMENT_CENTER, italic_font)
	bs_label(ls, "T", 14, GOLD_TXT, Vector2(500 - 80, 40), 60.0, HORIZONTAL_ALIGNMENT_CENTER, italic_font)
	var rows2 := [["home", "LEGENDS", hc, home_score], ["away", opp_abbr(), ac, away_score]]
	for ri in 2:
		var row: Array = rows2[ri]
		var ry := 64.0 + ri * 32.0
		var chip := ColorRect.new()
		chip.color = row[2]
		chip.size = Vector2(6, 22)
		chip.position = Vector2(18, ry + 2)
		ls.add_child(chip)
		bs_label(ls, String(row[1]), 20, Color.WHITE, Vector2(32, ry - 2), 150.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 4)
		var arr: Array = qscore[row[0]]
		for i in cols.size():
			bs_label(ls, str(int(arr[i])), 20, Color(0.92, 0.94, 1.0), Vector2(cx + cw * i, ry - 2), cw, HORIZONTAL_ALIGNMENT_CENTER, head_font, 3)
		var tw_ := (int(row[3]) > int(rows2[1 - ri][3]))
		bs_label(ls, str(int(row[3])), 22, GOLD_TXT if tw_ else Color.WHITE, Vector2(500 - 80, ry - 3), 60.0, HORIZONTAL_ALIGNMENT_CENTER, head_font, 4)

	# ---- scoring summary
	var ss := bs_panel(page, Vector2(0, 266), Vector2(500, 300), "SCORING SUMMARY")
	var shown := score_log.slice(maxi(score_log.size() - 10, 0))
	if shown.is_empty():
		bs_label(ss, "No points scored. A defensive slugfest.", 15, Color(0.6, 0.64, 0.74), Vector2(26, 46), 0.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font)
	for i in shown.size():
		var e: Dictionary = shown[i]
		var ey := 42.0 + i * 25.0
		var qc := ("OT" if int(e["q"]) >= 5 else "Q%d" % int(e["q"])) + " " + clk_str(float(e["clk"]))
		bs_label(ss, qc, 13, Color(0.6, 0.64, 0.74), Vector2(16, ey + 2), 70.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)
		var ch := ColorRect.new()
		ch.color = hc if String(e["side"]) == "home" else ac
		ch.size = Vector2(4, 18)
		ch.position = Vector2(90, ey + 2)
		ss.add_child(ch)
		bs_label(ss, String(e["text"]), 14, Color.WHITE, Vector2(100, ey), 320.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)
		bs_label(ss, "%d-%d" % [int(e["h"]), int(e["a"])], 14, GOLD_TXT, Vector2(420, ey), 66.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 2)

	# ---- team stats, mirrored bars
	var ts := bs_panel(page, Vector2(512, 124), Vector2(668, 442), "TEAM STATS")
	bs_label(ts, "LEGENDS", 18, hc.lightened(0.3), Vector2(24, 38), 200.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 3)
	bs_label(ts, opp_abbr(), 18, ac.lightened(0.3), Vector2(668 - 224, 38), 200.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 3)
	var hy := tbv("home", "pass_yds") + tbv("home", "rush_yds")
	var ay := tbv("away", "pass_yds") + tbv("away", "rush_yds")
	var top_h := tbv("home", "top")
	var top_a := tbv("away", "top")
	var srows := [
		["TOTAL YARDS", hy, ay, str(hy), str(ay)],
		["PASSING", tbv("home", "pass_yds"), tbv("away", "pass_yds"), str(tbv("home", "pass_yds")), str(tbv("away", "pass_yds"))],
		["RUSHING", tbv("home", "rush_yds"), tbv("away", "rush_yds"), str(tbv("home", "rush_yds")), str(tbv("away", "rush_yds"))],
		["FIRST DOWNS", tbv("home", "fd"), tbv("away", "fd"), str(tbv("home", "fd")), str(tbv("away", "fd"))],
		["3RD DOWN", tbv("home", "third_cv"), tbv("away", "third_cv"), "%d/%d" % [tbv("home", "third_cv"), tbv("home", "third_att")], "%d/%d" % [tbv("away", "third_cv"), tbv("away", "third_att")]],
		["TURNOVERS", tbv("home", "to"), tbv("away", "to"), str(tbv("home", "to")), str(tbv("away", "to"))],
		["SACKS", tbv("home", "sacks"), tbv("away", "sacks"), str(tbv("home", "sacks")), str(tbv("away", "sacks"))],
		["POSSESSION", top_h, top_a, clk_str(top_h), clk_str(top_a)],
	]
	var mid := 334.0
	var bar_max := 230.0
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	for i in srows.size():
		var r: Array = srows[i]
		var y := 72.0 + i * 45.0
		bs_label(ts, String(r[0]), 13, Color(0.62, 0.66, 0.76), Vector2(mid - 80, y), 160.0, HORIZONTAL_ALIGNMENT_CENTER, italic_font, 2)
		var hv := maxf(float(r[1]), 0.0)
		var av := maxf(float(r[2]), 0.0)
		var tot := maxf(hv + av, 1.0)
		var track := ColorRect.new()
		track.color = Color(1, 1, 1, 0.06)
		track.size = Vector2(bar_max * 2.0 + 8.0, 8)
		track.position = Vector2(mid - bar_max - 4.0, y + 24)
		ts.add_child(track)
		var hb := ColorRect.new()
		hb.color = hc
		hb.size = Vector2(0, 8)
		hb.position = Vector2(mid - 4.0, y + 24)
		ts.add_child(hb)
		var ab := ColorRect.new()
		ab.color = ac
		ab.size = Vector2(0, 8)
		ab.position = Vector2(mid + 4.0, y + 24)
		ts.add_child(ab)
		var hw := bar_max * hv / tot
		var aw := bar_max * av / tot
		tw.tween_property(hb, "size:x", hw, 0.5).set_delay(0.25 + i * 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(hb, "position:x", mid - 4.0 - hw, 0.5).set_delay(0.25 + i * 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(ab, "size:x", aw, 0.5).set_delay(0.25 + i * 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var better_h := hv > av if String(r[0]) != "TURNOVERS" else hv < av
		var better_a := av > hv if String(r[0]) != "TURNOVERS" else av < hv
		bs_label(ts, String(r[3]), 20, Color.WHITE if better_h else Color(0.7, 0.73, 0.8), Vector2(24, y + 6), 90.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 3)
		bs_label(ts, String(r[4]), 20, Color.WHITE if better_a else Color(0.7, 0.73, 0.8), Vector2(668 - 114, y + 6), 90.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 3)

	# ---- leaders
	var teams := [[game_stats, true, "LEGENDS LEADERS", hc], [away_stats, false, opp_abbr() + " LEADERS", ac]]
	for ti in 2:
		var tinfo: Array = teams[ti]
		var lp := bs_panel(page, Vector2(ti * 596.0, 576), Vector2(584, 112), String(tinfo[2]))
		var lr := leader_rows(tinfo[0], tinfo[1])
		for i in lr.size():
			var row3: Array = lr[i]
			var ly := 36.0 + (i % 2) * 34.0
			var lx := 18.0 + float(i / 2) * 286.0
			var tagr := ColorRect.new()
			var tcol: Color = tinfo[3]
			tagr.color = tcol.darkened(0.2)
			tagr.size = Vector2(44, 18)
			tagr.position = Vector2(lx, ly + 3)
			lp.add_child(tagr)
			bs_label(lp, String(row3[0]), 12, Color.WHITE, Vector2(lx, ly + 2), 44.0, HORIZONTAL_ALIGNMENT_CENTER, italic_font, 2)
			bs_label(lp, String(row3[1]), 15, GOLD_TXT if String(row3[1]) == "Josh" else Color.WHITE, Vector2(lx + 52, ly - 1), 220.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 2)
			bs_label(lp, String(row3[2]), 12, Color(0.72, 0.76, 0.86), Vector2(lx + 52, ly + 15), 226.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)

	bs_label(page, "[Enter] Continue", 16, Color(0.75, 0.78, 0.88), Vector2(W - 260, H - 20), 260.0, HORIZONTAL_ALIGNMENT_RIGHT, italic_font, 3)

	# Entrance: fade + rise, scores slam in
	page.modulate.a = 0.0
	var py := page.position.y
	page.position.y = py + 24.0
	tw.tween_property(page, "modulate:a", 1.0, 0.25)
	tw.tween_property(page, "position:y", py, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for l in [hs, as_]:
		var lb: Label = l
		lb.pivot_offset = Vector2(70, 40)
		lb.scale = Vector2(1.8, 1.8)
		tw.tween_property(lb, "scale", Vector2.ONE, 0.3).set_delay(0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	play_sfx("chime", 0.05, -6.0)


func close_box_score() -> void:
	if box_root:
		box_root.queue_free()
		box_root = null
	state = "game_over"
	refresh_center()


# ---------------------------------------------------------------- simulated-quarter recap (between your drives)

var recap_root: Control
var recap_after: Callable


func show_sim_recap(title: String, lines: Array, after: Callable) -> void:
	recap_after = after
	state = "sim_recap"
	center.hide()
	if book_panel:
		book_panel.visible = false
	if recap_root:
		recap_root.queue_free()
	var vp := get_viewport().get_visible_rect().size
	recap_root = Control.new()
	recap_root.size = vp
	recap_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(recap_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.86)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recap_root.add_child(dim)
	var W := 1000.0
	var row_h := 30.0
	var H := 150.0 + row_h * float(lines.size()) + 50.0
	var sc := minf(1.0, minf((vp.x - 24.0) / W, (vp.y - 16.0) / H))
	var page := Panel.new()
	page.add_theme_stylebox_override("panel", flat_box(Color(0.04, 0.05, 0.09, 0.97), Color(0.3, 0.32, 0.42), 1, 12, 0))
	page.size = Vector2(W, H)
	page.scale = Vector2(sc, sc)
	page.position = (vp - Vector2(W, H) * sc) * 0.5
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recap_root.add_child(page)
	var hc := HOME_JERSEY.lightened(0.25)
	var ac := opp_color()
	var band := slant(Color(0.62, 0.07, 0.09), Color(0.3, 0.03, 0.05), Vector2(W * 0.55, 54), false, 18.0, GOLD, 0.0)
	page.add_child(band)
	bs_label(page, title, 32, Color.WHITE, Vector2(24, 8), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 6)
	bs_label(page, "SIMULATED  ·  PLAY BY PLAY", 13, GOLD_TXT, Vector2(W * 0.55 + 16, 20), 0.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font, 2)
	# Score strip
	var sy := 70.0
	var hchip := ColorRect.new()
	hchip.color = hc
	hchip.size = Vector2(8, 46)
	hchip.position = Vector2(W * 0.5 - 300, sy)
	page.add_child(hchip)
	bs_label(page, "LEGENDS", 26, Color.WHITE, Vector2(W * 0.5 - 284, sy + 6), 180.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 4)
	bs_label(page, "%d  —  %d" % [home_score, away_score], 40, GOLD_TXT, Vector2(W * 0.5 - 100, sy - 2), 200.0, HORIZONTAL_ALIGNMENT_CENTER, head_font, 6)
	bs_label(page, opp_abbr(), 26, Color.WHITE, Vector2(W * 0.5 + 104, sy + 6), 180.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 4)
	var achip := ColorRect.new()
	achip.color = ac
	achip.size = Vector2(8, 46)
	achip.position = Vector2(W * 0.5 + 292, sy)
	page.add_child(achip)
	# Rows
	var y := 136.0
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	for i in lines.size():
		var ln := String(lines[i]).strip_edges()
		var row := Control.new()
		row.position = Vector2(0, y)
		row.size = Vector2(W, row_h)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(row)
		if ln.begins_with("—"):
			var r := ColorRect.new()
			r.color = Color(0.7, 0.12, 0.14)
			r.size = Vector2(4, 18)
			r.position = Vector2(24, 7)
			row.add_child(r)
			bs_label(row, ln.trim_prefix("—").trim_suffix("—").strip_edges() if not ln.contains("HALFTIME") else ln.replace("—", "").strip_edges(), 16, GOLD_TXT, Vector2(36, 3), W - 60.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font, 3)
		elif ln.contains(":  ") and (ln.begins_with("1ST") or ln.begins_with("2ND") or ln.begins_with("3RD") or ln.begins_with("4TH")):
			var parts := ln.split("   ", false, 1)
			var is_home := ln.contains("LEGENDS:")
			var big := ln.contains("TOUCHDOWN") or ln.contains("FIELD GOAL") or ln.contains("INTERCEPTED") or ln.contains("FUMBLE")
			var stripe := ColorRect.new()
			stripe.color = Color(hc.r, hc.g, hc.b, 0.16 if big else 0.07) if is_home else Color(ac.r, ac.g, ac.b, 0.16 if big else 0.07)
			stripe.size = Vector2(W - 40, row_h - 4)
			stripe.position = Vector2(20, 2)
			row.add_child(stripe)
			var chip := ColorRect.new()
			chip.color = hc if is_home else ac
			chip.size = Vector2(5, row_h - 4)
			chip.position = Vector2(20, 2)
			row.add_child(chip)
			bs_label(row, parts[0], 14, Color(0.6, 0.64, 0.74), Vector2(34, 5), 100.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)
			var rest := parts[1] if parts.size() > 1 else ""
			bs_label(row, rest, 15, Color.WHITE if big else Color(0.82, 0.85, 0.92), Vector2(130, 4), W - 170.0, HORIZONTAL_ALIGNMENT_LEFT, head_font if big else null, 2)
		else:
			bs_label(row, ln, 15, Color(0.82, 0.85, 0.92), Vector2(36, 4), W - 60.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)
		row.modulate.a = 0.0
		tw.tween_property(row, "modulate:a", 1.0, 0.2).set_delay(0.1 + i * 0.07)
		y += row_h
	bs_label(page, "[Enter] Continue", 16, Color(0.75, 0.78, 0.88), Vector2(W - 280, H - 36), 256.0, HORIZONTAL_ALIGNMENT_RIGHT, italic_font, 3)
	page.modulate.a = 0.0
	tw.tween_property(page, "modulate:a", 1.0, 0.2)


func close_sim_recap() -> void:
	if recap_root:
		recap_root.queue_free()
		recap_root = null
	var cb := recap_after
	recap_after = Callable()
	if cb.is_valid():
		cb.call()


# ================================================================== SETTINGS (volume) + SAVE & EXIT
# Audio runs through 3 buses: Master, Music, SFX. The sliders set the bus volumes, so every
# sound follows them. Values live in user://settings.cfg and are applied at startup.

const SETTINGS_PATH := "user://settings.cfg"
var vol := {"master": 0.8, "music": 0.7, "sfx": 0.9}
var muted := false
var settings_root: Control
var settings_prev := ""
var settings_sel := 0           # 0-2 sliders, 3 mute, 4 QB throw mode, 5 back, 6 save & exit
var settings_confirm := false   # waiting on "really exit?"
var settings_hits: Array = []   # [Rect2, kind, index]
var settings_drag := -1         # slider being dragged with the mouse
var settings_page: Control


func setup_audio_buses() -> void:
	for nm in ["Music", "SFX"]:
		if AudioServer.get_bus_index(nm) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nm)
			AudioServer.set_bus_send(i, "Master")
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) == OK:
		for key in vol:
			vol[key] = clampf(float(cf.get_value("audio", key, vol[key])), 0.0, 1.0)
		muted = bool(cf.get_value("audio", "muted", false))
		throw_pick = String(cf.get_value("gameplay", "throw_mode", "pause")) != "active"
		throw_tut_seen = bool(cf.get_value("gameplay", "throw_tutorial_seen", false))
	apply_volumes()


func apply_volumes() -> void:
	var names := {"master": "Master", "music": "Music", "sfx": "SFX"}
	for key in names:
		var i := AudioServer.get_bus_index(String(names[key]))
		if i == -1:
			continue
		var v: float = vol[key]
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(i, v <= 0.001 or (key == "master" and muted))


func save_settings() -> void:
	var cf := ConfigFile.new()
	for key in vol:
		cf.set_value("audio", key, vol[key])
	cf.set_value("audio", "muted", muted)
	cf.set_value("gameplay", "throw_mode", "pause" if throw_pick else "active")
	cf.set_value("gameplay", "throw_tutorial_seen", throw_tut_seen)
	cf.save(SETTINGS_PATH)


func open_settings(confirm_exit := false) -> void:
	if state == "settings":
		return
	settings_prev = state
	state = "settings"
	settings_sel = 6 if confirm_exit else 0
	settings_confirm = confirm_exit
	build_settings()


func close_settings() -> void:
	save_settings()
	if settings_root:
		settings_root.queue_free()
		settings_root = null
	state = settings_prev
	settings_confirm = false
	hub_dirty = true


func settings_input(k: int) -> void:
	if settings_confirm:
		if k == KEY_ENTER or k == KEY_Y or k == KEY_SPACE:
			save_and_quit()
		elif k == KEY_ESCAPE or k == KEY_N or k == KEY_BACKSPACE:
			settings_confirm = false
			build_settings()
		return
	match k:
		KEY_ESCAPE:
			close_settings()
			return
		KEY_UP, KEY_W:
			settings_sel = (settings_sel + 6) % 7
		KEY_DOWN, KEY_S:
			settings_sel = (settings_sel + 1) % 7
		KEY_LEFT, KEY_A:
			if settings_sel == 4:
				settings_toggle_throw()
			settings_nudge(-0.05)
		KEY_RIGHT, KEY_D:
			if settings_sel == 4:
				settings_toggle_throw()
			settings_nudge(0.05)
		KEY_M:
			settings_toggle_mute()
		KEY_ENTER, KEY_SPACE:
			settings_activate(settings_sel)
			return
	build_settings()


func settings_nudge(d: float) -> void:
	var keys := ["master", "music", "sfx"]
	if settings_sel < 3:
		var key: String = keys[settings_sel]
		vol[key] = clampf(snappedf(float(vol[key]) + d, 0.05), 0.0, 1.0)
		apply_volumes()
		if key != "music":
			play_sfx("chime", 0.0, -8.0)


func settings_toggle_throw() -> void:
	throw_pick = not throw_pick
	if state == "settings" and settings_prev in ["pre_snap", "after_play"]:
		set_controls(field_controls())


func settings_toggle_mute() -> void:
	muted = not muted
	apply_volumes()


func settings_activate(i: int) -> void:
	match i:
		3:
			settings_toggle_mute()
			build_settings()
		4:
			settings_toggle_throw()
			build_settings()
		5:
			close_settings()
		6:
			settings_confirm = true
			build_settings()
		_:
			pass


## Mouse: click buttons, click or drag along a slider.
func settings_mouse(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	var mm := event as InputEventMouseMotion
	if mb and mb.button_index == MOUSE_BUTTON_LEFT:
		if not mb.pressed:
			if settings_drag >= 0:
				settings_drag = -1
				play_sfx("chime", 0.0, -8.0)
			return
		for h in settings_hits:
			var r: Rect2 = h[0]
			if r.has_point(mb.position):
				get_viewport().set_input_as_handled()
				var kind := String(h[1])
				var idx := int(h[2])
				match kind:
					"slider":
						settings_sel = idx
						settings_drag = idx
						settings_set_from_mouse(idx, r, mb.position.x)
					"button":
						settings_sel = idx
						settings_activate(idx)
					"yes":
						save_and_quit()
					"no":
						settings_confirm = false
						build_settings()
				return
	elif mm and settings_drag >= 0:
		for h in settings_hits:
			if String(h[1]) == "slider" and int(h[2]) == settings_drag:
				settings_set_from_mouse(settings_drag, h[0], mm.position.x)
				get_viewport().set_input_as_handled()
				return


func settings_set_from_mouse(idx: int, r: Rect2, x: float) -> void:
	var key: String = ["master", "music", "sfx"][idx]
	vol[key] = clampf(snappedf((x - r.position.x) / r.size.x, 0.01), 0.0, 1.0)
	apply_volumes()
	build_settings()


func build_settings() -> void:
	if settings_root:
		settings_root.queue_free()
	settings_hits = []
	var vp := get_viewport().get_visible_rect().size
	settings_root = Control.new()
	settings_root.size = vp
	settings_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(settings_root)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.88)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_root.add_child(dim)
	var W := 640.0
	var H := 540.0
	var sc := minf(1.0, minf((vp.x - 24.0) / W, (vp.y - 16.0) / H))
	var page := Panel.new()
	page.add_theme_stylebox_override("panel", flat_box(Color(0.04, 0.05, 0.09, 0.98), Color(0.3, 0.32, 0.42), 1, 12, 0))
	page.size = Vector2(W, H)
	page.scale = Vector2(sc, sc)
	var origin := (vp - Vector2(W, H) * sc) * 0.5
	page.position = origin
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_root.add_child(page)
	settings_page = page
	var to_screen := func(r: Rect2) -> Rect2:
		return Rect2(origin + r.position * sc, r.size * sc)
	var band := slant(Color(0.62, 0.07, 0.09), Color(0.3, 0.03, 0.05), Vector2(W * 0.6, 54), false, 18.0, GOLD, 0.0)
	page.add_child(band)
	bs_label(page, "SETTINGS", 32, Color.WHITE, Vector2(24, 8), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 6)
	var rows := [["MASTER VOLUME", "master"], ["MUSIC", "music"], ["SOUND EFFECTS", "sfx"]]
	var y := 84.0
	for i in 3:
		var hot := settings_sel == i and not settings_confirm
		var key := String(rows[i][1])
		var v: float = vol[key]
		var lab := bs_label(page, String(rows[i][0]), 18, GOLD_TXT if hot else Color(0.8, 0.83, 0.9), Vector2(32, y), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 3)
		lab.modulate.a = 1.0
		bs_label(page, "%d%%" % int(round(v * 100.0)), 18, Color.WHITE, Vector2(W - 112, y), 80.0, HORIZONTAL_ALIGNMENT_RIGHT, head_font, 3)
		var tr_rect := Rect2(32, y + 34, W - 64, 12)
		var track := ColorRect.new()
		track.color = Color(1, 1, 1, 0.1)
		track.position = tr_rect.position
		track.size = tr_rect.size
		page.add_child(track)
		var fill := ColorRect.new()
		fill.color = Color(0.85, 0.2, 0.22) if hot else Color(0.55, 0.15, 0.18)
		fill.position = tr_rect.position
		fill.size = Vector2(tr_rect.size.x * v, tr_rect.size.y)
		page.add_child(fill)
		var knob := Panel.new()
		knob.add_theme_stylebox_override("panel", flat_box(Color.WHITE if hot else Color(0.8, 0.82, 0.88), GOLD if hot else Color(0.3, 0.3, 0.4), 2, 11, 0))
		knob.size = Vector2(22, 22)
		knob.position = Vector2(tr_rect.position.x + tr_rect.size.x * v - 11, tr_rect.position.y - 5)
		knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(knob)
		settings_hits.append([to_screen.call(Rect2(tr_rect.position - Vector2(10, 14), tr_rect.size + Vector2(20, 28))), "slider", i])
		y += 76
	# Mute toggle
	var mute_r := Rect2(32, y + 4, 260, 44)
	settings_button(page, mute_r, ("SOUND: MUTED" if muted else "SOUND: ON") + "   (M)", settings_sel == 3 and not settings_confirm, Color(0.55, 0.12, 0.14) if muted else Color(0.12, 0.3, 0.2))
	settings_hits.append([to_screen.call(mute_r), "button", 3])
	y += 62
	# QB throwing: PAUSE (pick your pass) or ACTIVE (live tap / hold)
	var thr_r := Rect2(32, y, W - 64, 44)
	settings_button(page, thr_r, "QB THROWING:  " + ("PAUSE  (pick pass + aim)" if throw_pick else "ACTIVE  (tap = lob, hold = bullet)"),
		settings_sel == 4 and not settings_confirm, Color(0.12, 0.22, 0.38) if throw_pick else Color(0.3, 0.2, 0.08))
	settings_hits.append([to_screen.call(thr_r), "button", 4])
	y += 70
	var back_r := Rect2(32, y, 260, 48)
	settings_button(page, back_r, "BACK   (Esc)", settings_sel == 5 and not settings_confirm, Color(0.1, 0.16, 0.3))
	settings_hits.append([to_screen.call(back_r), "button", 5])
	var exit_r := Rect2(W - 32 - 260, y, 260, 48)
	settings_button(page, exit_r, "SAVE & EXIT GAME", settings_sel == 6 and not settings_confirm, Color(0.5, 0.08, 0.1))
	settings_hits.append([to_screen.call(exit_r), "button", 6])
	bs_label(page, "↑↓ choose   ←→ adjust   Enter select   or use the mouse", 13, Color(0.55, 0.6, 0.72), Vector2(0, H - 30), W, HORIZONTAL_ALIGNMENT_CENTER, italic_font, 2)
	if settings_confirm:
		settings_hits = []
		var cover := ColorRect.new()
		cover.color = Color(0, 0, 0, 0.72)
		cover.size = Vector2(W, H)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(cover)
		var msg := "Exit Gridiron Legends?"
		var sub := "Your career will be saved first."
		if exhibition or settings_prev == "menu":
			sub = "Nothing to save."
		elif settings_prev in ["pre_snap", "play", "after_play", "sim_recap"]:
			sub = "Your career is saved, but this game in progress won't count."
		bs_label(page, msg, 28, Color.WHITE, Vector2(0, 150), W, HORIZONTAL_ALIGNMENT_CENTER, head_font, 6)
		bs_label(page, sub, 16, Color(0.78, 0.82, 0.9), Vector2(0, 196), W, HORIZONTAL_ALIGNMENT_CENTER, null, 3)
		var yes_r := Rect2(W * 0.5 - 230, 250, 210, 50)
		var no_r := Rect2(W * 0.5 + 20, 250, 210, 50)
		settings_button(page, yes_r, "YES, EXIT  (Enter)", true, Color(0.55, 0.08, 0.1))
		settings_button(page, no_r, "CANCEL  (Esc)", false, Color(0.1, 0.16, 0.3))
		settings_hits.append([to_screen.call(yes_r), "yes", 0])
		settings_hits.append([to_screen.call(no_r), "no", 0])


func settings_button(page: Control, r: Rect2, txt: String, hot: bool, col: Color) -> void:
	var b := slant(col.lightened(0.15) if hot else col, col.darkened(0.4), r.size, false, 8.0, Color.WHITE if hot else col.lightened(0.3), 2.0 if hot else 1.0)
	b.position = r.position
	if hot:
		b.glow = 1.0
	page.add_child(b)
	bs_label(b, txt, 16, Color.WHITE, Vector2(0, r.size.y * 0.5 - 12), r.size.x, HORIZONTAL_ALIGNMENT_CENTER, head_font, 3)


## Save (if there's a career to save) and close the game cleanly.
func save_and_quit() -> void:
	save_settings()
	var real_state := settings_prev if state == "settings" else state
	var keep := state
	state = real_state
	if real_state not in ["menu", "career_over", "name_entry", "cutscene"] and not exhibition:
		save_game()
	state = keep
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_and_quit()


# ================================================================== KI BLAST (running backs, key 4)
# Tap 4: Josh thrusts his palms out and fires a crackling golden energy ball (2s cooldown).
# It flies at the nearest defender in front of him and explodes, blasting him off his feet.
# KI skill path: range/size, splash, speed + homing, volleys, piercing, a golden speed aura,
# and the SPIRIT CANNON capstone: hold 4 to charge, release for a giant beam (once per drive).

const KI_GOLD := Color(1.0, 0.82, 0.25)
const KI_CORE := Color(1.0, 0.98, 0.85)
const KI_BLUE := Color(0.45, 0.75, 1.0)

var ki_shots: Array = []      # live energy balls
var ki_fx: Array = []         # short-lived visual pieces {n, kind, t, life, ...}
var ki_queue: Array = []      # volley shots still to fire: {t, ang}
var ki_aura_t := 0.0
var ki_aura: Node3D
var ki_charging := false
var ki_charge_t := 0.0
var ki_charge_node: Node3D
var ki_beam_used := false
var ki_beam: Dictionary = {}


func ki_mat(c: Color, a: float) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.albedo_color = Color(c.r, c.g, c.b, a)
	return mt


func ki_sphere(r: float, c: Color, a: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 10
	mi.mesh = sm
	mi.material_override = ki_mat(c, a)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func ki_range() -> float:
	return 5.0 + 1.0 * rank("ki_control")


func ki_size() -> float:
	return 1.0 + 0.12 * rank("ki_control")


## Heat-seeking: every blast locks onto the CLOSEST defender (any direction) and chases him.
## With nobody in range it flies where you're steering (or straight downfield).
func ki_closest(from: Vector2, max_d: float, skip: Dictionary) -> int:
	var best := -1
	var best_d := max_d
	for i in defenders.size():
		if skip.has(i):
			continue
		var dist := ((defenders[i] as Dictionary)["pos"] as Vector2).distance_to(from)
		if dist < best_d:
			best_d = dist
			best = i
	return best


func ki_aim() -> Vector2:
	var t := ki_closest(pos, ki_range() + 2.0, {})
	if t >= 0:
		var to: Vector2 = ((defenders[t] as Dictionary)["pos"] as Vector2) - pos
		if to.length() > 0.05:
			return to.normalized()
	var dir := read_move_input()
	if dir.length() < 0.2:
		dir = vel.normalized() if vel.length() > 0.5 else Vector2(1, 0)
	return dir.normalized()


func hand_point(dir: Vector2) -> Vector3:
	return Vector3(pos.x + dir.x * 0.55, 1.05, pos.y + dir.y * 0.55)


## Tap: fire (a volley if you've learned it). The cast itself: palms flash, aura flares.
func cast_ki() -> void:
	var dir := ki_aim()
	var n := 1 + rank("ki_volley")
	ki_cast_fx(dir, 1.0)
	ki_fire_shot(dir)
	for i in range(1, n):
		ki_queue.append({"t": 0.11 * i, "ang": (0.16 if i % 2 == 1 else -0.16) * ceil(i / 2.0)})
	if rank("super_aura") > 0:
		ki_aura_t = 1.5
		ki_build_aura()


func ki_cast_fx(dir: Vector2, power: float) -> void:
	var hp := hand_point(dir)
	# palm flash
	var fl := ki_sphere(0.35 * power, KI_CORE, 0.95)
	fl.position = hp
	add_child(fl)
	ki_fx.append({"n": fl, "kind": "flash", "t": 0.0, "life": 0.18, "grow": 2.4 * power})
	# light pop
	var lt := OmniLight3D.new()
	lt.light_color = KI_GOLD
	lt.light_energy = 6.0 * power
	lt.omni_range = 5.0
	lt.position = hp
	add_child(lt)
	ki_fx.append({"n": lt, "kind": "light", "t": 0.0, "life": 0.25, "e": 6.0 * power})
	# streaks bursting out of the hands
	var bm := BoxMesh.new()
	bm.size = Vector3(0.04, 0.04, 0.5)
	for i in 10:
		var a := randf() * TAU
		var v := Vector3(dir.x * 4.0 + cos(a) * 3.0, randf_range(-1.0, 3.0), dir.y * 4.0 + sin(a) * 3.0)
		spawn_fx(bm, fx_mat(KI_GOLD, true), hp, v, 0.25, 0.0, 0.0, 0.0)
	ki_aura_t = maxf(ki_aura_t, 0.45)
	ki_build_aura()
	play_sfx("ki", 0.06, -2.0)
	cam_shake = maxf(cam_shake, 0.12 * power)
	flash_rect.color = Color(1.0, 0.95, 0.7, 0.12 * power)


## One energy ball: white-hot core, gold shell, flickering halo, a spinning crackle ring,
## its own light, and a comet tail of fading embers.
func ki_fire_shot(dir: Vector2) -> void:
	var sz := ki_size()
	var root := Node3D.new()
	root.position = hand_point(dir)
	add_child(root)
	var core := ki_sphere(0.17 * sz, KI_CORE, 1.0)
	root.add_child(core)
	var shell := ki_sphere(0.33 * sz, KI_GOLD, 0.65)
	root.add_child(shell)
	var halo := ki_sphere(0.6 * sz, Color(1.0, 0.6, 0.15), 0.22)
	root.add_child(halo)
	var ring := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.42 * sz
	tor.outer_radius = 0.47 * sz
	tor.rings = 24
	tor.ring_segments = 6
	ring.mesh = tor
	ring.material_override = ki_mat(KI_CORE, 0.8)
	root.add_child(ring)
	var ring2 := MeshInstance3D.new()
	ring2.mesh = tor
	ring2.material_override = ki_mat(KI_BLUE, 0.6)
	ring2.rotation = Vector3(PI * 0.5, 0, 0)
	root.add_child(ring2)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.8, 0.35)
	lt.light_energy = 3.5
	lt.omni_range = 4.5
	root.add_child(lt)
	var spd := 15.0 * (1.0 + 0.15 * rank("ki_focus"))
	ki_shots.append({"root": root, "shell": shell, "halo": halo, "ring": ring, "ring2": ring2, "light": lt,
		"pos": pos + dir * 0.55, "dir": dir, "spd": spd, "dist": 0.0, "t": 0.0, "hits": {}, "pierce": rank("ki_pierce"), "sz": sz,
		"target": ki_volley_target()})


## Volleys spread out: each new blast takes the closest defender no other blast is chasing.
func ki_volley_target() -> int:
	var taken := {}
	for s in ki_shots:
		taken[int((s as Dictionary).get("target", -1))] = true
	var t := ki_closest(pos, ki_range() + 2.0, taken)
	return t if t >= 0 else ki_closest(pos, ki_range() + 2.0, {})


func update_ki(delta: float) -> void:
	# charging the Spirit Cannon
	if ki_charging:
		ki_charge_process()
	# volley follow-ups
	for i in range(ki_queue.size() - 1, -1, -1):
		var qd: Dictionary = ki_queue[i]
		qd["t"] = float(qd["t"]) - delta
		if float(qd["t"]) <= 0.0:
			ki_queue.remove_at(i)
			if state == "play":
				var base := ki_aim()
				ki_fire_shot(base.rotated(float(qd["ang"])))
				ki_cast_fx(base, 0.6)
	# shots in flight
	for i in range(ki_shots.size() - 1, -1, -1):
		var s: Dictionary = ki_shots[i]
		var root: Node3D = s["root"]
		if not is_instance_valid(root):
			ki_shots.remove_at(i)
			continue
		s["t"] = float(s["t"]) + delta
		var dir: Vector2 = s["dir"]
		# Heat-seeking: chase the locked target; if he's already been hit, lock onto the
		# next closest defender. Ki Focus makes it turn even harder.
		var tg := int(s.get("target", -1))
		if tg < 0 or tg >= defenders.size() or (s["hits"] as Dictionary).has(tg):
			tg = ki_closest(s["pos"], 9.0, s["hits"])
			s["target"] = tg
		if tg >= 0:
			var to: Vector2 = ((defenders[tg] as Dictionary)["pos"] as Vector2) - (s["pos"] as Vector2)
			if to.length() > 0.05:
				var hk := 3.5 + 2.0 * rank("ki_focus")   # it can still miss a defender who cuts hard
				dir = dir.slerp(to.normalized(), clampf(hk * delta, 0.0, 1.0)).normalized()
				s["dir"] = dir
		var step := float(s["spd"]) * delta
		s["pos"] = (s["pos"] as Vector2) + dir * step
		s["dist"] = float(s["dist"]) + step
		var p: Vector2 = s["pos"]
		root.position = Vector3(p.x, 1.0 + 0.05 * sin(float(s["t"]) * 30.0), p.y)
		# pulsing, flickering, spinning
		var tt := float(s["t"])
		var sz := float(s["sz"])
		(s["shell"] as Node3D).scale = Vector3.ONE * (1.0 + 0.15 * sin(tt * 40.0))
		(s["halo"] as Node3D).scale = Vector3.ONE * (1.0 + 0.3 * sin(tt * 23.0) + randf_range(-0.08, 0.08))
		(s["ring"] as Node3D).rotation = Vector3(tt * 9.0, tt * 13.0, 0)
		(s["ring2"] as Node3D).rotation = Vector3(PI * 0.5 + tt * 7.0, 0, tt * 11.0)
		(s["light"] as OmniLight3D).light_energy = 3.0 + randf() * 1.5
		# comet tail
		var em := ki_sphere(0.26 * sz, KI_GOLD if randf() < 0.7 else Color(1.0, 0.55, 0.15), 0.55)
		em.position = root.position + Vector3(randf_range(-0.06, 0.06), randf_range(-0.06, 0.06), randf_range(-0.06, 0.06))
		add_child(em)
		ki_fx.append({"n": em, "kind": "ember", "t": 0.0, "life": 0.22})
		# hits
		var hit_any := false
		for di in defenders.size():
			var d: Dictionary = defenders[di]
			if (s["hits"] as Dictionary).has(di):
				continue
			if (d["pos"] as Vector2).distance_to(p) < 0.75 * sz:
				(s["hits"] as Dictionary)[di] = true
				ki_explode(p, dir, sz, 1.0)
				ki_knock(d, dir, 1.0)
				hit_any = true
				if (s["hits"] as Dictionary).size() > int(s["pierce"]):
					s["dist"] = 999.0
				break
		if float(s["dist"]) >= ki_range() + 1.5:   # a little extra so it can curve to its target
			if not hit_any and float(s["dist"]) < 900.0:
				ki_explode(p, dir, sz * 0.6, 0.5)   # fizzles out in a small pop
			root.queue_free()
			ki_shots.remove_at(i)
	# aura
	ki_aura_t = maxf(ki_aura_t - delta, 0.0)
	ki_update_aura()
	# visual pieces
	for i in range(ki_fx.size() - 1, -1, -1):
		var e: Dictionary = ki_fx[i]
		var n: Node3D = e["n"]
		if not is_instance_valid(n):
			ki_fx.remove_at(i)
			continue
		e["t"] = float(e["t"]) + delta
		var k := float(e["t"]) / float(e["life"])
		if k >= 1.0:
			n.queue_free()
			ki_fx.remove_at(i)
			continue
		match String(e["kind"]):
			"flash":
				n.scale = Vector3.ONE * (1.0 + float(e["grow"]) * k)
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 0.95 * (1.0 - k)
			"light":
				(n as OmniLight3D).light_energy = float(e["e"]) * (1.0 - k)
			"ember":
				n.scale = Vector3.ONE * (1.0 - k)
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 0.55 * (1.0 - k)
			"boom":
				var g := float(e["grow"])
				n.scale = Vector3.ONE * (0.3 + g * (1.0 - pow(1.0 - k, 3.0)))
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = float(e["a"]) * (1.0 - k)
			"ring":
				var g2 := float(e["grow"])
				var rr := 0.2 + g2 * (1.0 - pow(1.0 - k, 2.0))
				n.scale = Vector3(rr, 1.0, rr)
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 0.9 * (1.0 - k)
			"beam":
				ki_beam_visual(e, k)


## Explosion: white flash, gold fireball, blue shock ring on the ground, sparks, dust, light.
func ki_explode(p: Vector2, dir: Vector2, sz: float, power: float) -> void:
	var c3 := Vector3(p.x, 1.0, p.y)
	var a := ki_sphere(0.5 * sz, KI_CORE, 1.0)
	a.position = c3
	add_child(a)
	ki_fx.append({"n": a, "kind": "boom", "t": 0.0, "life": 0.22, "grow": 2.2 * sz * power, "a": 1.0})
	var b := ki_sphere(0.6 * sz, KI_GOLD, 0.8)
	b.position = c3
	add_child(b)
	ki_fx.append({"n": b, "kind": "boom", "t": 0.0, "life": 0.45, "grow": 3.2 * sz * power, "a": 0.8})
	var c := ki_sphere(0.7 * sz, Color(1.0, 0.45, 0.1), 0.35)
	c.position = c3
	add_child(c)
	ki_fx.append({"n": c, "kind": "boom", "t": 0.0, "life": 0.6, "grow": 4.0 * sz * power, "a": 0.35})
	var rg := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.85
	tor.outer_radius = 1.0
	tor.rings = 40
	tor.ring_segments = 6
	rg.mesh = tor
	rg.material_override = ki_mat(KI_BLUE.lerp(Color.WHITE, 0.3), 0.9)
	rg.position = Vector3(p.x, 0.15, p.y)
	add_child(rg)
	ki_fx.append({"n": rg, "kind": "ring", "t": 0.0, "life": 0.45, "grow": (2.2 + 0.6 * rank("ki_power")) * power})
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.75, 0.3)
	lt.light_energy = 10.0 * power
	lt.omni_range = 7.0
	lt.position = c3
	add_child(lt)
	ki_fx.append({"n": lt, "kind": "light", "t": 0.0, "life": 0.4, "e": 10.0 * power})
	var bm := BoxMesh.new()
	bm.size = Vector3(0.05, 0.05, 0.35)
	for i in int(18 * power):
		var an := randf() * TAU
		var v := Vector3(cos(an) * randf_range(3.0, 8.0) + dir.x * 3.0, randf_range(1.0, 7.0), sin(an) * randf_range(3.0, 8.0) + dir.y * 3.0)
		spawn_fx(bm, fx_mat(KI_GOLD if randf() < 0.6 else KI_CORE, true), c3, v, randf_range(0.3, 0.6), 9.0, 0.0, 0.0)
	dust(p, int(10 * power), 1.4, 0.2)
	play_sfx("ki_boom", 0.08, -3.0 + 3.0 * power)
	cam_shake = maxf(cam_shake, 0.25 * power)
	if power >= 1.0:
		impact(0.04)


## Blow a defender off his feet (and, with Ki Power, everyone around him).
func ki_knock(d: Dictionary, dir: Vector2, power: float) -> void:
	var down := 0.55 + 0.15 * rank("ki_power")   # a stagger, not a long knockdown
	var victims: Array = [d]
	var splash := 0.4 * rank("ki_power")
	if splash > 0.0:
		for o in defenders:
			if o != d and (o["pos"] as Vector2).distance_to(d["pos"]) < splash + 0.5:
				victims.append(o)
	for v in victims:
		var away: Vector2 = ((v["pos"] as Vector2) - pos).normalized()
		v["blocked"] = 0.0
		v["stun"] = maxf(float(v["stun"]), down * power)
		v["kb"] = (dir * 0.7 + away * 0.3).normalized() * 5.0 * power
		if power > 1.0 or rank("ki_power") >= 3:
			v["air_v"] = 4.0 * power   # only big hits launch him off his feet
			v["air_h"] = 0.01
	ult_add(2.0)
	crowd_hype = minf(crowd_hype + 0.15, 1.0)
	if victims.size() > 1:
		popup(d["pos"], "KI BLAST x%d!" % victims.size(), KI_GOLD)


# ---- golden aura: three flickering flame cones wrapped around Josh
func ki_build_aura() -> void:
	if ki_aura and is_instance_valid(ki_aura):
		return
	ki_aura = Node3D.new()
	add_child(ki_aura)
	for i in 3:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.04
		cm.bottom_radius = 0.55 - 0.1 * i
		cm.height = 2.5 - 0.3 * i
		cm.radial_segments = 16
		cm.cap_top = false
		cm.cap_bottom = false
		mi.mesh = cm
		mi.material_override = ki_mat([KI_GOLD, Color(1.0, 0.95, 0.6), Color(1.0, 0.6, 0.15)][i], 0.0)
		mi.position = Vector3(0, cm.height * 0.5, 0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ki_aura.add_child(mi)


func ki_update_aura() -> void:
	if ki_aura == null or not is_instance_valid(ki_aura):
		return
	var on := ki_aura_t > 0.0 or ki_charging
	if not on:
		ki_aura.queue_free()
		ki_aura = null
		return
	ki_aura.position = Vector3(pos.x, 0.0, pos.y)
	var strength := 1.0 if ki_charging else clampf(ki_aura_t / 0.45, 0.0, 1.0)
	if ki_charging:
		strength = 0.6 + 0.6 * clampf(ki_charge_t / 1.0, 0.0, 1.0)
	var tnow := float(Time.get_ticks_msec()) / 1000.0
	for i in ki_aura.get_child_count():
		var mi := ki_aura.get_child(i) as MeshInstance3D
		var fl := 1.0 + 0.18 * sin(tnow * (31.0 + i * 7.0)) + randf_range(-0.08, 0.08)
		mi.scale = Vector3(fl * strength, (0.85 + 0.3 * randf()) * strength, fl * strength)
		mi.rotation.y = tnow * (3.0 + i)
		(mi.material_override as StandardMaterial3D).albedo_color.a = [0.35, 0.25, 0.22][i] * minf(strength, 1.0)
	if randf() < 0.5:
		var bm := BoxMesh.new()
		bm.size = Vector3(0.04, 0.3, 0.04)
		var a := randf() * TAU
		spawn_fx(bm, fx_mat(KI_GOLD, true), Vector3(pos.x + cos(a) * 0.4, randf_range(0.1, 0.8), pos.y + sin(a) * 0.4),
			Vector3(0, randf_range(3.0, 6.0), 0), 0.35, 0.0, 0.0, 0.0)


# ---- SPIRIT CANNON: HOLD 4. The game PAUSES while you charge; steer the aim with WASD /
# arrows (a glowing path shows the beam's lane and who's in it). Release 4 to fire.
# A quick tap (under 0.35s) just fires a normal Ki Blast.
const KI_BEAM_LEN := 24.0
const KI_BEAM_W := 1.3
var ki_aim_dir := Vector2(1, 0)
var ki_charge_ms := 0
var ki_aim_root: Node3D
var ki_aim_ui: Control


func ki_key_held() -> bool:
	return Input.is_physical_key_pressed(KEY_4) or Input.is_physical_key_pressed(KEY_KP_4)


func ki_start_charge() -> void:
	ki_charging = true
	ki_charge_t = 0.0
	ki_charge_ms = Time.get_ticks_msec()
	ki_aim_dir = ki_aim()
	# full pause (same guard as the ultimate, so nothing else unpauses it)
	Engine.time_scale = 0.0
	ult_freeze = true
	var safety := func() -> void:
		if ki_charging:
			ki_end_charge(false)
	get_tree().create_timer(6.0, true, false, true).timeout.connect(safety)
	ki_build_aura()
	ki_charge_node = Node3D.new()
	add_child(ki_charge_node)
	ki_charge_node.add_child(ki_sphere(0.2, KI_CORE, 1.0))
	ki_charge_node.add_child(ki_sphere(0.36, KI_BLUE, 0.6))
	ki_charge_node.add_child(ki_sphere(0.6, Color(0.6, 0.85, 1.0), 0.25))
	var lt := OmniLight3D.new()
	lt.light_color = KI_BLUE
	lt.light_energy = 3.0
	lt.omni_range = 5.0
	ki_charge_node.add_child(lt)
	play_sfx("ki_charge", 0.0, -2.0)


func ki_charge_process() -> void:
	ki_charge_t = float(Time.get_ticks_msec() - ki_charge_ms) / 1000.0
	var k := clampf(ki_charge_t / 1.0, 0.0, 1.0)
	# Aim: steer with WASD / arrows while paused
	var inp := read_move_input()
	if inp.length() > 0.2:
		ki_aim_dir = ki_aim_dir.slerp(inp.normalized(), 0.18).normalized()
	if ki_charge_t > 0.35:
		ki_show_aim(k)
	if ki_charge_node and is_instance_valid(ki_charge_node):
		ki_charge_node.position = hand_point(ki_aim_dir) + Vector3(0, 0.1, 0)
		var sc := 0.4 + 1.6 * k
		var tn := float(Time.get_ticks_msec()) / 1000.0
		for i in ki_charge_node.get_child_count():
			var c := ki_charge_node.get_child(i)
			if c is MeshInstance3D:
				(c as Node3D).scale = Vector3.ONE * sc * (1.0 + 0.15 * sin(tn * (40.0 + i * 9.0)))
	if not ki_key_held() or state != "play":
		ki_end_charge(state == "play")


func ki_end_charge(fire: bool) -> void:
	if not ki_charging:
		return
	ki_charging = false
	ult_freeze = false
	Engine.time_scale = 1.0
	if ki_charge_node and is_instance_valid(ki_charge_node):
		ki_charge_node.queue_free()
	ki_charge_node = null
	ki_hide_aim()
	ab_cd["ki"] = ABILITY_CD["ki"]
	if not fire:
		return
	if ki_charge_t >= 0.35:
		fire_spirit_cannon(ki_aim_dir)
	else:
		cast_ki()


## The aiming path: a glowing lane on the turf, a bright center line, an arrow head,
## defenders in the lane light up, and an on-screen prompt.
func ki_show_aim(k: float) -> void:
	if ki_aim_root == null or not is_instance_valid(ki_aim_root):
		ki_aim_root = Node3D.new()
		add_child(ki_aim_root)
		var lane := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(KI_BEAM_LEN, 0.02, KI_BEAM_W * 2.0)
		lane.mesh = bm
		lane.material_override = ki_mat(KI_BLUE, 0.22)
		lane.position = Vector3(KI_BEAM_LEN * 0.5, 0.05, 0)
		lane.name = "lane"
		ki_aim_root.add_child(lane)
		var line := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(KI_BEAM_LEN, 0.03, 0.12)
		line.mesh = lm
		line.material_override = ki_mat(KI_CORE, 0.85)
		line.position = Vector3(KI_BEAM_LEN * 0.5, 0.07, 0)
		ki_aim_root.add_child(line)
		var head := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(1.2, 1.4, 0.04)
		head.mesh = pm
		head.material_override = ki_mat(KI_CORE, 0.9)
		head.rotation = Vector3(-PI * 0.5, 0, -PI * 0.5)
		head.position = Vector3(KI_BEAM_LEN + 0.5, 0.08, 0)
		ki_aim_root.add_child(head)
		ki_aim_ui = Control.new()
		ki_aim_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var vp := get_viewport().get_visible_rect().size
		ki_aim_ui.size = vp
		ui_layer.add_child(ki_aim_ui)
		for bar_y in [0.0, vp.y - vp.y * 0.08]:
			var bar := ColorRect.new()
			bar.color = Color(0, 0, 0, 0.85)
			bar.size = Vector2(vp.x, vp.y * 0.08)
			bar.position = Vector2(0, bar_y)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ki_aim_ui.add_child(bar)
		var t1 := ui_label("SPIRIT CANNON", 46, KI_BLUE.lerp(Color.WHITE, 0.4), italic_font, 10)
		t1.position = Vector2(vp.x * 0.5 - 200, vp.y * 0.1)
		t1.size = Vector2(400, 60)
		t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ki_aim_ui.add_child(t1)
		var t2 := ui_label("AIM:  WASD / ARROWS        FIRE:  RELEASE  4", 20, Color.WHITE, head_font, 5)
		t2.position = Vector2(vp.x * 0.5 - 300, vp.y * 0.1 + 58)
		t2.size = Vector2(600, 30)
		t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ki_aim_ui.add_child(t2)
	ki_aim_root.position = Vector3(pos.x + ki_aim_dir.x * 0.6, 0.0, pos.y + ki_aim_dir.y * 0.6)
	ki_aim_root.rotation.y = -atan2(ki_aim_dir.y, ki_aim_dir.x)
	var tn := float(Time.get_ticks_msec()) / 1000.0
	var lane_n := ki_aim_root.get_node_or_null("lane") as MeshInstance3D
	if lane_n:
		(lane_n.material_override as StandardMaterial3D).albedo_color.a = 0.15 + 0.12 * k + 0.05 * sin(tn * 8.0)
	# light up who's in the lane
	var start := pos + ki_aim_dir * 0.6
	for d in defenders:
		var rel: Vector2 = (d["pos"] as Vector2) - start
		var along := rel.dot(ki_aim_dir)
		var inside := along > -0.5 and along < KI_BEAM_LEN and absf(rel.cross(ki_aim_dir)) < KI_BEAM_W
		var fig: Dictionary = d["fig"]
		if fig.has("root"):
			(fig["root"] as Node3D).scale = Vector3.ONE * (1.08 if inside else 1.0)
		if inside and randf() < 0.35:
			var bm2 := BoxMesh.new()
			bm2.size = Vector3(0.05, 0.35, 0.05)
			var dp: Vector2 = d["pos"]
			spawn_fx(bm2, fx_mat(KI_BLUE, true), Vector3(dp.x + randf_range(-0.3, 0.3), 2.1, dp.y + randf_range(-0.3, 0.3)), Vector3.ZERO, 0.1, 0.0, 0.0, 0.0)


func ki_hide_aim() -> void:
	if ki_aim_root and is_instance_valid(ki_aim_root):
		ki_aim_root.queue_free()
	ki_aim_root = null
	if ki_aim_ui and is_instance_valid(ki_aim_ui):
		ki_aim_ui.queue_free()
	ki_aim_ui = null
	for d in defenders:
		var fig: Dictionary = d["fig"]
		if fig.has("root"):
			(fig["root"] as Node3D).scale = Vector3.ONE


func fire_spirit_cannon(dir: Vector2) -> void:
	ki_beam_used = true
	var length := KI_BEAM_LEN
	var start := pos + dir * 0.6
	var mid := start + dir * length * 0.5
	var root := Node3D.new()
	root.position = Vector3(mid.x, 1.0, mid.y)
	add_child(root)
	root.rotation.y = -atan2(dir.y, dir.x)
	var parts: Array = []
	for spec in [[0.22, KI_CORE, 1.0], [0.5, Color(0.55, 0.85, 1.0), 0.6], [0.95, KI_BLUE, 0.25], [1.45, Color(0.4, 0.6, 1.0), 0.1]]:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(spec[0])
		cm.bottom_radius = float(spec[0])
		cm.height = length
		cm.radial_segments = 20
		mi.mesh = cm
		mi.material_override = ki_mat(spec[1], float(spec[2]))
		mi.rotation.z = PI * 0.5   # lay the cylinder along +x, then the root turns it to dir
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		parts.append([mi, float(spec[2])])
	var lt := OmniLight3D.new()
	lt.light_color = KI_BLUE
	lt.light_energy = 12.0
	lt.omni_range = 12.0
	root.add_child(lt)
	ki_fx.append({"n": root, "kind": "beam", "t": 0.0, "life": 1.1, "parts": parts, "light": lt, "len": length})
	# muzzle blast at the hands
	ki_cast_fx(dir, 2.0)
	ki_explode(start, dir, 1.6, 1.2)
	# everyone in the lane gets blown away
	var hit := 0
	for d in defenders:
		var rel: Vector2 = (d["pos"] as Vector2) - start
		var along := rel.dot(dir)
		var side := absf(rel.cross(dir))
		if along > -0.5 and along < length and side < 1.3:
			d["blocked"] = 0.0
			d["stun"] = 1.6
			d["kb"] = (dir * 0.8 + Vector2(-dir.y, dir.x) * signf(rel.cross(dir)) * -0.6).normalized() * 15.0
			d["air_v"] = 9.0
			d["air_h"] = 0.01
			hit += 1
			ki_explode(d["pos"], dir, 1.0, 0.7)
	play_sfx("ki_beam", 0.0, 1.0)
	play_sfx("roar", 0.05, -8.0)
	anime_banner("SPIRIT CANNON!!", KI_BLUE.lerp(Color.WHITE, 0.3))
	flash_rect.color = Color(0.85, 0.95, 1.0, 0.7)
	cam_shake = 0.8
	speed_amt = 1.0
	crowd_hype = 1.0
	Engine.time_scale = 0.3
	slowmo_t = 0.5
	ult_add(10.0)
	if hit > 0:
		popup(pos + dir * 3.0, "x%d BLOWN AWAY!" % hit, KI_BLUE)


func ki_beam_visual(e: Dictionary, k: float) -> void:
	var root: Node3D = e["n"]
	# shoots out fast, holds, then thins away
	var grow := clampf(k / 0.12, 0.0, 1.0)
	var thin := 1.0 - clampf((k - 0.6) / 0.4, 0.0, 1.0)
	var length := float(e["len"])
	for pr in e["parts"]:
		var mi: MeshInstance3D = pr[0]
		var a0: float = pr[1]
		var wob := 1.0 + 0.12 * sin(k * 90.0 + a0 * 10.0)
		mi.scale = Vector3(maxf(thin * wob, 0.01), maxf(grow, 0.01), maxf(thin * wob, 0.01))
		mi.position.x = -length * 0.5 * (1.0 - grow)
		(mi.material_override as StandardMaterial3D).albedo_color.a = a0 * thin
	(e["light"] as OmniLight3D).light_energy = 12.0 * thin


# ================================================================== FIELD GENERAL (QB, key G)
# In the pocket, press G: the play FREEZES and the camera goes to a top-down chalkboard view.
# Pick a receiver (1-4 or click him), then click on the field to draw his new route (up to 4
# points), or use a quick route with the arrow keys. Enter (or G) = everyone runs it.
# Defenders covering a rerouted receiver bite for a moment: they didn't see the signal coming.
# No cooldown: use it on any pass play. FIELD GENERAL LAB (main menu [6]) is a practice sandbox.

const FG_COLS := [Color(1.0, 0.82, 0.25), Color(0.45, 0.75, 1.0), Color(0.5, 1.0, 0.55), Color(1.0, 0.5, 0.85)]
const FG_MAX_PTS := 4
const FG_PER_DRIVE := 1
var lab_mode := false
var fg_active := false
var fg_used := 0             # uses this drive
var fg_sel := 1              # receiver key being edited
var fg_new := {}             # receiver key -> Array[Vector2] new route (only receivers you changed)
var fg_saved := {}           # receiver key -> {"route", "wi"} to restore on cancel
var fg_root: Node3D
var fg_ui: Control
var fg_hint: Label
var fg_cam_t := 0.0
var fg_from_cam := Vector3.ZERO


func fg_uses_left() -> int:
	return 99   # no cooldown: use it every play


func fg_open() -> void:
	if fg_active or pass_state != "qb_pocket" or receivers.is_empty() or ult_freeze:
		return
	if fg_uses_left() <= 0:
		popup(pos, "Field General used this drive", Color(0.7, 0.75, 0.9))
		return
	fg_active = true
	fg_new = {}
	fg_saved = {}
	for r in receivers:
		fg_saved[int(r["key"])] = {"route": (r["route"] as Array).duplicate(), "wi": int(r["wi"]), "name": String(r.get("route_name", ""))}
	fg_sel = 1
	Engine.time_scale = 0.0
	ult_freeze = true          # nothing else unpauses while you draw
	fg_cam_t = 0.0
	fg_from_cam = cam.position
	play_sfx("whoosh", 0.0, -4.0)
	flash_rect.color = Color(0.6, 0.8, 1.0, 0.25)
	fg_build_ui()
	fg_redraw()
	fg_clutter(false)


func fg_close(run_it: bool) -> void:
	if not fg_active:
		return
	fg_active = false
	ult_freeze = false
	Engine.time_scale = 1.0
	if run_it and not fg_new.is_empty():
		if not lab_mode:
			fg_used += 1
		for r in receivers:
			var key := int(r["key"])
			if not fg_new.has(key):
				continue
			var pts: Array = fg_new[key]
			if pts.is_empty():
				continue
			r["route"] = pts.duplicate()
			r["wi"] = 0
			r["route_name"] = "audible"
			r.erase("chase")
			# His defender didn't see the signal: he bites for a beat (better leagues recover faster)
			for d in defenders:
				if d.has("cover") and is_same(d["cover"], r):
					d["stumble"] = lerpf(0.6, 0.2, cov_skill)
		popup(pos, "AUDIBLE!", Color(1.0, 0.85, 0.3), 3.3)
		play_sfx("chime", 0.05, -4.0)
		crowd_hype = minf(crowd_hype + 0.2, 1.0)
	elif not run_it:
		for r in receivers:
			var sv: Dictionary = fg_saved.get(int(r["key"]), {})
			if not sv.is_empty():
				r["route"] = sv["route"]
				r["wi"] = sv["wi"]
	fg_new = {}
	fg_clutter(true)
	if fg_root and is_instance_valid(fg_root):
		fg_root.queue_free()
	fg_root = null
	if fg_ui and is_instance_valid(fg_ui):
		fg_ui.queue_free()
	fg_ui = null


## Hide the HUD bits that cover the chalkboard (player card, ability bar, ult gauge).
func fg_clutter(show_it: bool) -> void:
	if hud_panel:
		hud_panel.visible = show_it
	if ab_root:
		ab_root.visible = show_it
	if ug_root:
		ug_root.visible = show_it


func fg_count(key: int) -> int:
	if not fg_new.has(key):
		return 0
	var a: Array = fg_new[key]
	return a.size()


func fg_receiver(key: int) -> Dictionary:
	return receiver_with_key(key)


func fg_points(key: int) -> Array:
	if not fg_new.has(key):
		fg_new[key] = []
	return fg_new[key]


func fg_add_point(p: Vector2) -> void:
	var r := fg_receiver(fg_sel)
	if r.is_empty():
		return
	p.y = clampf(p.y, 1.0, FIELD_W - 1.0)
	p.x = clampf(p.x, los - 6.0, los + 45.0)
	var pts := fg_points(fg_sel)
	if pts.size() >= FG_MAX_PTS:
		pts.remove_at(0)
	pts.append(p)
	play_sfx("catch", 0.0, -10.0)
	fg_redraw()


## Quick routes (arrow keys), drawn from where he stands. Screen-up is downfield.
func fg_quick(kind: String) -> void:
	var r := fg_receiver(fg_sel)
	if r.is_empty():
		return
	var s: Vector2 = r["pos"]
	var mid := FIELD_W * 0.5
	var inward := 1.0 if s.y < mid else -1.0
	var pts: Array = []
	match kind:
		"go":
			pts = [Vector2(s.x + 6.0, s.y), Vector2(s.x + 32.0, s.y + inward * 1.0)]
		"left":
			pts = [Vector2(s.x + 7.0, s.y), Vector2(s.x + 9.0, s.y - 10.0)]
		"right":
			pts = [Vector2(s.x + 7.0, s.y), Vector2(s.x + 9.0, s.y + 10.0)]
		"back":
			pts = [Vector2(s.x + 11.0, s.y), Vector2(s.x + 8.5, s.y + inward * 1.5)]
	for i in pts.size():
		var q: Vector2 = pts[i]
		pts[i] = Vector2(q.x, clampf(q.y, 1.0, FIELD_W - 1.0))
	fg_new[fg_sel] = pts
	play_sfx("catch", 0.0, -10.0)
	fg_redraw()


func fg_input(k: int) -> void:
	match k:
		KEY_1, KEY_2, KEY_3, KEY_4:
			if not fg_receiver(k - KEY_0).is_empty():
				fg_sel = k - KEY_0
				fg_redraw()
		KEY_UP, KEY_W:
			fg_quick("go")
		KEY_LEFT, KEY_A:
			fg_quick("left")
		KEY_RIGHT, KEY_D:
			fg_quick("right")
		KEY_DOWN, KEY_S:
			fg_quick("back")
		KEY_BACKSPACE:
			var pts := fg_points(fg_sel)
			if not pts.is_empty():
				pts.pop_back()
			if pts.is_empty():
				fg_new.erase(fg_sel)
			fg_redraw()
		KEY_C:
			fg_new.erase(fg_sel)
			fg_redraw()
		KEY_ENTER, KEY_SPACE, KEY_G:
			fg_close(true)
		KEY_ESCAPE:
			fg_close(false)


## Mouse: left-click a receiver to select him, or the turf to add a point to his route.
## Right-click undoes the last point.
func fg_mouse(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	get_viewport().set_input_as_handled()
	var hit := fg_ground(mb.position)
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		fg_input(KEY_BACKSPACE)
		return
	if mb.button_index != MOUSE_BUTTON_LEFT or hit == Vector2.INF:
		return
	for r in receivers:
		if (r["pos"] as Vector2).distance_to(hit) < 1.4:
			fg_sel = int(r["key"])
			fg_redraw()
			return
	fg_add_point(hit)


## Screen point -> spot on the field (ground plane).
func fg_ground(sp: Vector2) -> Vector2:
	var o := cam.project_ray_origin(sp)
	var d := cam.project_ray_normal(sp)
	if absf(d.y) < 0.001:
		return Vector2.INF
	var t := -o.y / d.y
	if t < 0.0:
		return Vector2.INF
	var p := o + d * t
	return Vector2(p.x, p.z)


## Chalkboard camera: high above the line, downfield = screen up.
func fg_camera() -> bool:
	if not fg_active:
		return false
	fg_cam_t = minf(fg_cam_t + 1.0 / 60.0 * 3.0, 1.0)
	var k := 1.0 - pow(1.0 - fg_cam_t, 3.0)
	var mid := FIELD_W * 0.5
	var center := Vector3(los + 9.0, 0.0, mid)
	var want := center + Vector3(-3.0, 40.0, 0.0)
	cam.position = fg_from_cam.lerp(want, k)
	cam_look = cam_look.lerp(center, k)
	cam.look_at(cam_look, Vector3(1, 0, 0))
	return true


func fg_mat(c: Color, a: float) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.no_depth_test = true
	mt.albedo_color = Color(c.r, c.g, c.b, a)
	mt.render_priority = 10
	return mt


func fg_segment(a: Vector2, b: Vector2, c: Color, alpha: float, w: float) -> void:
	var seg_len := a.distance_to(b)
	if seg_len < 0.05:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(seg_len, 0.02, w)
	mi.mesh = bm
	mi.material_override = fg_mat(c, alpha)
	var m := (a + b) * 0.5
	mi.position = Vector3(m.x, 0.12, m.y)
	mi.rotation.y = -atan2(b.y - a.y, b.x - a.x)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fg_root.add_child(mi)


func fg_dot(p: Vector2, c: Color, alpha: float, r: float) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = 0.02
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = fg_mat(c, alpha)
	mi.position = Vector3(p.x, 0.13, p.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fg_root.add_child(mi)


func fg_arrow(a: Vector2, b: Vector2, c: Color, alpha: float) -> void:
	var dir := (b - a).normalized()
	var side := Vector2(-dir.y, dir.x)
	fg_segment(b, b - dir * 1.1 + side * 0.7, c, alpha, 0.22)
	fg_segment(b, b - dir * 1.1 - side * 0.7, c, alpha, 0.22)


## Rebuild the chalkboard: every receiver's route (old = faint dashes, new = bright),
## his key number, the selected one ringed, and red marks on the defense with lines to their man.
func fg_redraw() -> void:
	if fg_root and is_instance_valid(fg_root):
		fg_root.queue_free()
	fg_root = Node3D.new()
	add_child(fg_root)
	for r in receivers:
		var key := int(r["key"])
		var c: Color = FG_COLS[clampi(key - 1, 0, 3)]
		var sel := key == fg_sel
		var start: Vector2 = r["pos"]
		# what he's running now (remaining part of his route)
		var old_pts: Array = []
		var sv: Dictionary = fg_saved.get(key, {})
		if not sv.is_empty():
			var rt: Array = sv["route"]
			for i in range(int(sv["wi"]), rt.size()):
				old_pts.append(rt[i])
		var changed := fg_count(key) > 0
		var prev := start
		for i in old_pts.size():
			var q: Vector2 = old_pts[i]
			# dashed
			var segs := int(ceil(prev.distance_to(q) / 1.2))
			for s in segs:
				if s % 2 == 0:
					var a := prev.lerp(q, float(s) / segs)
					var b := prev.lerp(q, minf(float(s + 1) / segs, 1.0))
					fg_segment(a, b, c, 0.18 if changed else 0.45, 0.14)
			prev = q
		if not changed and old_pts.size() > 0:
			fg_arrow(old_pts[old_pts.size() - 2] if old_pts.size() >= 2 else start, old_pts[old_pts.size() - 1], c, 0.45)
		if changed:
			var pts: Array = fg_new[key]
			var p0 := start
			for i in pts.size():
				var q2: Vector2 = pts[i]
				fg_segment(p0, q2, c, 0.95, 0.34 if sel else 0.26)
				fg_dot(q2, c, 0.95, 0.35)
				p0 = q2
			fg_arrow(pts[pts.size() - 2] if pts.size() >= 2 else start, pts[pts.size() - 1], c, 0.95)
		# his marker
		fg_dot(start, c, 0.35 if not sel else 0.6, 1.1 if sel else 0.8)
		var lab := Label3D.new()
		lab.text = str(key)
		lab.font = head_font
		lab.font_size = 160
		lab.pixel_size = 0.01
		lab.outline_size = 36
		lab.outline_modulate = Color(0.02, 0.02, 0.06)
		lab.modulate = c
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lab.no_depth_test = true
		lab.render_priority = 20
		lab.position = Vector3(start.x, 2.6, start.y)
		fg_root.add_child(lab)
	# defense: red marks + who's on whom
	for d in defenders:
		var dp: Vector2 = d["pos"]
		fg_dot(dp, Color(1.0, 0.2, 0.2), 0.75, 0.7)
		if d.has("cover"):
			var man: Dictionary = d["cover"]
			fg_segment(dp, man["pos"], Color(1.0, 0.3, 0.3), 0.45, 0.1)
	# line of scrimmage + first down
	fg_segment(Vector2(los, 0.5), Vector2(los, FIELD_W - 0.5), Color(0.5, 0.7, 1.0), 0.35, 0.12)
	var fd := los + float(cur.get("dist", FIRST_DOWN_YDS))
	fg_segment(Vector2(fd, 0.5), Vector2(fd, FIELD_W - 0.5), Color(1.0, 0.85, 0.2), 0.35, 0.12)
	fg_update_hint()


func fg_build_ui() -> void:
	if fg_ui and is_instance_valid(fg_ui):
		fg_ui.queue_free()
	var vp := get_viewport().get_visible_rect().size
	fg_ui = Control.new()
	fg_ui.size = vp
	fg_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(fg_ui)
	# chalkboard tint + frame
	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.06, 0.1, 0.25)
	tint.size = vp
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_ui.add_child(tint)
	var band := slant(Color(0.1, 0.25, 0.5), Color(0.03, 0.08, 0.2), Vector2(520, 70), false, 22.0, Color(0.5, 0.75, 1.0), 2.0)
	band.position = Vector2(vp.x * 0.5 - 260, 18)
	fg_ui.add_child(band)
	var t1 := ui_label("FIELD GENERAL", 40, Color.WHITE, italic_font, 8)
	t1.position = Vector2(0, 8)
	t1.size = Vector2(520, 54)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	band.add_child(t1)
	var bar := ColorRect.new()
	bar.color = Color(0, 0, 0, 0.75)
	bar.size = Vector2(vp.x, 92)
	bar.position = Vector2(0, vp.y - 92)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_ui.add_child(bar)
	fg_hint = ui_label("", 18, Color.WHITE, head_font, 4)
	fg_hint.position = Vector2(0, vp.y - 84)
	fg_hint.size = Vector2(vp.x, 80)
	fg_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fg_ui.add_child(fg_hint)


func fg_update_hint() -> void:
	if fg_hint == null or not is_instance_valid(fg_hint):
		return
	var r := fg_receiver(fg_sel)
	var who := "?"
	if not r.is_empty():
		var id := String(lineup.get(String(r["slot"]), ""))
		who = "%s  %s" % [String(r["slot"]), "Josh" if id == "you" else String(player_info(id)["name"]) if id != "" else ""]
	var n := fg_count(fg_sel)
	fg_hint.text = "EDITING [%d] %s   ·   %d/%d points\n1-4 / click: pick receiver   ·   Click the field: add a point   ·   Arrows: GO / break left / break right / comeback\nRight-click / Backspace: undo   ·   C: clear   ·   ENTER: RUN IT   ·   Esc: cancel%s" % [
		fg_sel, who, n, FG_MAX_PTS, ""]


# ---------------------------------------------------------------- FIELD GENERAL LAB (main menu [6])
# A QB sandbox: same pass play at your own 25, over and over, unlimited Field General, nothing saved.

func start_lab(maxed := false) -> void:
	exhibition = true          # never saves
	lab_mode = true
	start_career("QB")
	exhibition = true
	level = 10
	stats = {"arm": 6, "accuracy": 6, "mobility": 4, "vision": 6}
	if maxed:
		stats["arm"] = 999        # [7] MAXED QB: see what a monster arm feels like
		stats["accuracy"] = 999
	in_camp = false
	los_line.visible = true
	center.hide()
	atmosphere_off()
	set_town_lighting(false)
	figures_root.visible = true
	set_controls(field_controls() + "   Leave lab: Esc")
	set_music("theme", -14.0, 1.0)
	anime_banner("MAXED QB  ·  ARM 999  ·  ACCURACY 999" if maxed else "FIELD GENERAL LAB", Color(1.0, 0.75, 0.25) if maxed else Color(0.5, 0.8, 1.0))
	start_game()
	update_hud()


func lab_next_play() -> void:
	fg_used = 0
	moments[moment_idx] = drive_start_moment()
	setup_moment()


func end_lab() -> void:
	if fg_active:
		fg_close(false)
	lab_mode = false
	show_menu()   # Continue / Play Now reload your real career from disk


# ================================================================== BALL CONTROL (QB, Shift while the pass is in the air)
# Take over the football mid-flight and FLY it: A/D bank left/right, W speeds up, S slows down,
# hold SPACE to climb over the defenders' hands. Every receiver runs to get under it and
# every defender hunts it. Bring it within reach of one of your guys to complete the pass;
# a defender who gets to it picks it off or knocks it down. When the meter runs dry the ball
# falls, still catchable on the way down.

const BC_TIME := 3.0          # seconds of control
const BC_BLUE := Color(0.45, 0.8, 1.0)
var bc_pos := Vector2.ZERO
var bc_dir := Vector2(1, 0)
var bc_spd := 17.0
var bc_h := 2.2
var bc_t := 0.0               # control left
var bc_fall := false
var bc_ui: Control
var bc_bar: ColorRect
var bc_light: OmniLight3D
var bc_used := false          # once per game
var bc_mouse := false         # mouse steering kicked in (moved the mouse during Ball Control)
var bc_mouse_d := Vector2.ZERO  # mouse movement since last frame


func bc_start() -> void:
	if pass_state != "qb_air" or not ball_node.visible:
		return
	if bc_used and not lab_mode:
		popup(pos, "Ball Control: already used this game", Color(0.7, 0.75, 0.9))
		return
	bc_used = true   # once per game (unlimited in the Field General Lab)
	var b3 := ball_node.position
	bc_pos = Vector2(b3.x, b3.z)
	var to := ball_to - bc_pos
	bc_dir = to.normalized() if to.length() > 0.1 else Vector2(1, 0)
	bc_spd = 17.0
	bc_h = clampf(b3.y, 1.6, 3.2)
	bc_t = BC_TIME
	bc_fall = false
	bc_mouse = false
	bc_mouse_d = Vector2.ZERO
	pass_state = "ball_ctrl"
	target_ring.visible = false
	for r in receivers:
		r.erase("chase")
		var tf: Dictionary = r["fig"]
		tf.erase("force")
	Engine.time_scale = 0.75
	flash_rect.color = Color(0.7, 0.9, 1.0, 0.35)
	play_sfx("whoosh", 0.0, -2.0)
	play_sfx("ki_charge", 0.0, -10.0)
	anime_banner("BALL CONTROL!", BC_BLUE)
	bc_light = OmniLight3D.new()
	bc_light.light_color = BC_BLUE
	bc_light.light_energy = 3.0
	bc_light.omni_range = 4.0
	ball_node.add_child(bc_light)
	bc_build_ui()


func update_ball_ctrl(delta: float) -> void:
	bc_t -= delta
	# steering
	var b := cam.global_transform.basis
	var right := Vector2(b.x.x, b.x.z).normalized()
	var turn := 0.0
	if key_down(KEY_D, KEY_RIGHT):
		turn += 1.0
	if key_down(KEY_A, KEY_LEFT):
		turn -= 1.0
	if turn != 0.0 and not bc_fall:
		var want := (bc_dir + right * turn * 1.3).normalized()
		bc_dir = bc_dir.slerp(want, clampf(3.4 * delta, 0.0, 1.0)).normalized()
	elif bc_mouse and not bc_fall and absf(bc_mouse_d.x) > 0.0:
		# Mouse left/right turns the ball (like a flight stick)
		var k := clampf(bc_mouse_d.x * 0.006, -0.6, 0.6)
		bc_dir = (bc_dir + right * k).normalized()
	var mouse_dy := bc_mouse_d.y
	bc_mouse_d = Vector2.ZERO
	var want_spd := 17.0
	if key_down(KEY_W, KEY_UP):
		want_spd = 23.0
	elif key_down(KEY_S, KEY_DOWN) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		want_spd = 10.0
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		want_spd = 23.0
	bc_spd = move_toward(bc_spd, want_spd, 20.0 * delta)
	# height: Space climbs over hands, otherwise it cruises at catch height; falls when out of juice
	if bc_t <= 0.0 and not bc_fall:
		bc_fall = true
		popup(bc_pos, "IT'S FALLING!", Color(1.0, 0.8, 0.4))
		Engine.time_scale = 1.0
	if bc_fall:
		bc_h -= 2.6 * delta
		bc_spd = move_toward(bc_spd, 9.0, 12.0 * delta)
	elif Input.is_physical_key_pressed(KEY_SPACE):
		bc_h = move_toward(bc_h, 3.6, 4.0 * delta)
	elif bc_mouse:
		# Mouse up = ball up, mouse down = ball down. It stays where you put it.
		bc_h = clampf(bc_h - mouse_dy * 0.012, 0.9, 4.2)
	else:
		bc_h = move_toward(bc_h, 1.9, 3.0 * delta)
	var prev := ball_node.position
	bc_pos += bc_dir * bc_spd * delta
	ball_node.position = Vector3(bc_pos.x, bc_h + 0.08 * sin(play_time * 20.0), bc_pos.y)
	aim_ball(ball_node.position - prev, 40.0, delta)
	ball_to = bc_pos   # for the catch / big play bookkeeping
	# glowing comet trail
	if randf() < 0.9:
		var em := ki_sphere(0.22, BC_BLUE if randf() < 0.7 else Color.WHITE, 0.5)
		em.position = ball_node.position
		add_child(em)
		ki_fx.append({"n": em, "kind": "ember", "t": 0.0, "life": 0.3})
	if bc_bar and is_instance_valid(bc_bar):
		bc_bar.size.x = 400.0 * clampf(bc_t / BC_TIME, 0.0, 1.0)
	# out of the stadium or into the dirt
	if bc_pos.y < 0.0 or bc_pos.y > FIELD_W or bc_pos.x > FIELD_LEN or bc_pos.x < 0.0:
		bc_finish()
		popup(bc_pos, "OUT OF BOUNDS!", Color(1, 0.6, 0.6))
		end_play("incomplete")
		return
	if bc_h <= 0.15:
		bc_finish()
		popup(bc_pos, "INCOMPLETE", Color(1, 0.6, 0.6))
		end_play("incomplete")
		return
	var reachable := bc_h < 2.8
	# a defender gets to it first?
	if reachable:
		for d in defenders:
			if float(d["stun"]) > 0.0 or float(d["blocked"]) > 0.0:
				continue
			if (d["pos"] as Vector2).distance_to(bc_pos) < lerpf(0.8, 1.05, cov_skill):
				bc_finish()
				var dp: Vector2 = d["pos"]
				if randf() < (0.45 if String(d["role"]) in ["CB", "S", "LB"] else 0.12):
					popup(dp, "PICKED OFF!", Color(1, 0.3, 0.3))
					impact(0.1)
					end_play("int")
				else:
					popup(dp, "SWATTED!", Color(1, 0.55, 0.45))
					play_sfx("smack", 0.2, -6.0)
					end_play("incomplete")
				return
		# one of yours? (not in the first moment, so you actually get to fly it)
		if BC_TIME - bc_t > 0.5 or bc_fall:
			for r in receivers:
				if (r["pos"] as Vector2).distance_to(bc_pos) < 1.3:
					bc_finish()
					throw_target = r
					perfect_pass = true
					catch_by_receiver(r)
					return
	# receivers reach up when it's close
	for r in receivers:
		var tf: Dictionary = r["fig"]
		if (r["pos"] as Vector2).distance_to(bc_pos) < 3.0:
			tf["force"] = "catch"
		else:
			tf.erase("force")


func bc_finish() -> void:
	Engine.time_scale = 1.0
	target_ring.visible = false
	if bc_light and is_instance_valid(bc_light):
		bc_light.queue_free()
	bc_light = null
	if bc_ui and is_instance_valid(bc_ui):
		bc_ui.queue_free()
	bc_ui = null
	for r in receivers:
		(r["fig"] as Dictionary).erase("force")
	if pass_state == "ball_ctrl":
		pass_state = "done"
	ball_node.visible = pass_state != "done"


func bc_build_ui() -> void:
	if bc_ui and is_instance_valid(bc_ui):
		bc_ui.queue_free()
	var vp := get_viewport().get_visible_rect().size
	bc_ui = Control.new()
	bc_ui.size = vp
	bc_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(bc_ui)
	var x0 := vp.x * 0.5 - 200.0
	var y0 := vp.y - 150.0
	var lab := ui_label("BALL CONTROL", 22, BC_BLUE.lerp(Color.WHITE, 0.3), italic_font, 6)
	lab.position = Vector2(x0, y0 - 32)
	bc_ui.add_child(lab)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = Vector2(404, 18)
	bg.position = Vector2(x0 - 2, y0 - 2)
	bc_ui.add_child(bg)
	bc_bar = ColorRect.new()
	bc_bar.color = BC_BLUE
	bc_bar.size = Vector2(400, 14)
	bc_bar.position = Vector2(x0, y0)
	bc_ui.add_child(bc_bar)
	var hint := ui_label("MOUSE: left/right turn · up/down raise/lower · hold Left-click faster · hold Right-click slower      KEYS: A/D turn · W faster · S slower · SPACE climb", 14, Color.WHITE, head_font, 4)
	hint.position = Vector2(x0 - 300, y0 + 22)
	hint.size = Vector2(1000, 24)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bc_ui.add_child(hint)



# ---- jersey number textures for the decals: drawn once per number+colour in a tiny viewport
var jersey_tex_cache := {}


func jersey_num_tex(number: int, col: Color) -> Texture2D:
	var key := "%d|%s" % [number, col.to_html()]
	if jersey_tex_cache.has(key):
		return jersey_tex_cache[key]
	# Decals can't use a ViewportTexture directly, so: draw the number once in a tiny viewport,
	# copy the picture into a plain ImageTexture after that frame, then throw the viewport away.
	var tex := ImageTexture.create_from_image(Image.create(160, 128, false, Image.FORMAT_RGBA8))
	jersey_tex_cache[key] = tex
	var vp := SubViewport.new()
	vp.size = Vector2i(160, 128)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	vp.disable_3d = true
	var l := Label.new()
	l.text = str(number)
	l.size = Vector2(160, 128)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if head_font:
		l.add_theme_font_override("font", head_font)
	l.add_theme_font_size_override("font_size", 108)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08) if col.get_luminance() > 0.5 else Color(0.9, 0.9, 0.9))
	l.add_theme_constant_override("outline_size", 10)
	vp.add_child(l)
	add_child(vp)
	_jersey_tex_fill(vp, tex)   # runs on its own over the next couple of frames
	return tex


func _jersey_tex_fill(vp: SubViewport, tex: ImageTexture) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw   # make sure the viewport has drawn
	if not is_instance_valid(vp):
		return
	var img := vp.get_texture().get_image()
	if img:
		img.convert(Image.FORMAT_RGBA8)
		tex.update(img)
	vp.queue_free()


# ================================================================== THROW PICK (QB): freeze, choose the pass, place it
# Press a receiver's key (1-4) in the pocket: the play FREEZES. Choose the pass type
# (BULLET / TOUCH / LOB) and drag the landing spot to lead him (mouse or WASD). A dotted arc
# shows the throw; the ring says if the spot is OPEN, TIGHT or COVERED. Click / Enter to throw.

const TP_TYPES := ["BULLET", "TOUCH", "LOB"]
const TP_POWER := [1.0, 0.5, 0.0]       # throw_power used by qb_throw
const TP_COLS := [Color(1.0, 0.55, 0.2), Color(0.5, 1.0, 0.6), Color(0.5, 0.8, 1.0)]
var throw_pick := true                  # false = old tap/hold throwing
var tp_active := false
var tp_key := 1
var tp_type := 1
var tp_lead := Vector2.ZERO             # offset from where he'd be when the ball arrives
var tp_land := Vector2.INF              # set right before qb_throw
var tp_ms := 0
var tp_root: Node3D
var tp_dots: Array = []
var tp_ring: MeshInstance3D
var tp_ui: Control
var tp_info: Label
var tp_btns: Array = []                 # [SlantBox, Label, Rect2 screen]
var tp_mouse_used := false


func tp_ball_speed(power: float) -> float:
	return pass_speed(power)


## Ball speed (yards/second) by pass type. A big arm makes BULLETS fly (and throws go farther),
## but a LOB is always a lob: it floats and gets there eventually, and TOUCH stays catchable.
##   power 0 = LOB, 0.5 = TOUCH, 1 = BULLET (in between blends them)
func pass_speed(power: float) -> float:
	var arm_v := (16.0 + stat_val("arm") * 0.12) * (1.0 + 0.05 * rank("strong_arm") + 0.06 * rank("frozen_rope"))
	var lob_v := clampf(arm_v * 0.62, 11.0, 15.0)
	var touch_v := clampf(arm_v, 14.0, 21.0)
	var bullet_v := minf(arm_v * 1.35, 46.0)
	if power <= 0.5:
		return lerpf(lob_v, touch_v, power / 0.5)
	return lerpf(touch_v, bullet_v, (power - 0.5) / 0.5)


## Where he'll be when this pass gets there (before your lead adjustment).
func tp_base_spot() -> Vector2:
	var r := receiver_with_key(tp_key)
	if r.is_empty():
		return pos
	var rp: Vector2 = r["pos"]
	var fl := maxf(pos.distance_to(rp) / tp_ball_speed(TP_POWER[tp_type]), 0.35)
	return rp + (r["vel"] as Vector2) * fl


## How far he can throw it: all arm (plus the deep-ball perks).
func tp_max_range() -> float:
	return 32.0 + stat_val("arm") * 0.35 + 3.0 * rank("deep_shot") + (8.0 if has_perk("bomb_squad") else 0.0)


func tp_spot() -> Vector2:
	var s := tp_base_spot() + tp_lead
	var off := s - pos
	if off.length() > tp_max_range():
		s = pos + off.normalized() * tp_max_range()   # beyond his arm: as far as he can get it
	return Vector2(clampf(s.x, 0.5, FIELD_LEN - 0.5), clampf(s.y, 0.8, FIELD_W - 0.8))


func tp_open(key: int) -> void:
	if tp_active or receiver_with_key(key).is_empty() or ult_freeze:
		return
	tp_active = true
	tp_key = key
	tp_lead = Vector2.ZERO
	tp_mouse_used = false
	tp_ms = Time.get_ticks_msec()
	Engine.time_scale = 0.0
	ult_freeze = true
	play_sfx("whoosh", 0.0, -8.0)
	tp_build()
	if not throw_tut_seen and not lab_mode:
		tp_tut_open()


func tp_close(throw_it: bool) -> void:
	if not tp_active:
		return
	if tp_tut:
		tp_tut = false
		if tp_tut_ui and is_instance_valid(tp_tut_ui):
			tp_tut_ui.queue_free()
		tp_tut_ui = null
	tp_active = false
	ult_freeze = false
	Engine.time_scale = 1.0
	if tp_root and is_instance_valid(tp_root):
		tp_root.queue_free()
	tp_root = null
	tp_dots = []
	if tp_ui and is_instance_valid(tp_ui):
		tp_ui.queue_free()
	tp_ui = null
	tp_btns = []
	if throw_it and pass_state == "qb_pocket" and state == "play":
		throw_power = TP_POWER[tp_type]
		tp_land = tp_spot()
		qb_throw(tp_key)
		tp_land = Vector2.INF


func tp_input(k: int) -> void:
	if tp_tut:
		tp_tut_input(k)
		return
	match k:
		KEY_1, KEY_2, KEY_3, KEY_4:
			if not receiver_with_key(k - KEY_0).is_empty():
				tp_key = k - KEY_0
				tp_lead = Vector2.ZERO
		KEY_TAB, KEY_Q:
			tp_type = (tp_type + 1) % 3
		KEY_E:
			tp_type = (tp_type + 2) % 3
		KEY_ENTER, KEY_SPACE:
			tp_close(true)
		KEY_ESCAPE, KEY_BACKSPACE:
			tp_close(false)


func tp_mouse(event: InputEvent) -> void:
	if tp_tut:
		tp_tut_mouse(event)
		return
	var mm := event as InputEventMouseMotion
	if mm:
		var g := fg_ground(mm.position)
		if g != Vector2.INF:
			tp_mouse_used = true
			tp_lead = g - tp_base_spot()   # anywhere on the field; tp_spot() caps it at his arm range
		return
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	get_viewport().set_input_as_handled()
	match mb.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			tp_type = (tp_type + 2) % 3
		MOUSE_BUTTON_WHEEL_DOWN:
			tp_type = (tp_type + 1) % 3
		MOUSE_BUTTON_RIGHT:
			tp_close(false)
		MOUSE_BUTTON_LEFT:
			for i in tp_btns.size():
				var r: Rect2 = tp_btns[i][2]
				if r.has_point(mb.position):
					tp_type = i
					return
			tp_close(true)


## Every frame while frozen (real time): WASD nudges the spot, then redraw the arc/ring/info.
func update_throw_pick() -> void:
	if not tp_active:
		return
	var now := Time.get_ticks_msec()
	var rdt := clampf(float(now - tp_ms) / 1000.0, 0.0, 0.1)
	tp_ms = now
	var nudge := Vector2.ZERO
	if tp_tut:
		tp_draw()
		return
	if key_down(KEY_W, KEY_UP):
		nudge.x += 1.0
	if key_down(KEY_S, KEY_DOWN):
		nudge.x -= 1.0
	if key_down(KEY_D, KEY_RIGHT):
		nudge.y += 1.0
	if key_down(KEY_A, KEY_LEFT):
		nudge.y -= 1.0
	if nudge != Vector2.ZERO:
		# screen-relative: forward is downfield, right is the camera's right
		var b := cam.global_transform.basis
		var fwd := Vector2(-b.z.x, -b.z.z).normalized()
		var right := Vector2(b.x.x, b.x.z).normalized()
		tp_lead = tp_lead + (fwd * nudge.x + right * nudge.y) * 12.0 * rdt
	tp_draw()


func tp_build() -> void:
	tp_root = Node3D.new()
	add_child(tp_root)
	tp_dots = []
	for i in 22:
		var d := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.11
		sm.height = 0.22
		sm.radial_segments = 8
		sm.rings = 4
		d.mesh = sm
		d.material_override = fg_mat(Color.WHITE, 0.9)
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tp_root.add_child(d)
		tp_dots.append(d)
	tp_ring = MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.85
	tor.outer_radius = 1.0
	tor.rings = 32
	tor.ring_segments = 6
	tp_ring.mesh = tor
	tp_ring.material_override = fg_mat(Color.WHITE, 0.9)
	tp_root.add_child(tp_ring)
	# UI: bottom panel with the three pass buttons + info
	var vp := get_viewport().get_visible_rect().size
	tp_ui = Control.new()
	tp_ui.size = vp
	tp_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(tp_ui)
	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.04, 0.1, 0.18)
	tint.size = vp
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp_ui.add_child(tint)
	var bw := 190.0
	var x0 := vp.x * 0.5 - (bw * 3.0 + 24.0) * 0.5
	var y0 := vp.y - 170.0
	tp_btns = []
	for i in 3:
		var b := slant(TP_COLS[i].darkened(0.55), TP_COLS[i].darkened(0.8), Vector2(bw, 50), false, 10.0, TP_COLS[i], 1.0)
		b.position = Vector2(x0 + i * (bw + 12.0), y0)
		tp_ui.add_child(b)
		var l := ui_label(TP_TYPES[i], 22, Color.WHITE, head_font, 5)
		l.size = Vector2(bw, 50)
		l.position = Vector2(0, 8)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(l)
		tp_btns.append([b, l, Rect2(b.position, Vector2(bw, 50))])
	tp_info = ui_label("", 17, Color.WHITE, head_font, 4)
	tp_info.position = Vector2(0, y0 + 60)
	tp_info.size = Vector2(vp.x, 80)
	tp_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tp_ui.add_child(tp_info)
	var hint := ui_label("Mouse / WASD: lead him   ·   Tab / Q / E / wheel: pass type   ·   1-4: switch receiver   ·   Click / Enter: THROW   ·   Esc / right-click: cancel", 14, Color(0.8, 0.85, 0.95), null, 3)
	hint.position = Vector2(0, vp.y - 40)
	hint.size = Vector2(vp.x, 24)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tp_ui.add_child(hint)


# ---- First-throw tutorial (shows once per player, stored in settings.cfg)
var throw_tut_seen := false
var tp_tut := false
var tp_tut_ui: Control
var tp_tut_hits: Array = []    # [Rect2, "ok" / "off"]


func tp_tut_open() -> void:
	tp_tut = true
	var vp := get_viewport().get_visible_rect().size
	tp_tut_ui = Control.new()
	tp_tut_ui.size = vp
	tp_tut_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(tp_tut_ui)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.55)
	dim.size = vp
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp_tut_ui.add_child(dim)
	var W := 720.0
	var H := 440.0
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", flat_box(Color(0.05, 0.06, 0.09, 0.98), Color(0.86, 0.16, 0.16), 2, 10, 0))
	p.size = Vector2(W, H)
	p.position = Vector2((vp.x - W) * 0.5, 40.0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp_tut_ui.add_child(p)
	var band := slant(Color(0.62, 0.07, 0.09), Color(0.3, 0.03, 0.05), Vector2(W * 0.62, 50), false, 16.0, GOLD, 0.0)
	p.add_child(band)
	bs_label(p, "HOW THROWING WORKS", 28, Color.WHITE, Vector2(22, 7), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 5)
	bs_label(p, "The play is PAUSED. Take your time.", 16, GOLD_TXT, Vector2(24, 62), 0.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font, 3)
	var steps := [
		["1  PICK A PASS", "BULLET: fast and flat, beats tight coverage.   TOUCH: the safe middle.\nLOB: floats over defenders and gets there eventually.   (Tab / Q / E / mouse wheel)"],
		["2  AIM IT", "Move the mouse (or WASD) to choose where the ball lands.\nLead your receiver into open grass, not where he is now."],
		["3  READ THE RING", "OPEN = throw it.   TIGHT WINDOW = risky.   COVERED = a defender is sitting there."],
		["4  LET IT FLY", "Click or Enter throws. 1-4 switches receivers. Esc or right-click cancels."],
	]
	var y := 96.0
	for st in steps:
		bs_label(p, String(st[0]), 17, Color(1.0, 0.55, 0.5), Vector2(28, y), 0.0, HORIZONTAL_ALIGNMENT_LEFT, head_font, 3)
		var sl := bs_label(p, String(st[1]), 14, Color(0.86, 0.88, 0.94), Vector2(46, y + 24), 0.0, HORIZONTAL_ALIGNMENT_LEFT, null, 2)
		y += 24.0 + wrap_label(sl, W - 74.0) + 8.0
	var nl := bs_label(p, "Rather throw live? ACTIVE mode skips the pause: tap 1-4 for a lob, hold for a bullet. You can switch between PAUSE and ACTIVE any time in SETTINGS (Esc).", 13, Color(0.65, 0.7, 0.8), Vector2(28, y + 4), 0.0, HORIZONTAL_ALIGNMENT_LEFT, italic_font, 2)
	y += 4.0 + wrap_label(nl, W - 56.0) + 12.0
	H = y + 62.0
	p.size = Vector2(W, H)
	tp_tut_hits = []
	var ok_r := Rect2(28, H - 58, 300, 44)
	settings_button(p, ok_r, "GOT IT  (Enter)", true, Color(0.55, 0.08, 0.1))
	tp_tut_hits.append([Rect2(p.position + ok_r.position, ok_r.size), "ok"])
	var off_r := Rect2(W - 28 - 360, H - 58, 360, 44)
	settings_button(p, off_r, "SWITCH TO ACTIVE  (X)", false, Color(0.1, 0.16, 0.3))
	tp_tut_hits.append([Rect2(p.position + off_r.position, off_r.size), "off"])


func tp_tut_close(turn_off: bool) -> void:
	tp_tut = false
	throw_tut_seen = true
	if tp_tut_ui and is_instance_valid(tp_tut_ui):
		tp_tut_ui.queue_free()
	tp_tut_ui = null
	tp_tut_hits = []
	if turn_off:
		throw_pick = false
		tp_close(false)
		anime_banner("ACTIVE THROWING", Color(0.5, 0.85, 1.0))
		popup(pos, "Tap 1-4 = lob  ·  hold = bullet", Color(0.6, 0.9, 1.0), 2.6)
		set_controls(field_controls())
	save_settings()


func tp_tut_input(k: int) -> void:
	match k:
		KEY_ENTER, KEY_SPACE, KEY_ESCAPE:
			tp_tut_close(false)
		KEY_X:
			tp_tut_close(true)


func tp_tut_mouse(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	get_viewport().set_input_as_handled()
	for h in tp_tut_hits:
		if (h[0] as Rect2).has_point(mb.position):
			tp_tut_close(String(h[1]) == "off")
			return


func tp_draw() -> void:
	if tp_root == null or not is_instance_valid(tp_root):
		return
	var land := tp_spot()
	var spd := tp_ball_speed(TP_POWER[tp_type])
	var fl := maxf(pos.distance_to(land) / spd, 0.35)
	var arc := lerpf(clampf(fl * 3.6, 3.0, 9.0), clampf(fl * 0.8, 0.4, 1.6), TP_POWER[tp_type])
	var a3 := Vector3(pos.x, 2.2, pos.y)
	var b3 := Vector3(land.x, 1.3, land.y)
	var col: Color = TP_COLS[tp_type]
	var tn := float(Time.get_ticks_msec()) / 1000.0
	for i in tp_dots.size():
		var k := (float(i) + fmod(tn * 2.0, 1.0)) / float(tp_dots.size())
		var d: MeshInstance3D = tp_dots[i]
		d.position = a3.lerp(b3, k) + Vector3(0, sin(k * PI) * arc, 0)
		(d.material_override as StandardMaterial3D).albedo_color = Color(col.r, col.g, col.b, 0.9)
	# how open is the spot?
	var nd := 99.0
	for df in defenders:
		if float(df["stun"]) > 0.0:
			continue
		nd = minf(nd, (df["pos"] as Vector2).distance_to(land))
	var verdict := "OPEN"
	var vcol := Color(0.4, 1.0, 0.5)
	if nd < 1.6:
		verdict = "COVERED"
		vcol = Color(1.0, 0.35, 0.3)
	elif nd < 3.2:
		verdict = "TIGHT WINDOW"
		vcol = Color(1.0, 0.85, 0.3)
	tp_ring.position = Vector3(land.x, 0.08, land.y)
	tp_ring.scale = Vector3.ONE * (1.0 + 0.08 * sin(tn * 8.0))
	(tp_ring.material_override as StandardMaterial3D).albedo_color = Color(vcol.r, vcol.g, vcol.b, 0.95)
	for i in tp_btns.size():
		var bx: SlantBox = tp_btns[i][0]
		bx.glow = 1.0 if i == tp_type else 0.0
		bx.modulate = Color.WHITE if i == tp_type else Color(0.6, 0.6, 0.65)
	var r := receiver_with_key(tp_key)
	var who := "?"
	if not r.is_empty():
		var id := String(lineup.get(String(r["slot"]), ""))
		who = String(r["slot"]) + "  " + ("Josh" if id == "you" else (String(player_info(id)["name"]) if id != "" else ""))
	var lead_txt := "on him"
	if tp_lead.length() > 0.6:
		var parts: Array = []
		if tp_lead.x > 0.5:
			parts.append("%d yd deeper" % int(round(tp_lead.x)))
		elif tp_lead.x < -0.5:
			parts.append("%d yd short" % int(round(-tp_lead.x)))
		if absf(tp_lead.y) > 0.5:
			parts.append("%d yd %s" % [int(round(absf(tp_lead.y))), "toward the sideline" if (land.y < FIELD_W * 0.5) == (tp_lead.y < 0.0) else "inside"])
		lead_txt = ", ".join(PackedStringArray(parts))
	if (tp_base_spot() + tp_lead - pos).length() > tp_max_range():
		lead_txt += "  (MAX RANGE %d yd)" % int(tp_max_range())
	tp_info.text = "THROWING TO [%d] %s   ·   %s   ·   lead: %s   ·   [color] %s" % [tp_key, who, TP_TYPES[tp_type], lead_txt, verdict]
	tp_info.text = tp_info.text.replace("[color] ", "")
	tp_info.add_theme_color_override("font_color", vcol.lerp(Color.WHITE, 0.55))
