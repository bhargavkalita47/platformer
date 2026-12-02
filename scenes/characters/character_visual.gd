extends Node2D
## Presentation only. No animation event changes physics, attacks or collision.
const CLIPS := {
	"idle": 7, "run": 8, "jump": 5, "fall": 2, "land": 1,
	"ground_dash": 8, "air_dash": 8, "ground_dodge": 8,
	"wall_hug_slide": 5, "wall_kick": 3,
	"light_attack_chain": 8, "heavy_attack_chain": 8,
	"guard": 2, "hurt_knockback": 3, "death": 2, "recover": 1
}
const DISPLAY_HEIGHT := 54.0
var actor
var sprite: Sprite2D
var clips: Dictionary = {}
var pivots: Dictionary = {}
var source_sizes: Dictionary = {}
var image_scale: float = 1.0
var ready_to_draw: bool = false
var frame_count: int = 0
var state: String = ""
var frame_index: int = 0
var clock: float = 0.0
var grounded_last: bool = false
var land_left: float = 0.0
var recover_left: float = 0.0
var last_attack_clip: String = ""
var last_attack_frame: int = -1

func setup(player: CharacterBody2D) -> void:
	actor = player
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite = Sprite2D.new()
	sprite.name = "CharacterFrame"
	sprite.centered = false
	add_child(sprite)
	var idle_heights: Array[float] = []
	for clip in CLIPS:
		var textures: Array[Texture2D] = []
		var centers: Array[float] = []
		var bottoms: Array[float] = []
		var widths: Array[float] = []
		var heights: Array[float] = []
		for i in range(int(CLIPS[clip])):
			var path := "res://%s/%02d.png" % [clip, i]
			if not ResourceLoader.exists(path, "Texture2D"):
				push_error("Missing character animation frame: " + path)
				return
			var tex := load(path) as Texture2D
			if tex == null:
				push_error("Invalid character animation frame: " + path)
				return
			textures.append(tex)
			frame_count += 1
			var size := tex.get_size()
			var rect := Rect2(Vector2.ZERO, size)
			var pixels := tex.get_image()
			if pixels != null:
				if pixels.is_compressed():
					pixels.decompress()
				if not pixels.is_compressed():
					var used := pixels.get_used_rect()
					if used.size.x > 0 and used.size.y > 0:
						rect = Rect2(used)
			centers.append(rect.get_center().x)
			bottoms.append(rect.end.y)
			widths.append(size.x)
			heights.append(size.y)
			if clip == "idle":
				idle_heights.append(rect.size.y)
		clips[clip] = textures
		# A single stable anchor per clip, not a per-frame trim or rescale.
		pivots[clip] = Vector2(_median(centers), _median(bottoms))
		source_sizes[clip] = Vector2(_median(widths), _median(heights))
	image_scale = DISPLAY_HEIGHT / maxf(_median(idle_heights), 1.0)
	ready_to_draw = true
	_show_frame("idle", 0, 1.0)

func _median(values: Array[float]) -> float:
	values.sort()
	return values[values.size() / 2]

func _show_frame(clip: String, index: int, direction: float, low_pose: bool = false) -> void:
	var frames: Array = clips[clip]
	frame_index = clampi(index, 0, frames.size() - 1)
	var tex: Texture2D = frames[frame_index]
	var reference: Vector2 = source_sizes[clip]
	var pivot: Vector2 = pivots[clip]
	var size := tex.get_size()
	# If the source canvases vary, use the clip anchor relative to the canvas.
	pivot *= size / reference
	var flip := -1.0 if direction < 0.0 else 1.0
	var factor := Vector2(image_scale * flip, image_scale)
	if low_pose:
		factor.y *= 0.5
	sprite.texture = tex
	sprite.scale = factor
	sprite.position = Vector2(-pivot.x * factor.x, 18.0 - pivot.y * factor.y)

func _set_state(next: String) -> void:
	if next != state:
		state = next
		clock = 0.0

func _loop_frame(clip: String, fps: float) -> int:
	return posmod(floori(clock * fps), int(CLIPS[clip]))

func _once_frame(clip: String, fps: float) -> int:
	return mini(floori(clock * fps), int(CLIPS[clip]) - 1)

func _phase_frame(progress: float, count: int) -> int:
	return clampi(floori(clampf(progress, 0.0, 0.9999) * float(count)), 0, count - 1)

func _attack_frame() -> int:
	var data: Array = actor.combat.move_data
	if data.is_empty():
		return 0
	if actor.combat.charging:
		return mini(2, floori(float(actor.combat.charge_ratio) * 3.0))
	var start: int = int(data[1])
	var active: int = int(data[2])
	var recovery: int = int(data[4] if actor.combat.hit_confirmed else data[3])
	var tick: int = maxi(0, int(actor.combat.move_frame) - 1)
	# Eight supplied frames: three anticipation, three strike, two recovery.
	if tick < start:
		return _phase_frame(float(tick) / float(maxi(start, 1)), 3)
	if tick < start + active:
		return 3 + _phase_frame(float(tick - start) / float(maxi(active, 1)), 3)
	return 6 + _phase_frame(float(tick - start - active) / float(maxi(recovery, 1)), 2)

func _process(delta: float) -> void:
	if not ready_to_draw or not is_instance_valid(actor):
		return
	var grounded: bool = actor.is_on_floor()
	if grounded and not grounded_last:
		land_left = 0.09
	grounded_last = grounded
	land_left = maxf(0.0, land_left - delta)
	recover_left = maxf(0.0, recover_left - delta)
	var direction: float = actor.facing
	var next := "idle"
	var speed: float = absf(actor.velocity.x)
	var low_pose := false
	var combat = actor.combat
	if combat.hitstun > 0 or (combat.hitstop > 0 and combat.has_launch):
		next = "hurt_knockback"
	elif not combat.move_id.is_empty():
		var heavy: bool = combat.move_id.ends_with("heavy") or combat.move_id == "recovery" or combat.move_id == "pound"
		next = "heavy_attack_chain" if heavy else "light_attack_chain"
		direction = combat.facing
	elif combat.dodge_left > 0:
		next = "guard" if combat.dodge_dir == Vector2.ZERO and combat.dodge_age < 4 else "ground_dodge"
		if absf(combat.dodge_dir.x) > 0.1:
			direction = signf(combat.dodge_dir.x)
	elif actor.dash_windup_left > 0.0 or actor.dash_left > 0.0:
		next = "air_dash" if actor.dash_in_air else "ground_dash"
		direction = actor.dash_direction
	elif actor.crouched:
		next = "ground_dodge" if actor.sliding else "guard"
		low_pose = true
	elif not grounded and actor.wall_side != 0:
		next = "wall_hug_slide"
		direction = float(actor.wall_side)
	elif not grounded and actor.wall_lock_left > 0.0:
		next = "wall_kick"
	elif not grounded:
		next = "jump" if actor.velocity.y < 0.0 else "fall"
	elif recover_left > 0.0 and speed < 35.0:
		next = "recover"
	elif land_left > 0.0 and speed < 180.0:
		next = "land"
	elif speed > 25.0:
		next = "run"
	_set_state(next)
	if combat.hitstop <= 0:
		clock += delta
	var index := 0
	match state:
		"idle":
			index = _loop_frame(state, 7.0)
		"run":
			index = _loop_frame(state, lerpf(6.0, 19.0, clampf(speed / maxf(float(actor.max_speed), 1.0), 0.0, 1.5) / 1.5))
		"jump":
			index = _once_frame(state, 18.0)
		"fall":
			index = _loop_frame(state, 6.0)
		"wall_hug_slide":
			index = _loop_frame(state, 10.0)
		"wall_kick":
			index = _once_frame(state, 22.0)
		"ground_dash", "air_dash":
			if actor.dash_windup_left > 0.0:
				index = _phase_frame(float(actor.dash_charge_ratio), 3)
			else:
				index = 3 + _phase_frame(float(actor.dash_elapsed) / maxf(float(actor.dash_max_time if actor.dash_charged else actor.dash_min_time), 0.001), 5)
		"ground_dodge":
			index = 3 if low_pose else _phase_frame(float(combat.dodge_age) / 20.0, 8)
		"guard":
			index = 1 if low_pose else _once_frame(state, 12.0)
		"light_attack_chain", "heavy_attack_chain":
			index = _attack_frame()
			last_attack_clip = state
			last_attack_frame = index
		"hurt_knockback":
			index = _once_frame(state, 12.0)
	_show_frame(state, index, direction, low_pose)
	sprite.modulate = Color(1.0, 0.78, 0.76) if combat.hitstun > 0 else Color.WHITE
	# Browser regression verifies loaded art and actual selected animation.
	if actor.web_mouse != null:
		actor.web_mouse.spriteReady = ready_to_draw
		actor.web_mouse.spriteFrameCount = frame_count
		actor.web_mouse.spriteState = state
		actor.web_mouse.spriteFrame = frame_index
		actor.web_mouse.lastAttackSprite = last_attack_clip
		actor.web_mouse.lastAttackSpriteFrame = last_attack_frame

func on_respawn(old_position: Vector2) -> void:
	if not ready_to_draw:
		return
	recover_left = 0.18
	land_left = 0.0
	state = ""
	clock = 0.0
	# Brief death afterimage at the old position; never delays the reset.
	if old_position.distance_to(actor.global_position) < 2.0:
		return
	var ghost := Sprite2D.new()
	ghost.centered = false
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames: Array = clips["death"]
	ghost.texture = frames[0]
	ghost.scale = Vector2.ONE * image_scale
	var pivot: Vector2 = pivots["death"]
	ghost.position = old_position + Vector2(-pivot.x * image_scale, 18.0 - pivot.y * image_scale)
	ghost.z_index = 6
	actor.get_parent().add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_interval(0.08)
	tween.tween_callback(func(): ghost.texture = frames[1])
	tween.tween_property(ghost, "modulate:a", 0.0, 0.18)
	tween.tween_callback(ghost.queue_free)
