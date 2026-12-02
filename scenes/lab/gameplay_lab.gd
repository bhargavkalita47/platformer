extends Node2D

const PlayerScene = preload("res://scenes/lab/lab_player.tscn")
const WORLD_WIDTH = 7800
const FLOOR_Y = 460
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
	_build_ui()
	queue_redraw()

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
	_platform(Rect2(7800, -1100, 30, 1650))
	# A separate vertical station, with 230 px between the climbable inner faces.
	_platform(Rect2(6980, -700, 70, 1160))
	_platform(Rect2(7280, -850, 70, 1310))
	_world_label("09 / WALL SHAFT", Vector2(7070, 405))
	_world_label("MOVE INTO WALL", Vector2(7070, 370))
	_world_label("SPACE TO KICK", Vector2(7070, 345))
	_world_label("SUMMIT", Vector2(7380, -900))
	_world_label("01 / MOVEMENT", Vector2(72, 405))
	_world_label("02 / JUMP HEIGHT", Vector2(310, 245))
	_world_label("03 / GAP 85", Vector2(790, 415))
	_world_label("04 / GAP 105", Vector2(1260, 415))
	_world_label("05 / GAP 125", Vector2(1660, 415))
	_world_label("06 / ASCENT", Vector2(1840, 215))
	_world_label("07 / MOMENTUM RUNWAY — TIME JUMP ON LANDING", Vector2(2660, 405))
	_world_label("08 / MAXIMUM SPEED TEST", Vector2(5100, 405))
	_platform(Rect2(6250, 408, 160, 28))
	_world_label("10 / LOW CLEARANCE — SLIDE OR DUCK", Vector2(6050, 375))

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
	for x in range(0, WORLD_WIDTH, 40):
		draw_line(Vector2(x, -1100), Vector2(x, 590), Color(0.35, 0.5, 0.55, 0.10))
	for y in range(-1100, 590, 40):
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
	title.text = "GAMEPLAY LAB / 22 — VARIABLE DASH & TURN"
	title.add_theme_font_size_override("font_size", 20)
	root.add_child(title)
	var help := Label.new()
	help.position = Vector2(18, 42)
	help.text = "A/D move & air strafe · Space/W/Up jump · S duck/slide/fast-fall · Shift tap/hold dash · G shaft · T runway · R reset"
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color("#a6bac2"))
	root.add_child(help)
	telemetry = Label.new()
	telemetry.position = Vector2(18, 64)
	telemetry.add_theme_font_size_override("font_size", 13)
	root.add_child(telemetry)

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
	_add_slider(list, "max_speed", "Run speed", 120, 850, 5)
	_add_slider(list, "acceleration", "Acceleration", 400, 20000, 100)
	_add_slider(list, "braking", "Ground braking", 400, 24000, 100)
	_add_slider(list, "air_acceleration", "Air acceleration", 500, 15000, 100)
	_add_slider(list, "air_turn_acceleration", "Air turn strength", 500, 20000, 100)
	_add_slider(list, "precision_braking", "Landing brake", 1000, 24000, 100)
	_add_slider(list, "ground_dash_speed", "Ground dash speed", 600, 1800, 10)
	_add_slider(list, "air_dash_speed", "Air dash speed", 600, 1800, 10)
	_add_slider(list, "ground_dash_duration", "Ground dash time (s)", 0.05, 0.30, 0.01)
	_add_slider(list, "air_dash_duration", "Air dash time (s)", 0.05, 0.30, 0.01)
	_add_slider(list, "ground_dash_hold_bonus", "Ground hold extra (s)", 0, 0.25, 0.01)
	_add_slider(list, "air_dash_hold_bonus", "Air hold extra (s)", 0, 0.25, 0.01)
	_add_slider(list, "dash_cooldown", "Dash cooldown (s)", 0.10, 1.0, 0.01)
	_add_slider(list, "slide_friction", "Slide friction", 300, 2200, 25)
	_add_slider(list, "jump_speed", "Base jump strength", 250, 1400, 5)
	_add_slider(list, "wall_jump_speed", "Wall jump strength", 400, 1400, 5)
	_add_slider(list, "wall_climb_speed", "Wall climb speed", 100, 700, 5)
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

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("lab_shaft"):
		player.reset_player()
		player.global_position = Vector2(7165, FLOOR_Y - 18)
		player.camera.reset_smoothing()
	if Input.is_action_just_pressed("lab_runway"):
		player.reset_player()
		player.global_position = Vector2(2700, FLOOR_Y - 18)
		player.camera.reset_smoothing()
	if Input.is_action_just_pressed("lab_panel"):
		panel.visible = not panel.visible
	telemetry.text = "SPEED %4.0f  |  PEAK %4.0f  |  %s  |  CHAIN x%d  |  WALL x%d  |  AIR JUMP %d/1  |  DASH %s  |  %s  |  SLIDE %.0f px" % [absf(player.velocity.x), player.peak_speed, ("SLIDE" if player.sliding else ("DUCK" if player.crouched else "GROUND")) if player.is_on_floor() else (player.wall_state if not player.wall_state.is_empty() else ("AIR BRAKE" if player.precision_active else "AIR")), player.chain, player.wall_chain, 1 if player.air_jump_available else 0, ("INVULN / TURN" if player.dash_turn_queued else "INVULN") if player.is_invulnerable() else ("COOLDOWN" if player.dash_cooldown_left > 0.0 else ("READY" if player.is_on_floor() or player.air_dash_available else "SPENT")), player.hop_feedback, player.slide_distance]
