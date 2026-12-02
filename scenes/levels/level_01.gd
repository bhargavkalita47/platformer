extends Node2D
## Level 01: a traversal-first opening chapter. World art and collision are separate.
signal level_completed
const PLAYER = preload("res://scenes/lab/lab_player.tscn")
const CombatGuard = preload("res://scenes/combat/combat_guard.gd")
var guards: Array[CharacterBody2D] = []
const PARALLAX = preload("res://scenes/lab/lab_parallax.gd")
const LAB_SCENE := "res://scenes/lab/gameplay_lab.tscn"
const LEVEL_SCENE := "res://scenes/levels/level_01.tscn"
const WIDTH := 8040
const START := Vector2(150, 442)
const END_X := 7800.0
const CHECKPOINTS := [
	{"at": Vector2(2260, 402), "name": "Aqueduct"},
	{"at": Vector2(3830, -98), "name": "The high court"},
	{"at": Vector2(5150, -128), "name": "Broken bridge"},
	{"at": Vector2(7070, 322), "name": "Shrine approach"}
]
const BEATS := [
	{"x": 0, "name": "The waking court", "hint": "A / D to move     Space to jump", "line": "The stones remember what you cannot."},
	{"x": 1190, "name": "The broken aqueduct", "hint": "Jump again in the air  ·  S to slide under the fallen stone", "line": ""},
	{"x": 2280, "name": "The flooded crossing", "hint": "Tap Shift to dash  ·  Hold Shift to charge", "line": ""},
	{"x": 2820, "name": "The ascent", "hint": "Move into a wall to grip  ·  Space to kick  ·  Alternate sides", "line": ""},
	{"x": 4010, "name": "The high ruins", "hint": "Release direction to steady your landing", "line": ""},
	{"x": 5150, "name": "The broken bridge", "hint": "Use a double jump or air dash to cross the breach", "line": ""},
	{"x": 6090, "name": "The descent", "hint": "S while falling to descend faster", "line": ""},
	{"x": 7350, "name": "The sealed shrine", "hint": "", "line": "Something on the other side is waiting."}
]
const ECHO_POS := [Vector2(465, 315), Vector2(3248, 42), Vector2(4700, -349)]
const ECHO_NAMES := ["The first silence", "The forgotten ascent", "The crimson memory"]

var player
var terrain: Array[Dictionary] = []
var art_cache: Dictionary = {}
var missing_art: Array[String] = []
var echo_nodes: Array[Node2D] = []
var shrine_nodes: Array[Node2D] = []
var collected: Array[bool] = [false, false, false]
var active_checkpoint: int = -1
var deaths: int = 0
var elapsed: float = 0.0
var completed: bool = false
var beat: int = -1
var title_label: Label
var hint_label: Label
var story_label: Label
var status_label: Label
var flash_label: Label
var flash_left: float = 0.0
var completion_panel: PanelContainer
var completion_label: Label
var progress: ProgressBar
var start_fade: ColorRect
var art_root: Node2D
var back_root: Node2D
var front_root: Node2D

func _enter_tree() -> void:
	_bind("lab_left", [KEY_A, KEY_LEFT])
	_bind("lab_right", [KEY_D, KEY_RIGHT])
	_bind("lab_jump", [KEY_SPACE, KEY_W, KEY_UP])
	_bind("lab_down", [KEY_S, KEY_DOWN])
	_bind("lab_dash", [KEY_SHIFT])
	_bind("lab_reset", [KEY_R])
	_bind("lab_level", [KEY_L])
	_bind("level_continue", [KEY_ENTER])

func _bind(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#171622"))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	back_root = Node2D.new()
	back_root.name = "BackgroundSetPieces"
	back_root.z_index = -3
	add_child(back_root)
	art_root = Node2D.new()
	art_root.name = "WorldProps"
	art_root.z_index = 1
	add_child(art_root)
	front_root = Node2D.new()
	front_root.name = "InteractiveMarkers"
	front_root.z_index = 2
	add_child(front_root)
	_build_route()
	_build_environment()
	_build_markers()
	player = PLAYER.instantiate()
	player.position = START
	player.z_index = 5
	player.custom_fall_limit = 730.0
	add_child(player)
	player.respawned.connect(_on_respawn)
	_spawn_guard(Vector2(1440,442), 130.0)
	_spawn_guard(Vector2(3690,-98), 115.0)
	_spawn_guard(Vector2(7670,442), 110.0)
	var camera := player.get_node("Camera2D") as Camera2D
	camera.limit_left = 0
	camera.limit_right = WIDTH
	camera.limit_top = -690
	camera.limit_bottom = 760
	camera.reset_smoothing()
	var backdrop := PARALLAX.new()
	if backdrop.configure(camera):
		var canvas := CanvasLayer.new()
		canvas.layer = -1
		add_child(canvas)
		canvas.add_child(backdrop)
	else:
		backdrop.free()
		push_error("Level 01: missing parallax textures")
	_build_ui()
	_validate_route()
	queue_redraw()

func _spawn_guard(at: Vector2, radius: float) -> void:
	var guard := CombatGuard.new()
	guard.position = at
	guard.leash = radius
	guard.target = player
	guard.z_index = 4
	add_child(guard)
	guards.append(guard)

func _build_route() -> void:
	# 1. A safe first room. The small pit can be walked into and jumped out of.
	_solid(Rect2(0, 460, 760, 240))
	_solid(Rect2(760, 400, 120, 300))
	_solid(Rect2(880, 460, 200, 240))
	_solid(Rect2(1080, 525, 120, 175))
	_solid(Rect2(1200, 460, 480, 240))
	_solid(Rect2(390, 350, 150, 24), "ledge")
	# 2. The aqueduct: practice a larger gap with a low catch ledge, then sliding.
	_solid(Rect2(1750, 540, 90, 24), "ledge")
	_solid(Rect2(1900, 420, 420, 280))
	_solid(Rect2(2010, 325, 170, 70), "roof")
	# 3. A wider breach. The low island is a forgiving two-jump alternative.
	_solid(Rect2(2440, 490, 100, 26), "ledge")
	_solid(Rect2(2640, 390, 710, 310))
	# 4. Wall ascent: 110 px inside spacing, wide tops, open entry and a side stair.
	_solid(Rect2(2910, 280, 105, 22), "ledge")
	_solid(Rect2(3030, 180, 65, 22), "ledge")
	_solid(Rect2(3100, 70, 140, 220), "wall")
	_solid(Rect2(3350, -80, 160, 780), "wall")
	_solid(Rect2(3510, -80, 500, 780))
	# 5. An elevated rhythm section; optional upper discovery and low rescue ledges.
	_solid(Rect2(4120, 15, 70, 24), "ledge")
	_solid(Rect2(4270, -130, 210, 830))
	_solid(Rect2(4510, -30, 60, 24), "ledge")
	_solid(Rect2(4600, -210, 200, 910))
	_solid(Rect2(4640, -315, 120, 22), "ledge")
	_solid(Rect2(4960, -110, 390, 810))
	# 6. The main crossing: a broad breach, or a safer lower route.
	_solid(Rect2(5480, 10, 90, 24), "ledge")
	_solid(Rect2(5620, -40, 80, 24), "ledge")
	_solid(Rect2(5740, -80, 360, 780))
	# 7. Release tension: descending terraces lead to the last quiet shrine.
	_solid(Rect2(6240, 60, 210, 640))
	_solid(Rect2(6590, 190, 210, 510))
	_solid(Rect2(6940, 340, 280, 360))
	_solid(Rect2(7350, 460, 690, 240))
	# World boundaries, invisible and outside the intended route.
	_collision(Rect2(-32, -900, 32, 1660))
	_collision(Rect2(WIDTH, -900, 32, 1660))

func _collision(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var hit := CollisionShape2D.new()
	hit.shape = shape
	body.add_child(hit)
	add_child(body)

func _solid(rect: Rect2, kind: String = "ground") -> void:
	terrain.append({"rect": rect, "kind": kind})
	_collision(rect)

func _texture(path: String) -> Texture2D:
	if art_cache.has(path):
		return art_cache[path] as Texture2D
	if not ResourceLoader.exists("res://" + path, "Texture2D"):
		if not missing_art.has(path):
			missing_art.append(path)
		return null
	var original := load("res://" + path) as Texture2D
	if original == null:
		return null
	# Trim transparent padding once, preserving original pixels and aspect.
	var pixels := original.get_image()
	if pixels != null:
		if pixels.is_compressed():
			pixels.decompress()
		if not pixels.is_compressed():
			var used := pixels.get_used_rect()
			if used.size.x > 0 and used.size.y > 0 and used.size != pixels.get_size():
				var atlas := AtlasTexture.new()
				atlas.atlas = original
				atlas.region = Rect2(used)
				atlas.filter_clip = true
				art_cache[path] = atlas
				return atlas
	art_cache[path] = original
	return original

func _draw() -> void:
	# Authored solid geometry; paint masonry in courses rather than stretching
	# one texture over a whole cliff. The top rim always matches the collision.
	var masonry := [
		"architecture/001_stone_block.png",
		"architecture/002_stone_block_variant.png",
		"architecture/011_stone_block_02.png",
		"architecture/012_stone_block_03.png"
	]
	var caps := [
		"architecture/003_moss_block.png",
		"architecture/004_moss_block_variant.png",
		"architecture/014_moss_block_02.png"
	]
	var ledges := ["props/014_moss_ledge.png", "props/015_moss_ledge_variant.png", "set_pieces/067_moss_ledge.png"]
	for entry in terrain:
		var r: Rect2 = entry["rect"]
		var kind: String = entry["kind"]
		draw_rect(r, Color("#33303b"))
		if kind == "ledge":
			var ledge := _texture(ledges[posmod(roundi(r.position.x), ledges.size())])
			if ledge != null:
				draw_texture_rect(ledge, r, false)
		else:
			var cols := maxi(1, ceili(r.size.x / 76.0))
			var rows := maxi(1, ceili(r.size.y / 76.0))
			var cell := Vector2(r.size.x / float(cols), r.size.y / float(rows))
			for row in range(rows):
				for col in range(cols):
					var variant := posmod(roundi(r.position.x) + row * 13 + col * 7, masonry.size())
					var file: String = caps[posmod(variant + col, caps.size())] if row == 0 and kind != "roof" else masonry[variant]
					var tex := _texture(file)
					var tint := Color(0.97, 0.96, 0.97) if row == 0 else Color(0.64, 0.62, 0.70).lerp(Color(0.86, 0.85, 0.89), 1.0 - minf(float(row) / 7.0, 1.0))
					if tex != null:
						draw_texture_rect(tex, Rect2(r.position + Vector2(col, row) * cell, cell + Vector2(0.3, 0.3)), false, tint)
		# Readable but subdued walkable contour; no greybox labels.
		draw_line(r.position, r.position + Vector2(r.size.x, 0), Color("#b0a590"), 1.5)

func _prop(path: String, at: Vector2, bounds: Vector2, parent: Node2D, tint: Color = Color.WHITE, flip: bool = false) -> Sprite2D:
	var tex := _texture(path)
	if tex == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = tex
	var source := tex.get_size()
	var factor := minf(bounds.x / source.x, bounds.y / source.y)
	sprite.scale = Vector2.ONE * factor
	sprite.position = at - Vector2(0.0, source.y * factor * 0.5)
	sprite.modulate = tint
	sprite.flip_h = flip
	parent.add_child(sprite)
	return sprite

func _build_environment() -> void:
	var distant := Color(0.78, 0.73, 0.83, 0.88)
	var pale := Color(0.86, 0.82, 0.90, 0.94)
	# Each room has an identifiable landmark and a coherent material vocabulary.
	_prop("set_pieces/001_sunset_gateway.png", Vector2(235, 460), Vector2(420, 430), back_root, distant)
	_prop("foliage_water/001_ancient_crimson_tree.png", Vector2(625, 460), Vector2(340, 350), back_root, pale)
	_prop("props/035_hooded_statue.png", Vector2(94, 460), Vector2(88, 148), art_root)
	_prop("architecture/030_broken_column.png", Vector2(650, 460), Vector2(65, 120), back_root, pale)
	_prop("props/027_lantern_post.png", Vector2(1010, 460), Vector2(52, 116), art_root)
	_prop("set_pieces/002_ruined_aqueduct.png", Vector2(1550, 460), Vector2(620, 340), back_root, distant)
	_prop("foliage_water/045_wide_waterfall.png", Vector2(1780, 700), Vector2(190, 320), back_root, distant)
	_prop("architecture/049_crescent_banner.png", Vector2(2095, 325), Vector2(76, 145), back_root)
	_prop("set_pieces/003_cascading_waterfalls.png", Vector2(2485, 700), Vector2(490, 470), back_root, distant)
	_prop("props/066_arrow_sign.png", Vector2(2810, 390), Vector2(64, 80), art_root)
	_prop("architecture/035_ivy_wall.png", Vector2(3170, 290), Vector2(120, 220), back_root, pale)
	_prop("foliage_water/020_red_vine.png", Vector2(3165, 218), Vector2(40, 140), art_root)
	_prop("set_pieces/004_colossal_stone_head.png", Vector2(3700, -80), Vector2(390, 340), back_root, distant)
	_prop("set_pieces/006_broken_ring_gate.png", Vector2(3910, -80), Vector2(240, 245), back_root, pale)
	_prop("set_pieces/010_floating_ruins.png", Vector2(4370, -130), Vector2(430, 310), back_root, distant)
	_prop("architecture/060_crimson_tree.png", Vector2(4690, -210), Vector2(185, 235), back_root, pale)
	_prop("props/038_ring_monument.png", Vector2(5265, -110), Vector2(105, 150), back_root, pale)
	_prop("set_pieces/009_banner_aqueduct.png", Vector2(5520, 570), Vector2(650, 410), back_root, distant)
	_prop("foliage_water/046_waterfall.png", Vector2(5540, 700), Vector2(110, 500), back_root, distant)
	_prop("props/023_crescent_banner.png", Vector2(5900, -80), Vector2(80, 160), back_root, pale)
	_prop("props/037_winged_statue.png", Vector2(6360, 60), Vector2(125, 150), back_root, pale)
	_prop("foliage_water/002_crimson_tree.png", Vector2(6680, 190), Vector2(190, 200), back_root, pale)
	_prop("set_pieces/005_lantern_shrine.png", Vector2(7050, 340), Vector2(230, 230), back_root, pale)
	_prop("set_pieces/008_glowing_temple_door.png", Vector2(END_X, 460), Vector2(290, 370), back_root)
	_prop("props/027_lantern_post.png", Vector2(7540, 460), Vector2(52, 110), art_root)
	_prop("props/028_lantern_post_variant.png", Vector2(7970, 460), Vector2(52, 110), art_root)
	# Hand-spaced surface accents. Keep jump edges and the slide passage clear.
	for at in [Vector2(310,460), Vector2(700,460), Vector2(930,460), Vector2(1340,460), Vector2(1620,460), Vector2(1945,420), Vector2(2690,390), Vector2(2880,390), Vector2(3580,-80), Vector2(3970,-80), Vector2(4305,-130), Vector2(4765,-210), Vector2(4990,-110), Vector2(5310,-110), Vector2(5780,-80), Vector2(6060,-80), Vector2(6280,60), Vector2(6745,190), Vector2(6990,340), Vector2(7385,460), Vector2(7670,460)]:
		var plant := "architecture/074_red_fern.png" if int(at.x) % 3 == 0 else "foliage_water/025_grass_patch.png"
		_prop(plant, at, Vector2(55, 33), art_root, Color(0.91, 0.90, 0.94))
	for at in [Vector2(580,460), Vector2(1460,460), Vector2(2745,390), Vector2(3600,-80), Vector2(5060,-110), Vector2(6010,-80), Vector2(6645,190), Vector2(7480,460)]:
		_prop("props/067_moss_rocks.png", at, Vector2(66, 35), art_root, pale)
	_prop("props/060_decorated_urn.png", Vector2(7690, 460), Vector2(36, 46), art_root)

func _build_markers() -> void:
	for cp in CHECKPOINTS:
		var at: Vector2 = cp["at"]
		var node := Node2D.new()
		node.position = at + Vector2(0,18)
		front_root.add_child(node)
		_prop("props/043_halo_crystal_pedestal.png", Vector2.ZERO, Vector2(55, 73), node)
		var light := Polygon2D.new()
		light.polygon = PackedVector2Array([Vector2(0,-94),Vector2(5,-86),Vector2(0,-78),Vector2(-5,-86)])
		light.color = Color("#e8b775")
		node.add_child(light)
		shrine_nodes.append(node)
		node.modulate = Color(0.70, 0.70, 0.82)
	for at in ECHO_POS:
		var node := Node2D.new()
		node.position = at
		front_root.add_child(node)
		var diamond := Polygon2D.new()
		diamond.polygon = PackedVector2Array([Vector2(0,-11), Vector2(7,0), Vector2(0,11), Vector2(-7,0)])
		diamond.color = Color("#ffe2a4")
		node.add_child(diamond)
		var outer := Line2D.new()
		outer.points = PackedVector2Array([Vector2(0,-17),Vector2(12,0),Vector2(0,17),Vector2(-12,0),Vector2(0,-17)])
		outer.width = 1.0
		outer.default_color = Color(0.95,0.7,0.40,0.7)
		node.add_child(outer)
		echo_nodes.append(node)

func _label(parent: Control, value: String, size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("#171622"))
	label.add_theme_constant_override("outline_size", 5)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)
	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(hud)
	var left := VBoxContainer.new()
	left.position = Vector2(24, 18)
	left.add_theme_constant_override("separation", 3)
	hud.add_child(left)
	_label(left, "CHAPTER I  /  DUSK RUINS", 12, Color("#d4ae82"))
	title_label = _label(left, "", 23)
	hint_label = _label(left, "", 14, Color("#e4d8c4"))
	story_label = _label(left, "", 14, Color("#d4ae82"))
	var right := VBoxContainer.new()
	hud.add_child(right)
	right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	right.offset_left = -300
	right.offset_top = 18
	right.offset_right = -24
	right.alignment = BoxContainer.ALIGNMENT_END
	status_label = _label(right, "", 13, Color("#e6daca"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var help := _label(right, "J/LMB light  ·  K/RMB heavy  ·  Ctrl dodge\nR checkpoint  ·  L lab  ·  F3 hitboxes", 12, Color("#b9b4ba"))
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progress = ProgressBar.new()
	progress.show_percentage = false
	progress.max_value = END_X
	progress.custom_minimum_size = Vector2(180, 4)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.06, 0.09, 0.7)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#d3a46c")
	progress.add_theme_stylebox_override("background", bg)
	progress.add_theme_stylebox_override("fill", fill)
	right.add_child(progress)
	flash_label = _label(hud, "", 17, Color("#ffe0ad"))
	flash_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	flash_label.offset_left = -240
	flash_label.offset_right = 240
	flash_label.offset_top = -70
	flash_label.offset_bottom = -25
	flash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	completion_panel = PanelContainer.new()
	hud.add_child(completion_panel)
	completion_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	completion_panel.offset_left = -220
	completion_panel.offset_right = 220
	completion_panel.offset_top = -115
	completion_panel.offset_bottom = 115
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075,0.065,0.10,0.94)
	style.set_corner_radius_all(8)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	completion_panel.add_theme_stylebox_override("panel", style)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	completion_panel.add_child(content)
	var heading := _label(content, "THE SEALED SHRINE", 26, Color("#ffe0ad"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	completion_label = _label(content, "", 16)
	completion_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var prompt := _label(content, "Enter  —  replay     ·     L  —  movement lab", 13, Color("#d4ae82"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	completion_panel.hide()
	start_fade = ColorRect.new()
	start_fade.color = Color("#171622")
	start_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(start_fade)
	start_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	create_tween().tween_property(start_fade, "modulate:a", 0.0, 0.85)
	_update_beat(0)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if Input.is_action_just_pressed("lab_level"):
		get_tree().change_scene_to_file(LAB_SCENE)
		return
	if completed:
		if Input.is_action_just_pressed("level_continue"):
			get_tree().change_scene_to_file(LEVEL_SCENE)
		return
	elapsed += delta
	var at: Vector2 = player.global_position
	var next_beat := 0
	for i in range(BEATS.size()):
		if at.x >= float(BEATS[i]["x"]):
			next_beat = i
	if next_beat != beat:
		_update_beat(next_beat)
	for i in range(CHECKPOINTS.size()):
		var cp: Vector2 = CHECKPOINTS[i]["at"]
		if i > active_checkpoint and player.is_on_floor() and absf(at.x-cp.x) <= 85.0 and absf(at.y-cp.y) <= 24.0:
			active_checkpoint = i
			player.spawn_position = cp
			shrine_nodes[i].modulate = Color(1.0, 0.92, 0.71)
			_flash("Rest point  /  " + str(CHECKPOINTS[i]["name"]))
	for i in range(ECHO_POS.size()):
		if not collected[i]:
			echo_nodes[i].position.y = ECHO_POS[i].y + sin(elapsed * 2.8 + float(i)) * 4.0
			if at.distance_to(echo_nodes[i].position) <= 29.0:
				collected[i] = true
				echo_nodes[i].hide()
				_flash("Echo recovered  /  " + ECHO_NAMES[i])
	if flash_left > 0.0:
		flash_left = maxf(0.0, flash_left - delta)
		flash_label.modulate.a = minf(1.0, flash_left * 2.0)
	progress.value = maxf(progress.value, at.x)
	status_label.text = "ECHOES  %d/3   ·   FALLS  %d\n%s" % [_echo_count(), deaths, player.combat.status()] + "\nINPUT %s #%d" % [player.combat_input_feedback, player.combat_input_count]
	if at.x >= END_X - 35.0 and at.x <= END_X + 60.0 and player.is_on_floor() and absf(at.y - 442.0) <= 28.0:
		_complete()

func _update_beat(index: int) -> void:
	beat = index
	title_label.text = BEATS[index]["name"]
	hint_label.text = BEATS[index]["hint"]
	story_label.text = BEATS[index]["line"]

func _flash(value: String) -> void:
	flash_label.text = value
	flash_label.modulate.a = 1.0
	flash_left = 2.4

func _on_respawn() -> void:
	if completed:
		return
	deaths += 1
	for guard in guards:
		if is_instance_valid(guard) and not guard.defeated:
			guard.restore()
	_flash("The ruins remember  /  returned to last rest point")

func _echo_count() -> int:
	var count := 0
	for found in collected:
		if found:
			count += 1
	return count

func _complete() -> void:
	completed = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	hint_label.text = ""
	story_label.text = ""
	completion_label.text = "Chapter I complete\n\nEchoes recovered  %d / 3\nFalls / resets  %d     ·     Time  %d:%02d" % [_echo_count(), deaths, floori(elapsed / 60.0), floori(fmod(elapsed, 60.0))]
	completion_panel.show()
	level_completed.emit()

func _validate_route() -> void:
	# Startup checks used by the existing headless CI smoke test.
	var spawn_points: Array[Vector2] = [START]
	for cp in CHECKPOINTS:
		spawn_points.append(cp["at"])
	for at in spawn_points:
		var supported := false
		for item in terrain:
			var r: Rect2 = item["rect"]
			if at.x >= r.position.x + 10.0 and at.x <= r.end.x - 10.0 and absf(at.y + 18.0 - r.position.y) <= 0.5:
				supported = true
		if not supported:
			push_error("Level 01: unsupported checkpoint at " + str(at))
	if not missing_art.is_empty():
		push_error("Level 01: missing assets " + str(missing_art))
