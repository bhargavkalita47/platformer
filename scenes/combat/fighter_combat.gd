extends Node2D
## One shared deterministic combat state machine for player, guard and dummy.
const DATA = preload("res://scenes/combat/unarmed_moves.gd")
const GROUP := "combat_fighters"
const DODGE_FRAMES := 20
const DODGE_GROUND_CD := 60
const DODGE_AIR_CD := 120
const GC_SPOT_WINDOW := 18
const GC_DIR_WINDOW := 3
const CHASE_WINDOW := 18
const ATTACK_BUFFER := 6
const MAX_CHARGE := 35
var body: CharacterBody2D
var team: int = 0
var damage: float = 0.0
var facing: float = 1.0
var move_id: String = ""
var move_frame: int = 0
var move_data: Array = []
var hit_targets: Dictionary = {}
var hit_confirmed: bool = false
var hitstun: int = 0
var hitstop: int = 0
var pending_launch := Vector2.ZERO
var has_launch: bool = false
var dodge_left: int = 0
var dodge_age: int = 0
var dodge_cd: int = 0
var dodge_dir := Vector2.ZERO
var dodge_chase: bool = false
var chase_left: int = 0
var chase_dir: float = 1.0
var recovery_used: bool = false
var gravity_cancel: bool = false
var charge_frames: int = 0
var charging: bool = false
var charge_ratio: float = 0.0
var buffer_left: int = 0
var buffer_heavy: bool = false
var buffer_axis: float = 0.0
var buffer_vertical: float = 0.0
var combo_hits: int = 0
var combo_window: int = 0
var debug_hitboxes: bool = false
var disabled: bool = false
var label: String = "READY"
var flash: int = 0
# Lifetime diagnostics; not reset on a fall.
var attack_count: int = 0
var active_count: int = 0
var total_hits: int = 0
var last_attack: String = "—"

func setup(actor: CharacterBody2D, actor_team: int) -> void:
	body = actor
	team = actor_team
	z_index = 2
	add_to_group(GROUP)

func reset() -> void:
	damage = 0.0
	move_id = ""
	move_data.clear()
	hit_targets.clear()
	hitstun = 0
	hitstop = 0
	has_launch = false
	dodge_left = 0
	dodge_cd = 0
	dodge_age = 0
	dodge_chase = false
	chase_left = 0
	recovery_used = false
	gravity_cancel = false
	charging = false
	buffer_left = 0
	combo_hits = 0
	combo_window = 0
	flash = 0
	disabled = false
	label = "READY"
	queue_redraw()

func is_protected() -> bool:
	return disabled or dodge_left > 0

func is_busy() -> bool:
	return not move_id.is_empty() or hitstun > 0 or hitstop > 0 or dodge_left > 0 or charging

func status() -> String:
	return "%s  |  %.0f%%  |  Dodge %s\nLast: %s  ·  Attacks %d  ·  Hits %d" % [label, damage, "READY" if dodge_cd == 0 else "%.1fs" % (float(dodge_cd)/60.0), last_attack, attack_count, total_hits]

func _hurtbox() -> Rect2:
	var collider := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collider != null and collider.shape is RectangleShape2D:
		var size: Vector2 = (collider.shape as RectangleShape2D).size
		return Rect2(collider.global_position - size * 0.5, size)
	return Rect2(body.global_position - Vector2(10,18), Vector2(20,36))

func _attack_rect() -> Rect2:
	var r: Rect2 = move_data[7]
	if facing < 0.0:
		r.position.x = -r.end.x
	return r

func _direction(axis: float, vertical: float) -> Vector2:
	return Vector2(axis,vertical).normalized()

func _start_move(id: String, axis: float, heavy_held: bool, gc: bool) -> bool:
	if id == "recovery" and recovery_used:
		label = "RECOVERY SPENT"
		return false
	if id == "recovery":
		recovery_used = true
	if not is_zero_approx(axis):
		facing = signf(axis)
	move_id = id
	move_data = DATA.MOVES[id].duplicate()
	attack_count += 1
	last_attack = str(move_data[0])
	move_frame = 0
	hit_targets.clear()
	hit_confirmed = false
	gravity_cancel = gc
	charge_frames = 0
	charge_ratio = 0.0
	charging = id.ends_with("heavy") and heavy_held
	dodge_left = 0
	dodge_chase = false
	buffer_left = 0
	label = ("GC / " if gc else "") + str(move_data[0])
	if body.has_method("combat_interrupt_motion"):
		body.call("combat_interrupt_motion")
	return true

func _begin_dodge(dir: Vector2, chase: bool) -> void:
	dodge_dir = dir
	dodge_chase = chase
	dodge_left = DODGE_FRAMES
	dodge_age = 0
	if chase:
		chase_left = 0
		if dodge_dir == Vector2.ZERO:
			dodge_dir = Vector2(chase_dir, 0)
		label = "CHASE DODGE"
	else:
		dodge_cd = DODGE_GROUND_CD if body.is_on_floor() else DODGE_AIR_CD
		label = "SPOT DODGE" if dir == Vector2.ZERO else "DIRECTIONAL DODGE"
	buffer_left = 0
	if body.has_method("combat_interrupt_motion"):
		body.call("combat_interrupt_motion")

func _can_gc(axis: float, vertical: float) -> bool:
	if body.is_on_floor() or dodge_chase:
		return false
	if dodge_dir == Vector2.ZERO:
		return dodge_age <= GC_SPOT_WINDOW
	if dodge_age > GC_DIR_WINDOW:
		return false
	var dir := _direction(axis, vertical)
	return dir != Vector2.ZERO and dir.dot(dodge_dir) > 0.7

func _move(delta: float) -> void:
	body.move_and_slide()
	queue_redraw()

func _gravity(delta: float, ratio: float = 1.0) -> void:
	body.velocity.y = minf(body.velocity.y + 2100.0 * ratio * delta, 1450.0)

func _stop_attack() -> void:
	move_id = ""
	move_data.clear()
	charging = false
	gravity_cancel = false
	label = "READY"

func receive_hit(amount: float, launch: Vector2, stun_frames: int, freeze_frames: int) -> bool:
	if is_protected() or (body.has_method("is_traversal_invulnerable") and bool(body.call("is_traversal_invulnerable"))):
		return false
	damage += amount
	pending_launch = launch
	has_launch = true
	hitstun = maxi(hitstun, stun_frames)
	hitstop = maxi(hitstop, freeze_frames)
	_stop_attack()
	dodge_left = 0
	chase_left = 0
	buffer_left = 0
	combo_hits = 0
	combo_window = 0
	flash = 10
	label = "HITSTUN"
	if body.has_method("combat_interrupt_motion"):
		body.call("combat_interrupt_motion")
	queue_redraw()
	return true

func _resolve_hits() -> void:
	var rect := _attack_rect()
	rect.position += body.global_position
	for node in get_tree().get_nodes_in_group(GROUP):
		if node == self or not is_instance_valid(node) or node.team == team or node.disabled:
			continue
		var key: int = node.get_instance_id()
		if hit_targets.has(key) or not rect.intersects(node._hurtbox()):
			continue
		var force := float(move_data[9]) + float(move_data[10]) * float(node.damage)
		var direction: Vector2 = move_data[8]
		direction.x *= facing
		if move_id == "dheavy":
			direction.x = signf(node.body.global_position.x - body.global_position.x)
		var launch := direction.normalized() * minf(force * (1.0 + charge_ratio * 0.18), 1750.0)
		var dealt := float(move_data[5]) * (1.0 + charge_ratio * 0.12)
		if node.receive_hit(dealt, launch, int(move_data[6]), int(move_data[12])):
			hit_targets[key] = true
			hit_confirmed = true
			hitstop = maxi(hitstop, int(move_data[12]))
			chase_left = CHASE_WINDOW
			chase_dir = signf(node.body.global_position.x - body.global_position.x)
			combo_hits += 1
			total_hits += 1
			combo_window = 55
			flash = 8
			label = str(move_data[0]) + " / HIT"

func tick(delta: float, axis: float, vertical: float, light: bool, heavy: bool, heavy_held: bool, dodge: bool, dodge_held: bool, allow_new: bool = true) -> bool:
	if disabled:
		return false
	var grounded := body.is_on_floor()
	if grounded:
		recovery_used = false
		dodge_cd = mini(dodge_cd, DODGE_GROUND_CD)
	dodge_cd = maxi(0, dodge_cd - 1)
	combo_window = maxi(0, combo_window - 1)
	if combo_window == 0:
		combo_hits = 0
	flash = maxi(0, flash - 1)
	if light or heavy:
		buffer_left = ATTACK_BUFFER
		buffer_heavy = heavy
		buffer_axis = axis
		buffer_vertical = vertical
	if hitstop > 0:
		hitstop -= 1
		queue_redraw()
		return true
	if chase_left > 0 and (move_id.is_empty() or hit_confirmed):
		# Preserve the hit-confirm window until attack recovery has completed.
		if move_id.is_empty():
			chase_left -= 1
	if hitstun > 0:
		if has_launch:
			body.velocity = pending_launch
			has_launch = false
		hitstun -= 1
		_gravity(delta, 0.85)
		body.velocity.x = move_toward(body.velocity.x, 0.0, 120.0 * delta)
		label = "HITSTUN"
		buffer_left = maxi(0, buffer_left - 1)
		_move(delta)
		return true
	if dodge_left > 0:
		if buffer_left > 0 and (dodge_chase or _can_gc(buffer_axis, buffer_vertical)):
			var gc := not dodge_chase
			var id := DATA.select(grounded or gc, buffer_heavy, buffer_axis, buffer_vertical)
			if _start_move(id, buffer_axis, heavy_held, gc):
				return _tick_attack(delta, heavy_held, axis)
		dodge_left -= 1
		dodge_age += 1
		body.velocity = dodge_dir * (820.0 if dodge_chase else 630.0)
		if dodge_left == 0:
			body.velocity *= 0.50
			label = "READY"
		buffer_left = maxi(0, buffer_left - 1)
		_move(delta)
		return true
	if not move_id.is_empty():
		buffer_left = maxi(0, buffer_left - 1)
		return _tick_attack(delta, heavy_held, axis)
	if allow_new and (dodge or dodge_held) and (dodge_cd == 0 or chase_left > 0):
		var dir := _direction(axis, vertical)
		var chase := chase_left > 0 and (is_zero_approx(axis) or axis * chase_dir > 0.0) and vertical <= 0.0
		# Holding dodge through hitstun permits the first legal dodge, but does
		# not auto-repeat during ordinary movement (the caller gates held input).
		if chase or dodge_cd == 0:
			_begin_dodge(dir, chase)
			body.velocity = dodge_dir * (820.0 if chase else 630.0)
			_move(delta)
			return true
	if allow_new and buffer_left > 0:
		var id := DATA.select(grounded, buffer_heavy, buffer_axis, buffer_vertical)
		if _start_move(id, buffer_axis, heavy_held, false):
			return _tick_attack(delta, heavy_held, axis)
		buffer_left = 0
	buffer_left = maxi(0, buffer_left - 1)
	if not is_zero_approx(axis):
		facing = signf(axis)
	if label != "RECOVERY SPENT":
		label = "READY"
	queue_redraw()
	return false

func _tick_attack(delta: float, heavy_held: bool, axis: float) -> bool:
	if charging:
		body.velocity = Vector2.ZERO
		if heavy_held and charge_frames < MAX_CHARGE:
			charge_frames += 1
			charge_ratio = float(charge_frames) / float(MAX_CHARGE)
			label = str(move_data[0]) + " / CHARGE"
			if not gravity_cancel:
				_gravity(delta)
			_move(delta)
			return true
		charging = false
	var start := int(move_data[1])
	var active := int(move_data[2])
	var end := start + active + int(move_data[4] if hit_confirmed else move_data[3])
	if move_frame >= end:
		_stop_attack()
		return false
	var motion: Vector2 = move_data[11]
	var grounded := body.is_on_floor()
	if move_frame < start:
		body.velocity.x = move_toward(body.velocity.x, motion.x * facing * 0.35, 4200.0 * delta)
		if gravity_cancel:
			body.velocity.y = 0.0
		else:
			_gravity(delta, 0.55)
	elif move_frame < start + active:
		if move_frame == start:
			active_count += 1
			body.velocity.x = motion.x * facing
			if move_id == "recovery" or move_id == "pound":
				body.velocity.y = motion.y
		if move_id == "pound":
			body.velocity.y = motion.y
			body.velocity.x = move_toward(body.velocity.x, axis * 125.0, 1400.0 * delta)
		elif move_id == "recovery":
			_gravity(delta, 0.40)
		elif gravity_cancel:
			body.velocity.y = 0.0
		else:
			_gravity(delta, 0.65)
		_resolve_hits()
	else:
		body.velocity.x = move_toward(body.velocity.x, axis * 90.0, 2800.0 * delta)
		_gravity(delta)
		gravity_cancel = false
	_move(delta)
	# Landing a ground pound ends its downward active phase; no floor clipping.
	if move_id == "pound" and move_frame >= start and move_frame < start + active and body.is_on_floor():
		move_frame = start + active
	else:
		move_frame += 1
	return true

func _draw() -> void:
	if body == null or disabled:
		return
	var color := Color("#f4dfae").lerp(Color("#f25b55"), clampf(damage / 180.0, 0.0, 1.0))
	draw_rect(Rect2(-13,-29,26,3), Color("#292330"))
	draw_rect(Rect2(-13,-29,26,3), color)
	if hitstun > 0 or hitstop > 0 and has_launch:
		draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 20, Color(1.0,0.35,0.30,0.7), 1.5, true)
	if dodge_left > 0:
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 24, Color(0.65,0.90,1.0,0.85), 2.0, true)
	if not move_id.is_empty() and not move_data.is_empty():
		var rect := _attack_rect()
		var active := not charging and move_frame >= int(move_data[1]) and move_frame < int(move_data[1]) + int(move_data[2])
		if active:
			var reach := rect.get_center()
			var forceful := move_id.ends_with("heavy") or move_id == "recovery" or move_id == "pound"
			var tint := Color("#ffb66c") if forceful else Color("#fff2cf")
			var origin := Vector2(facing * 5.0, -7.0)
			draw_line(origin, reach, Color(0.22,0.15,0.18,0.85), 8.0, true)
			draw_line(origin, reach, tint, 4.5, true)
			draw_circle(reach, 5.0 if not forceful else 8.0, tint)
			draw_arc(reach, minf(rect.size.x,rect.size.y)*0.60, -1.15, 1.15, 24, tint, 4.0 if forceful else 3.0, true)
			draw_rect(rect, Color(1.0,0.81,0.43,0.18))
		elif charging:
			draw_arc(Vector2.ZERO, 26.0, -PI/2.0, -PI/2.0+TAU*maxf(charge_ratio,0.02), 24, Color("#ffd48b"), 2.0, true)
		if debug_hitboxes:
			draw_rect(rect, Color("#ffb66c") if active else Color(0.6,0.6,0.6,0.5), false, 1.0)
	if debug_hitboxes:
		var hurt := _hurtbox()
		hurt.position -= body.global_position
		draw_rect(hurt, Color("#72e8d7"), false, 1.0)
