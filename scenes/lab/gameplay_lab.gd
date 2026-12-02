extends Node2D

const PlayerScene = preload("res://scenes/lab/lab_player.tscn")
const CombatGuard = preload("res://scenes/combat/combat_guard.gd")
const LabParallax = preload("res://scenes/lab/lab_parallax.gd")
var parallax_ready: bool = false
const WORLD_WIDTH = 31000
const WORLD_TOP = -2850
const WORLD_BOTTOM = 2350
const FLOOR_Y = 460
const STATIONS = [
	{"name": "01 / Foundation", "spawn": Vector2(100, 442)},
	{"name": "02 / Momentum runway", "spawn": Vector2(2700, 442)},
	{"name": "03 / Wall-hop tutorial", "spawn": Vector2(6660, 442)},
	{"name": "04 / Gap gauntlet", "spawn": Vector2(8000, 442)},
	{"name": "05 / Precision platforms", "spawn": Vector2(11620, 442)},
	{"name": "06 / Slide tunnels", "spawn": Vector2(14200, 442)},
	{"name": "07 / Wall-hop canyon", "spawn": Vector2(17000, 442)},
	{"name": "08 / Dash course", "spawn": Vector2(19900, 442)},
	{"name": "09 / Mixed traversal", "spawn": Vector2(22600, 442)},
	{"name": "V / Vertical ascent", "spawn": Vector2(26500, 442)},
	{"name": "B / Summit skyway", "spawn": Vector2(26900, -2318)},
	{"name": "N / Underground basin", "spawn": Vector2(28650, 2182)}
]
var checkpoint_index: int = 0
var station_picker: OptionButton
var checkpoint_label: Label
var player
var telemetry: Label
var panel: PanelContainer
var sliders: Dictionary = {}
var defaults: Dictionary = {}

func _enter_tree() -> void:
	_bind_action("lab_left", [KEY_A, KEY_LEFT])
	_bind_action("lab_right", [KEY_D, KEY_RIGHT])
	_bind_action("lab_jump", [KEY_SPACE, KEY_W, KEY_UP])
	_bind_action("lab_dash", [KEY_SHIFT])
	_bind_action("lab_shaft", [KEY_G])
	_bind_action("lab_down", [KEY_S, KEY_DOWN])
	_bind_action("lab_reset", [KEY_R])
	_bind_action("lab_runway", [KEY_T])
	_bind_action("lab_panel", [KEY_TAB])
	_bind_action("lab_level", [KEY_L])
	var station_keys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_V, KEY_B, KEY_N]
	for i in range(STATIONS.size()):
		_bind_action(StringName("lab_zone_%d" % i), [station_keys[i]])

func _bind_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#10181f"))
	_build_world()
	player = PlayerScene.instantiate()
	player.position = Vector2(100, FLOOR_Y - 18)
	add_child(player)
	var dummy := CombatGuard.new()
	dummy.dummy = true
	dummy.position = Vector2(540, FLOOR_Y - 18)
	dummy.target = player
	dummy.z_index = 3
	add_child(dummy)
	_world_label("COMBAT DUMMY / J/LMB LIGHT / K/RMB HEAVY / CTRL DODGE", Vector2(380, 345))
	_build_parallax()
	_build_ui()
	queue_redraw()

func _build_parallax() -> void:
	var backdrop := LabParallax.new()
	var camera := player.get_node("Camera2D") as Camera2D
	if not backdrop.configure(camera):
		backdrop.free()
		print("Lab parallax: waiting for all eight PNGs in res://parallax_background/")
		return
	var background_layer := CanvasLayer.new()
	background_layer.name = "LabParallaxBackground"
	background_layer.layer = -1
	add_child(background_layer)
	background_layer.add_child(backdrop)
	parallax_ready = true

func _build_world() -> void:
	_platform(Rect2(0, 460, 780, 90))
	_platform(Rect2(865, 460, 390, 90))
	_platform(Rect2(1360, 460, 300, 90))
	_platform(Rect2(1785, 460, 6015, 90))
	_platform(Rect2(315, 390, 100, 18))
	_platform(Rect2(465, 335, 100, 18))
	_platform(Rect2(615, 280, 100, 18))
	_platform(Rect2(1080, 380, 130, 18))
	_platform(Rect2(1450, 395, 125, 18))
	_platform(Rect2(1840, 400, 100, 18))
	_platform(Rect2(1990, 345, 100, 18))
	_platform(Rect2(2140, 290, 100, 18))
	_platform(Rect2(2290, 235, 160, 18))
	_platform(Rect2(-30, -40, 30, 590))
	_platform(Rect2(WORLD_WIDTH, WORLD_TOP, 30, WORLD_BOTTOM - WORLD_TOP))
	_build_wall_tutorial()
	_world_label("01 / MOVEMENT", Vector2(72, 405))
	_world_label("02 / JUMP HEIGHT", Vector2(310, 245))
	_world_label("03 / GAP 85", Vector2(790, 415))
	_world_label("04 / GAP 105", Vector2(1260, 415))
	_world_label("05 / GAP 125", Vector2(1660, 415))
	_world_label("06 / ASCENT", Vector2(1840, 215))
	_world_label("07 / MOMENTUM RUNWAY — TIME JUMP ON LANDING", Vector2(2660, 405))
	_world_label("08 / MAXIMUM SPEED TEST", Vector2(5100, 405))
	_world_label("DASH + JUMP + S / FAST FALL LOOP", Vector2(3250, 315))
	_world_label("REVERSE AND REPEAT / DASH DANCE", Vector2(4500, 315))
	_platform(Rect2(6250, 408, 160, 28))
	_world_label("10 / LOW CLEARANCE — SLIDE OR DUCK", Vector2(6050, 375))
	_build_gap_course()
	_build_precision_course()
	_build_slide_course()
	_build_wall_canyon()
	_build_dash_course()
	_build_mixed_course()
	_build_vertical_course()
	for i in range(STATIONS.size()):
		var station: Dictionary = STATIONS[i]
		var at: Vector2 = station["spawn"]
		_world_label("%s  /  CHECKPOINT" % str(station["name"]).split(" / ")[0], at + Vector2(-65, -60))

func _build_wall_tutorial() -> void:
	# Suspended walls leave a walkable entrance and a continuous floor-level bypass.
	# Wide integral wall tops (not protruding lips) are safe summit landings.
	_platform(Rect2(6890, 140, 160, 220))
	_platform(Rect2(7160, 20, 220, 340))
	# Approach staircase can also be used to recover from a missed wall kick.
	for rect in [
		Rect2(6500, 380, 100, 18),
		Rect2(6680, 285, 110, 18),
		Rect2(6810, 215, 65, 18),
		Rect2(7420, 125, 150, 18),
		Rect2(7560, 245, 125, 18),
		Rect2(7710, 350, 85, 18)
	]:
		_platform(rect)
	_world_label("03 / WALL-HOP TUTORIAL", Vector2(6500, 110))
	_world_label("110 PX / ALTERNATE WALLS", Vector2(7020, -25))
	_world_label("WALK UNDER TO ENTER", Vector2(6900, 408))
	_world_label("JUMP + DIRECTION AWAY", Vector2(7030, 383))
	_world_label("WIDE SUMMIT", Vector2(7160, -40))
	_world_label("GROUND BYPASS / NEXT COURSE", Vector2(7420, 415))

func _build_gap_course() -> void:
	# Increasing gaps on otherwise unobstructed ground. All distances in world pixels.
	for rect in [
		Rect2(7800, 460, 640, 90),
		Rect2(8620, 460, 540, 90),
		Rect2(9440, 460, 400, 90),
		Rect2(10220, 460, 420, 90),
		Rect2(11100, 460, 400, 90)
	]:
		_platform(rect)
	_world_label("04 / GAP GAUNTLET — RUN / HOP / DOUBLE JUMP / DASH", Vector2(7920, 330))
	_world_label("180", Vector2(8460, 420))
	_world_label("280", Vector2(9210, 420))
	_world_label("380", Vector2(9910, 420))
	_world_label("460", Vector2(10760, 420))

func _build_precision_course() -> void:
	_platform(Rect2(11500, 460, 2600, 90))
	# Freestanding narrow pillars with progressively tighter landings.
	for rect in [
		Rect2(11860, 380, 100, 80), Rect2(12080, 305, 70, 155),
		Rect2(12280, 230, 55, 230), Rect2(12510, 155, 45, 305),
		Rect2(12740, 230, 35, 230), Rect2(12970, 310, 70, 150),
		Rect2(13210, 385, 110, 75), Rect2(13530, 270, 85, 190),
		Rect2(13770, 190, 65, 270)
	]:
		_platform(rect)
	_world_label("05 / PRECISION — LAND ON 100 / 70 / 55 / 45 / 35 PX TOPS", Vector2(11600, 90))
	_world_label("RELEASE DIRECTION TO BRAKE", Vector2(12400, 90))

func _build_slide_course() -> void:
	_platform(Rect2(14100, 460, 2800, 90))
	# Actual solid roofs, varying lengths and clearances, with room to regain speed.
	for rect in [
		Rect2(14430, 410, 180, 26), Rect2(14930, 400, 300, 36),
		Rect2(15560, 405, 400, 32), Rect2(16220, 380, 120, 56),
		Rect2(16510, 410, 190, 26)
	]:
		_platform(rect)
	_world_label("06 / SLIDE TUNNELS — 23–24 PX CLEARANCE", Vector2(14210, 350))
	_world_label("SHORT", Vector2(14430, 385))
	_world_label("LONG", Vector2(15560, 375))
	_world_label("SLIDE / RELEASE / JUMP", Vector2(16200, 340))

func _build_wall_canyon() -> void:
	_platform(Rect2(16900, 460, 2900, 90))
	# Every pair has a ground entrance, integral wide summit tops and an open bypass.
	# The inner gaps progress from 110 to 130 to 150 px.
	for rect in [
		Rect2(17180, 140, 140, 220), Rect2(17430, 20, 190, 340),
		Rect2(17810, -270, 160, 630), Rect2(18100, -390, 220, 750),
		Rect2(18710, -1230, 180, 1590), Rect2(19040, -1350, 250, 1710)
	]:
		_platform(rect)
	# Recovery islands are detached, leaving clear side channels for wall jumps.
	# The 110 px beginner shaft has no obstacles between its walls.
	for rect in [
		Rect2(18015, 70, 40, 18), Rect2(18015, -170, 40, 18),
		Rect2(18945, 105, 40, 18), Rect2(18945, -195, 40, 18),
		Rect2(18945, -495, 40, 18), Rect2(18945, -795, 40, 18),
		Rect2(18945, -1095, 40, 18)
	]:
		_platform(rect)
	# Outside recovery stairs and descent routes. No ledge attached to a wall face.
	for rect in [
		Rect2(17020, 355, 110, 18), Rect2(17670, 250, 110, 18),
		Rect2(17650, 125, 110, 18), Rect2(17690, 0, 90, 18),
		Rect2(17650, -125, 110, 18), Rect2(18400, 260, 120, 18),
		Rect2(18550, 150, 120, 18), Rect2(18420, 30, 120, 18),
		Rect2(18550, -90, 120, 18), Rect2(18420, -210, 120, 18),
		Rect2(18550, -330, 120, 18), Rect2(18420, -450, 120, 18),
		Rect2(18550, -570, 120, 18), Rect2(18420, -690, 120, 18),
		Rect2(18550, -810, 120, 18), Rect2(18420, -930, 120, 18),
		Rect2(18550, -1050, 120, 18), Rect2(18420, -1170, 120, 18),
		Rect2(19350, -1150, 130, 18), Rect2(19530, -950, 130, 18),
		Rect2(19350, -750, 130, 18), Rect2(19530, -550, 130, 18),
		Rect2(19350, -350, 130, 18), Rect2(19530, -150, 130, 18),
		Rect2(19350, 50, 130, 18), Rect2(19530, 250, 130, 18)
	]:
		_platform(rect)
	_world_label("07 / WALL-HOP CANYON", Vector2(16920, 300))
	_world_label("110 PX / TUTORIAL", Vector2(17320, -35))
	_world_label("130 PX / RHYTHM", Vector2(17970, -435))
	_world_label("150 PX / CHALLENGE", Vector2(18890, -1410))
	_world_label("LAND ON ISLANDS TO RESET", Vector2(18890, 382))
	_world_label("GROUND BYPASS", Vector2(19350, 415))

func _build_dash_course() -> void:
	for rect in [
		Rect2(19800, 460, 760, 90), Rect2(20780, 460, 390, 90),
		Rect2(21520, 460, 380, 90), Rect2(22340, 460, 160, 90),
		Rect2(20100, 340, 130, 20), Rect2(20920, 310, 85, 150),
		Rect2(21600, 255, 110, 205)
	]:
		_platform(rect)
	_world_label("08 / DASH COURSE — TAP VS HOLD SHIFT", Vector2(19900, 300))
	_world_label("220 PX", Vector2(20580, 415))
	_world_label("350 PX", Vector2(21210, 415))
	_world_label("440 PX", Vector2(21960, 415))
	_world_label("DASH / TURN / JUMP CANCEL", Vector2(19900, 260))

func _build_mixed_course() -> void:
	_platform(Rect2(22500, 460, 3900, 90))
	# Open interconnected course with both floor-level and elevated routes.
	for rect in [
		Rect2(22950, 410, 200, 26),
		Rect2(23400, 320, 100, 140),
		Rect2(23630, 200, 75, 260),
		Rect2(23870, 90, 90, 370),
		Rect2(24120, -110, 115, 470),
		Rect2(24375, -260, 210, 620),
		Rect2(24750, 120, 100, 340),
		Rect2(25000, 300, 110, 160),
		Rect2(25400, 410, 220, 26),
		Rect2(25800, 320, 100, 140)
	]:
		_platform(rect)
	for rect in [
		Rect2(23200, 365, 100, 18), Rect2(24020, 10, 80, 18),
		Rect2(24285, 185, 40, 18), Rect2(24285, -55, 40, 18),
		Rect2(24630, -80, 75, 18), Rect2(25230, 195, 95, 18),
		Rect2(26050, 210, 70, 18)
	]:
		_platform(rect)
	_world_label("09 / MIXED TRAVERSAL — CHAIN EVERYTHING", Vector2(22600, 325))
	_world_label("SLIDE → JUMP → DASH → WALL KICK → LAND", Vector2(23200, 60))
	_world_label("FINISH / FREE PRACTICE", Vector2(26020, 380))


func _build_vertical_course() -> void:
	# The new district is connected to the old course at ground level.
	_platform(Rect2(26400, 460, 1580, 90))
	_platform(Rect2(29380, 460, 1620, 90))
	_world_label("V / ASCENT — TWO WAYS UP", Vector2(26480, 390))
	# A zigzag staircase allows precise jumps or double jumps to the summit.
	for i in range(22):
		var x := 26600.0 if i % 2 == 0 else 26845.0
		var y := 340.0 - float(i) * 120.0
		_platform(Rect2(x, y, 125, 18))
		if i % 5 == 0:
			_world_label("ASCENT / +%d PX" % roundi(460.0 - y), Vector2(x - 100, y - 48))
	# Narrower express shaft with safe wide tops, ground access and recovery islands.
	_platform(Rect2(27160, -1900, 160, 2260))
	_platform(Rect2(27440, -2050, 220, 2410))
	for i in range(7):
		_platform(Rect2(27360, 100.0 - float(i) * 300.0, 40, 18))
	_world_label("WALL-HOP EXPRESS / 120 PX", Vector2(27180, 395))
	_world_label("RECOVERY ISLANDS / ALTERNATE KICKS", Vector2(27320, -2110))
	# Summit is a distinct rest platform, not a protrusion attached to a wall.
	_platform(Rect2(26550, -2300, 580, 24))
	_world_label("B / SUMMIT — SKYWAY", Vector2(26600, -2390))
	for rect in [
		Rect2(27320, -2220, 200, 20), Rect2(27780, -2150, 120, 20),
		Rect2(28140, -2070, 160, 20), Rect2(28560, -1990, 140, 20),
		Rect2(28940, -1850, 150, 20), Rect2(29310, -1690, 190, 20),
		Rect2(29700, -1540, 160, 20), Rect2(30100, -1370, 120, 20),
		Rect2(30500, -1190, 280, 20)
	]:
		_platform(rect)
	_world_label("SKYWAY / LONG AERIAL LINKS", Vector2(27780, -2220))
	_world_label("DROP ZONE / FAST FALL + AIR BRAKE", Vector2(28240, -1800))
	# A separate right-side ascent/descent route links the skyway and ground.
	for i in range(12):
		var x := 29780.0 if i % 2 == 0 else 30030.0
		var y := 330.0 - float(i) * 140.0
		_platform(Rect2(x, y, 135, 18))
	# Below the ground-level opening: a large drop basin with an open central chute.
	_platform(Rect2(27900, 550, 80, 1650))
	_platform(Rect2(29380, 550, 80, 1650))
	_platform(Rect2(27900, 2200, 1560, 90))
	_world_label("UNDERGROUND / OPEN DROP SHAFT", Vector2(28280, 580))
	for i in range(9):
		var x := 28040.0 if i % 2 == 0 else 28215.0
		var y := 630.0 + float(i) * 170.0
		_platform(Rect2(x, y, 105, 18))
	# Return staircase: 120 px rise between footholds, then jump onto the right bank.
	for i in range(14):
		var x := 28910.0 if i % 2 == 0 else 29145.0
		var y := 2080.0 - float(i) * 120.0
		_platform(Rect2(x, y, 125, 18))
	_world_label("N / UNDERGROUND BASIN", Vector2(28380, 2110))
	_world_label("RETURN ASCENT", Vector2(28920, 2050))
	_world_label("SURFACE EXIT", Vector2(29390, 385))
	_world_label("UPPER ROUTE / GROUND ROUTE / UNDERGROUND ROUTE", Vector2(29500, 400))

func _platform(rect: Rect2, one_way: bool = false) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	collision.one_way_collision = one_way
	body.add_child(collision)
	var face := Polygon2D.new()
	var half := rect.size * 0.5
	face.polygon = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	face.color = Color("#354650")
	body.add_child(face)
	var rim := Line2D.new()
	rim.points = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y)])
	rim.width = 2.0
	rim.default_color = Color("#799a9d")
	body.add_child(rim)
	add_child(body)

func _world_label(value: String, at: Vector2) -> void:
	var label := Label.new()
	label.text = value
	label.position = at
	label.add_theme_color_override("font_color", Color("#78919b"))
	label.add_theme_font_size_override("font_size", 13)
	add_child(label)

func _draw() -> void:
	if parallax_ready:
		return
	for x in range(0, WORLD_WIDTH, 40):
		draw_line(Vector2(x, WORLD_TOP), Vector2(x, WORLD_BOTTOM), Color(0.35, 0.5, 0.55, 0.10))
	for y in range(WORLD_TOP, WORLD_BOTTOM, 40):
		draw_line(Vector2(0, y), Vector2(WORLD_WIDTH, y), Color(0.35, 0.5, 0.55, 0.10))

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := Label.new()
	title.position = Vector2(18, 14)
	title.text = "GAMEPLAY LAB / 42 — CHARACTER ANIMATION"
	title.add_theme_font_size_override("font_size", 20)
	root.add_child(title)
	var help := Label.new()
	help.position = Vector2(18, 42)
	help.text = "A/D move & air strafe · Space/W/Up jump · S duck/slide/fast-fall · Shift tap/hold dash · G shaft · T runway · R reset · L level 01 · J/LMB light · K/RMB heavy · Ctrl dodge · F3 hitboxes"
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color("#a6bac2"))
	root.add_child(help)
	telemetry = Label.new()
	telemetry.position = Vector2(18, 64)
	telemetry.add_theme_font_size_override("font_size", 13)
	root.add_child(telemetry)

	var station_ui := VBoxContainer.new()
	root.add_child(station_ui)
	station_ui.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	station_ui.offset_left = 18
	station_ui.offset_right = 280
	station_ui.offset_top = -72
	station_ui.offset_bottom = -14
	checkpoint_label = Label.new()
	checkpoint_label.add_theme_font_size_override("font_size", 12)
	checkpoint_label.text = "CHECKPOINT / 01"
	station_ui.add_child(checkpoint_label)
	station_picker = OptionButton.new()
	station_picker.focus_mode = Control.FOCUS_NONE
	for station in STATIONS:
		station_picker.add_item(station["name"])
	station_picker.item_selected.connect(_travel_to_station)
	station_ui.add_child(station_picker)
	var shortcut := Label.new()
	shortcut.text = "1–9 / V B N stations · R retry · Tab tuning"
	shortcut.add_theme_font_size_override("font_size", 11)
	station_ui.add_child(shortcut)

	panel = PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -254
	panel.offset_right = -12
	panel.offset_top = 88
	panel.anchor_bottom = 1.0
	panel.offset_bottom = -12
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.12, 0.15, 0.94)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	scroll.add_child(list)
	var heading := Label.new()
	heading.text = "LIVE PHYSICS TUNING"
	list.add_child(heading)
	_add_slider(list, "camera_intensity", "Action camera intensity", 0, 1.5, 0.05)
	_add_slider(list, "max_speed", "Run speed", 120, 850, 5)
	_add_slider(list, "acceleration", "Acceleration", 400, 20000, 100)
	_add_slider(list, "braking", "Ground braking", 400, 24000, 100)
	_add_slider(list, "air_acceleration", "Air acceleration", 500, 15000, 100)
	_add_slider(list, "air_turn_acceleration", "Air turn strength", 500, 20000, 100)
	_add_slider(list, "air_braking", "Neutral air braking", 0, 4000, 50)
	_add_slider(list, "dash_jump_height_ratio", "Dash jump height ratio", 0.4, 1.0, 0.01)
	_add_slider(list, "fast_fall_speed", "Fast fall entry speed", 300, 1200, 20)
	_add_slider(list, "precision_braking", "Landing brake", 1000, 24000, 100)
	_add_slider(list, "ground_dash_speed", "Ground dash speed", 600, 1800, 10)
	_add_slider(list, "air_dash_speed", "Air dash speed", 600, 1800, 10)
	_add_slider(list, "ground_dash_duration", "Ground dash time (s)", 0.05, 0.30, 0.01)
	_add_slider(list, "air_dash_duration", "Air dash time (s)", 0.05, 0.30, 0.01)
	_add_slider(list, "ground_dash_hold_bonus", "Ground hold extra (s)", 0, 0.25, 0.01)
	_add_slider(list, "air_dash_hold_bonus", "Air hold extra (s)", 0, 0.25, 0.01)
	_add_slider(list, "dash_windup", "Charged wind-up (s)", 0, 0.40, 0.01)
	_add_slider(list, "dash_hold_threshold", "Hold threshold (s)", 0.02, 0.20, 0.01)
	_add_slider(list, "dash_cooldown", "Dash recovery (s)", 0.05, 1.0, 0.01)
	_add_slider(list, "slide_friction", "Slide friction", 300, 2200, 25)
	_add_slider(list, "jump_speed", "Base jump strength", 250, 1400, 5)
	_add_slider(list, "wall_jump_speed", "Wall jump strength", 400, 1400, 5)
	_add_slider(list, "wall_fall_gravity_ratio", "Wall fall gravity ratio", 0.25, 1.0, 0.05)
	_add_slider(list, "wall_apex_gravity_ratio", "Wall apex gravity ratio", 0.15, 1.0, 0.05)
	_add_slider(list, "wall_neutral_speed", "Neutral wall kick", 120, 750, 5)
	_add_slider(list, "wall_neutral_braking", "Wall air brake", 100, 4000, 50)
	_add_slider(list, "wall_climb_speed", "Wall climb speed", 100, 700, 5)
	_add_slider(list, "wall_hug_speed", "Wall hug fall speed", 20, 260, 5)
	_add_slider(list, "wall_repeat_strength", "Recovery hop strength", 0, 400, 5)
	_add_slider(list, "wall_fatigue_duration", "Wall fatigue time (s)", 0.5, 8.0, 0.1)
	_add_slider(list, "jump_momentum_bonus", "Jump speed bonus", 0, 0.4, 0.01)
	_add_slider(list, "gravity", "Gravity", 500, 3500, 25)
	_add_slider(list, "fall_multiplier", "Fall gravity", 1, 2.5, 0.05)
	_add_slider(list, "coyote_time", "Coyote time (s)", 0, 0.25, 0.01)
	_add_slider(list, "jump_buffer", "Jump buffer (s)", 0, 0.25, 0.01)
	var reset := Button.new()
	reset.text = "Restore defaults"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(_reset_tuning)
	list.add_child(reset)

func _add_slider(parent: VBoxContainer, property: String, title: String, low: float, high: float, step: float) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var caption := Label.new()
	caption.add_theme_font_size_override("font_size", 12)
	caption.text = title
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(caption)
	var value_label := Label.new()
	value_label.add_theme_font_size_override("font_size", 12)
	row.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.focus_mode = Control.FOCUS_NONE
	slider.value = player.get(property)
	defaults[property] = slider.value
	sliders[property] = slider
	value_label.text = str(slider.value)
	slider.value_changed.connect(func(value: float) -> void:
		player.set(property, value)
		value_label.text = str(value)
	)
	parent.add_child(slider)

func _reset_tuning() -> void:
	for property in sliders:
		sliders[property].value = defaults[property]

func _set_checkpoint(index: int) -> void:
	checkpoint_index = index
	player.spawn_position = STATIONS[index]["spawn"]
	station_picker.select(index)
	checkpoint_label.text = "CHECKPOINT / %02d" % (index + 1)

func _travel_to_station(index: int) -> void:
	_set_checkpoint(index)
	player.reset_player()
	player.camera.reset_smoothing()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("lab_level"):
		get_tree().change_scene_to_file("res://scenes/levels/level_01.tscn")
		return
	if Input.is_action_just_pressed("lab_shaft"):
		_travel_to_station(2)
	if Input.is_action_just_pressed("lab_runway"):
		_travel_to_station(1)
	for i in range(STATIONS.size()):
		if Input.is_action_just_pressed(StringName("lab_zone_%d" % i)):
			_travel_to_station(i)
			break
	# Passing a marked checkpoint on foot changes the local retry point.
	if player.is_on_floor():
		for i in range(STATIONS.size()):
			var at: Vector2 = STATIONS[i]["spawn"]
			if i != checkpoint_index and absf(player.global_position.x - at.x) <= 48.0 and absf(player.global_position.y - at.y) <= 24.0:
				_set_checkpoint(i)
				break
	if Input.is_action_just_pressed("lab_panel"):
		panel.visible = not panel.visible
	telemetry.text = "SPEED %4.0f  |  PEAK %4.0f  |  %s  |  CHAIN x%d  |  WALL x%d / GRIP %d%%  |  AIR JUMP %d/1  |  DASH %s %d/3  |  %s  |  SLIDE %.0f px" % [absf(player.velocity.x), player.peak_speed, ("SLIDE" if player.sliding else ("DUCK" if player.crouched else "GROUND")) if player.is_on_floor() else (player.wall_state if not player.wall_state.is_empty() else ("AIR BRAKE" if player.precision_active else ("DASH JUMP" if player.dash_jump_flight else "AIR"))), player.chain, player.wall_chain, roundi((1.0 - player.wall_fatigue_ratio()) * 100.0), 1 if player.air_jump_available else 0, (("CHARGE %d%%" % roundi(player.dash_charge_ratio * 100.0)) if player.dash_windup_left > 0.0 else (("INVULN / TURN" if player.dash_turn_queued else ("LONG" if player.dash_charged else "SHORT")) if player.is_invulnerable() else ("RECOVER %.2fs" % player.dash_cooldown_left if player.dash_cooldown_left > 0.0 else ("READY" if player.is_on_floor() or player.air_dashes_left > 0 else "SPENT")))), player.air_dashes_left, player.hop_feedback, player.slide_distance] + "\nCOMBAT  " + player.combat.status() + "  |  INPUT %s #%d" % [player.combat_input_feedback, player.combat_input_count]
