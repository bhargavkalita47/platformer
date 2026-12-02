extends CharacterBody2D

signal respawned
const CombatSystem = preload("res://scenes/combat/fighter_combat.gd")
const CharacterVisual = preload("res://scenes/characters/character_visual.gd")
var character_visual
var combat
var dodge_after_stun: bool = false
var mouse_light_queued: bool = false
var mouse_heavy_queued: bool = false
var mouse_left_previous: bool = false
var mouse_right_previous: bool = false
var combat_input_feedback: String = "—"
var combat_input_count: int = 0
var web_mouse: JavaScriptObject
var web_light_seen: int = 0
var web_heavy_seen: int = 0
@export var custom_fall_limit: float = 0.0

@export var max_speed: float = 600.0
@export var camera_intensity: float = 0.5
@export var acceleration: float = 5000.0
@export var braking: float = 6000.0
@export var air_acceleration: float = 7200.0
@export var air_turn_acceleration: float = 12000.0
@export var air_braking: float = 650.0
@export var dash_jump_height_ratio: float = 0.78
@export var fast_fall_speed: float = 760.0
@export var precision_braking: float = 14000.0
@export var ground_dash_speed: float = 1200.0
@export var air_dash_speed: float = 1100.0
@export var ground_dash_duration: float = 0.14
@export var air_dash_duration: float = 0.12
@export var ground_dash_hold_bonus: float = 0.20
@export var air_dash_hold_bonus: float = 0.20
@export var dash_cooldown: float = 0.15
@export var dash_windup: float = 0.18
@export var dash_hold_threshold: float = 0.12
@export var jump_speed: float = 600.0
@export var wall_jump_speed: float = 760.0
@export var wall_fall_gravity_ratio: float = 0.60
@export var wall_apex_gravity_ratio: float = 0.40
@export var wall_neutral_speed: float = 360.0
@export var wall_neutral_braking: float = 1100.0
@export var wall_climb_speed: float = 320.0
@export var wall_hug_speed: float = 45.0
@export var wall_repeat_strength: float = 220.0
@export var wall_fatigue_duration: float = 3.50
@export var jump_momentum_bonus: float = 0.20
@export var air_jump_multiplier: float = 0.85
@export var slide_friction: float = 850.0
@export var gravity: float = 2100.0
@export var fall_multiplier: float = 1.55
@export var coyote_time: float = 0.10
@export var jump_buffer: float = 0.12

const HOP_EARLY_WINDOW: float = 0.050
const LAND_CHAIN_WINDOW: float = 0.067
const BOOST_LIMIT_RATIO: float = 1.50
const AIR_STRAFE_LIMIT_RATIO: float = 1.10
const AIR_DRAG: float = 60.0
const PRECISION_PROBE_DEPTH: float = 120.0
const PRECISION_LEDGE_HALF_WIDTH: float = 45.0
const PRECISION_LANDING_TIME: float = 0.16
const BOOST_PER_HOP: float = 85.0
const WALL_GRACE: float = 0.09
const WALL_HOP_EARLY: float = 0.050
const WALL_HOP_LATE: float = 0.067
const WALL_HOP_BOOST: float = 35.0
const WALL_HOP_CAP_RATIO: float = 1.25
const WALL_VERTICAL_BONUS: float = 0.08
const WALL_KICK_LOCK: float = 0.14
const WALL_REPEAT_LOCK: float = 0.075
const WALL_REPEAT_PUSH: float = 230.0
const WALL_FATIGUE_SLIDE_SPEED: float = 175.0
const WALL_FATIGUE_GRACE: float = 0.65
const WALL_FATIGUE_DRIFT: float = 30.0
const WALL_APEX_BAND: float = 120.0
const WALL_FALL_CAP: float = 1000.0
const WALL_CLIMB_TIME: float = 0.30
const WALL_CLIMB_ACCELERATION: float = 4200.0
const WALL_SLIDE_SPEED: float = 150.0
const SLIDE_MIN_ENTRY: float = 100.0
const SLIDE_STOP_SPEED: float = 30.0
const CROUCH_SPEED: float = 95.0
const STAND_HEIGHT: float = 36.0
const CROUCH_HEIGHT: float = 18.0

var crouched: bool = false
var sliding: bool = false
var down_ground_latched: bool = false
var slide_distance: float = 0.0
var slide_start_speed: float = 0.0
var standing_probe := RectangleShape2D.new()
@onready var body_shape: CollisionShape2D = $CollisionShape2D

var wall_side: int = 0
var last_wall_side: int = 0
var wall_grace_left: float = 0.0
var wall_lock_left: float = 0.0
var wall_climb_left: float = WALL_CLIMB_TIME
var climb_wall_side: int = 0
var wall_approach_speed: float = 0.0
var wall_jumps: int = 0
var wall_state: String = ""
var wall_chain: int = 0
var wall_contact_side: int = 0
var wall_contact_age: float = 10.0
var previous_kick_side: int = 0
var wall_kick_flight: bool = false
var wall_arc_active: bool = false
var wall_ignore_toward: bool = false
var wall_fatigue_age: float = 0.0
var wall_repeat_active: bool = false
var wall_repeat_flight: bool = false
var wall_repeat_ceiling_y: float = 0.0

const MAX_AIR_DASHES: int = 3
const DASH_JUMP_EXIT_WINDOW: float = 0.120
const DASH_RECOVERY_BUFFER: float = 0.080
const MIN_DASH_RECOVERY: float = 0.050
var dash_jump_window: float = 0.0
var dash_jump_flight: bool = false
var dash_pending: bool = false
var dash_pending_released: bool = false
var dash_pending_age: float = 0.0
var dash_pending_direction: float = 1.0
var dash_charged: bool = false
var dash_charge_ratio: float = 0.0
var dash_windup_left: float = 0.0
var dash_left: float = 0.0
var dash_elapsed: float = 0.0
var dash_min_time: float = 0.0
var dash_max_time: float = 0.0
var dash_turn_queued: bool = false
var dash_cooldown_left: float = 0.0
var dash_direction: float = 1.0
var dash_launch_speed: float = 0.0
var dash_in_air: bool = false
var air_dashes_left: int = MAX_AIR_DASHES
var precision_active: bool = false
var air_jump_available: bool = true
var coyote_left: float = 0.0
var buffer_left: float = 0.0
var landing_window: float = 0.0
var landing_elapsed: float = 10.0
var jump_press_age: float = 10.0
var hop_feedback: String = "—"
var air_time: float = 0.0
var facing: float = 1.0
var jumps: int = 0
var chain: int = 0
var peak_speed: float = 0.0
var spawn_position: Vector2

# Presentation only: these values never feed back into player physics.
const CAMERA_REST_OFFSET := Vector2(0.0, -95.0)
var camera_impulse := Vector2.ZERO
var camera_dash_burst: float = 0.0
var camera_previous_velocity := Vector2.ZERO
var camera_was_grounded: bool = false
var camera_was_dashing: bool = false
var camera_was_dash_jumping: bool = false
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	spawn_position = global_position
	body_shape.shape = body_shape.shape.duplicate() as RectangleShape2D
	# Slight inset avoids counting the floor or a touching side wall as overhead.
	standing_probe.size = Vector2(19.0, 35.0)
	collision_layer = 2
	collision_mask = 1
	combat = CombatSystem.new()
	add_child(combat)
	combat.setup(self, 0)
	_bind_combat_inputs()
	if OS.has_feature("web"):
		web_mouse = JavaScriptBridge.get_interface("platformerMouse")
		if web_mouse != null:
			web_light_seen = int(web_mouse.light)
			web_heavy_seen = int(web_mouse.heavy)
	character_visual = CharacterVisual.new()
	add_child(character_visual)
	character_visual.setup(self)

func reset_player() -> void:
	var old_position := global_position
	global_position = spawn_position
	velocity = Vector2.ZERO
	_set_crouched(false)
	sliding = false
	down_ground_latched = false
	slide_distance = 0.0
	slide_start_speed = 0.0
	air_jump_available = true
	precision_active = false
	dash_left = 0.0
	dash_jump_window = 0.0
	dash_jump_flight = false
	dash_pending = false
	dash_pending_released = false
	dash_pending_age = 0.0
	dash_pending_direction = 1.0
	dash_charged = false
	dash_charge_ratio = 0.0
	dash_windup_left = 0.0
	dash_elapsed = 0.0
	dash_min_time = 0.0
	dash_max_time = 0.0
	dash_turn_queued = false
	dash_cooldown_left = 0.0
	dash_direction = 1.0
	dash_launch_speed = 0.0
	dash_in_air = false
	air_dashes_left = MAX_AIR_DASHES
	coyote_left = 0.0
	buffer_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	jump_press_age = 10.0
	hop_feedback = "—"
	air_time = 0.0
	jumps = 0
	chain = 0
	peak_speed = 0.0
	facing = 1.0
	wall_side = 0
	last_wall_side = 0
	wall_grace_left = 0.0
	wall_lock_left = 0.0
	wall_climb_left = WALL_CLIMB_TIME
	climb_wall_side = 0
	wall_approach_speed = 0.0
	wall_jumps = 0
	wall_chain = 0
	wall_contact_side = 0
	wall_contact_age = 10.0
	previous_kick_side = 0
	wall_fatigue_age = 0.0
	wall_repeat_active = false
	wall_repeat_flight = false
	wall_repeat_ceiling_y = 0.0
	wall_kick_flight = false
	wall_repeat_flight = false
	wall_arc_active = false
	wall_ignore_toward = false
	wall_state = ""
	_reset_camera_feedback()
	if combat != null:
		combat.reset()
	dodge_after_stun = false
	mouse_light_queued = false
	mouse_heavy_queued = false
	mouse_left_previous = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	mouse_right_previous = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if character_visual != null:
		character_visual.on_respawn(old_position)
	respawned.emit()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("lab_reset"):
		reset_player()
		queue_redraw()
		return
	var grounded := is_on_floor()
	if not grounded and previous_kick_side != 0:
		wall_fatigue_age += delta
	precision_active = false
	coyote_left = coyote_time if grounded else maxf(0.0, coyote_left - delta)
	buffer_left = maxf(0.0, buffer_left - delta)
	landing_window = maxf(0.0, landing_window - delta)
	landing_elapsed += delta
	jump_press_age += delta
	wall_contact_age += delta
	var jump_pressed := Input.is_action_just_pressed("lab_jump")
	if jump_pressed:
		buffer_left = jump_buffer
		jump_press_age = 0.0
	var axis := Input.get_axis("lab_left", "lab_right")
	# Dash intent reads physical movement actions before wall-kick steering restrictions.
	var dash_axis := _read_dash_axis(axis)
	dash_cooldown_left = maxf(0.0, dash_cooldown_left - delta)
	if grounded:
		air_dashes_left = MAX_AIR_DASHES
		dash_jump_flight = false
	# Mouse events are latched until physics consumes them. Polling also catches
	# a held click when the web canvas regains focus. Keyboard uses its own edges.
	var left_now := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var right_now := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var mouse_light := mouse_light_queued or (left_now and not mouse_left_previous)
	var mouse_heavy := mouse_heavy_queued or (right_now and not mouse_right_previous)
	mouse_light_queued = false
	mouse_heavy_queued = false
	mouse_left_previous = left_now
	mouse_right_previous = right_now
	# Browser counters preserve even a full press/release between engine frames.
	# Use one mouse source at a time to avoid duplicate attacks.
	if web_mouse != null:
		var light_total := int(web_mouse.light)
		var heavy_total := int(web_mouse.heavy)
		mouse_light = light_total != web_light_seen
		mouse_heavy = heavy_total != web_heavy_seen
		web_light_seen = light_total
		web_heavy_seen = heavy_total
		right_now = bool(web_mouse.heavyHeld)
	var light := Input.is_action_just_pressed("combat_light") or mouse_light
	var heavy := Input.is_action_just_pressed("combat_heavy") or mouse_heavy
	if light or heavy:
		combat_input_count += 1
		combat_input_feedback = ("RMB" if mouse_heavy else "LMB") if mouse_heavy or mouse_light else ("K" if heavy else "J")
	var dodge := Input.is_action_just_pressed("combat_dodge")
	var held := Input.is_action_pressed("combat_dodge")
	var vertical := float(Input.is_action_pressed("lab_down")) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	if combat.hitstun > 0 or combat.hitstop > 0 and combat.has_launch:
		dodge_after_stun = held
	elif not held:
		dodge_after_stun = false
	if Input.is_action_just_pressed("combat_debug"):
		combat.debug_hitboxes = not combat.debug_hitboxes
	combat.facing = facing if not combat.is_busy() else combat.facing
	var allow_combat := dash_left <= 0.0 and dash_windup_left <= 0.0 and (not crouched or _can_stand())
	var combat_handled: bool = combat.tick(delta, dash_axis, vertical, light, heavy, (Input.is_action_pressed("combat_heavy") or right_now), dodge, dodge_after_stun, allow_combat)
	if web_mouse != null:
		web_mouse.inputCount = combat_input_count
		web_mouse.lastInput = combat_input_feedback
		web_mouse.attackCount = combat.attack_count
		web_mouse.activeCount = combat.active_count
		web_mouse.hitCount = combat.total_hits
		web_mouse.lastAttack = combat.last_attack
		web_mouse.currentAttack = combat.move_id
		web_mouse.charging = combat.charging
		web_mouse.ready = true
	if combat_handled:
		if combat.dodge_left > 0:
			dodge_after_stun = false
		facing = combat.facing
		buffer_left = 0.0
		_update_camera_and_feedback(delta)
		return
	var dash_pressed := Input.is_action_just_pressed("lab_dash")
	dash_jump_window = maxf(0.0, dash_jump_window - delta)
	# The exit window is for dash-jumping only, never for another dash.
	var dash_jump_ready := dash_windup_left <= 0.0 and (dash_left > 0.0 or dash_jump_window > 0.0 or (dash_cooldown_left <= 0.0 and (dash_pending or dash_pressed)))
	if grounded and jump_pressed and dash_jump_ready and (not crouched or _can_stand()):
		var launch_dir := dash_direction
		if dash_pending and dash_cooldown_left <= 0.0:
			launch_dir = dash_pending_direction
		elif dash_pressed and dash_left <= 0.0 and dash_jump_window <= 0.0:
			launch_dir = dash_axis if not is_zero_approx(dash_axis) else facing
		_start_dash_jump(launch_dir, axis, delta)
		return
	if jump_pressed:
		dash_pending = false
		dash_pending_released = false
		dash_jump_window = 0.0
	if dash_windup_left > 0.0 or dash_left > 0.0:
		_capture_dash_turn(axis)
		if jump_pressed:
			_finish_dash(false)
		else:
			# Active travel and wind-up never accept a queued dash.
			if dash_pressed:
				hop_feedback = "DASH BUSY"
			if dash_windup_left > 0.0:
				_update_dash_windup(delta)
			else:
				_update_dash(delta)
			return
	var dash_allowed := (grounded or air_dashes_left > 0) and (not crouched or _can_stand())
	if not jump_pressed and dash_allowed:
		# Only buffer a fresh press in the tail of recovery. No automatic repeats.
		# Normal movement and gravity continue for the entire recovery interval.
		if dash_pressed:
			if dash_cooldown_left <= DASH_RECOVERY_BUFFER + 0.0001:
				dash_pending = true
				dash_pending_released = false
				dash_pending_age = 0.0
				dash_pending_direction = dash_axis if not is_zero_approx(dash_axis) else facing
			else:
				hop_feedback = "DASH RECOVERY"
		if dash_pending:
			if not dash_pending_released:
				if not is_zero_approx(dash_axis):
					dash_pending_direction = dash_axis
				dash_pending_age += delta
				if not Input.is_action_pressed("lab_dash") or Input.is_action_just_released("lab_dash"):
					dash_pending_released = true
			if dash_cooldown_left <= 0.00001:
				if dash_pending_released:
					dash_pending = false
					_start_dash(dash_pending_direction, grounded, false)
					_update_dash(delta)
					return
				elif dash_pending_age >= dash_hold_threshold:
					dash_pending = false
					_start_dash(dash_pending_direction, grounded, true)
					if dash_windup_left > 0.0:
						_update_dash_windup(delta)
					else:
						_update_dash(delta)
					return
	else:
		dash_pending = false
		dash_pending_released = false
	# Held direction regains control after the short kick lock. This lets
	# the player intentionally return to the same wall for a recovery hop.
	if not is_zero_approx(axis):
		facing = signf(axis)
	wall_lock_left = maxf(0.0, wall_lock_left - delta)
	wall_grace_left = maxf(0.0, wall_grace_left - delta)
	wall_state = ""
	wall_side = 0 if grounded or wall_lock_left > 0.0 else _find_wall(axis)
	if grounded:
		air_jump_available = true
		wall_climb_left = WALL_CLIMB_TIME
		climb_wall_side = 0
		wall_grace_left = 0.0
		wall_approach_speed = 0.0
		wall_jumps = 0
		wall_chain = 0
		wall_contact_side = 0
		wall_contact_age = 10.0
		previous_kick_side = 0
		wall_fatigue_age = 0.0
		wall_repeat_active = false
		wall_repeat_flight = false
		wall_repeat_ceiling_y = 0.0
		wall_kick_flight = false
		wall_repeat_flight = false
		wall_arc_active = false
		wall_ignore_toward = false
	elif wall_side != 0:
		_remember_wall(wall_side, absf(velocity.x))
		_note_wall_contact(wall_side)
	else:
		wall_contact_side = 0
	var down_held := Input.is_action_pressed("lab_down")
	var slide_takeoff := sliding
	if grounded:
		_update_ground_posture(down_held, axis, delta)
	else:
		sliding = false
		down_ground_latched = false
		if crouched and _can_stand():
			_set_crouched(false)
	if wall_lock_left <= 0.0:
		if not grounded or not crouched:
			_update_horizontal(axis, grounded, delta)
	else:
		facing = signf(velocity.x) if not is_zero_approx(velocity.x) else facing
	if grounded and landing_window <= 0.0:
		if chain > 0:
			hop_feedback = "MISSED WINDOW"
		chain = 0
	if not grounded:
		air_time += delta
		var gravity_scale := _natural_gravity_scale()
		var fall_cap := WALL_FALL_CAP if wall_arc_active and wall_side == 0 else 1350.0
		if down_held and (velocity.y >= 0.0 or dash_jump_flight):
			# A dash jump permits an immediate fast fall, even on the rising arc.
			# Ordinary jumps retain their full rising arc.
			wall_arc_active = false
			gravity_scale = fall_multiplier * 2.0
			fall_cap = 1800.0
			velocity.y = maxf(velocity.y, fast_fall_speed)
			wall_state = "DASH FAST FALL" if dash_jump_flight else "FAST FALL"
		velocity.y = minf(velocity.y + gravity * gravity_scale * delta, fall_cap)
		if wall_side != 0 and (is_zero_approx(axis) or axis * wall_side > 0.0):
			# Normal movement into the wall automatically converts into a brief wall run.
			# Neutral or away input never starts a climb; fast-fall overrides it.
			if axis * wall_side > 0.0 and wall_climb_left > 0.0 and wall_side != previous_kick_side and not Input.is_action_pressed("lab_down"):
				wall_climb_left = maxf(0.0, wall_climb_left - delta)
				velocity.x = wall_side * 90.0
				var climb_speed := clampf(maxf(wall_climb_speed, wall_approach_speed * 0.50) + minf(float(wall_chain), 3.0) * 10.0, wall_climb_speed, wall_climb_speed * 1.45)
				# Build upward speed smoothly without braking an already rising jump.
				if velocity.y > -climb_speed:
					velocity.y = move_toward(velocity.y, -climb_speed, WALL_CLIMB_ACCELERATION * delta)
				wall_state = "CLIMB"
			elif velocity.y > 0.0 and not down_held:
				var grip_speed := wall_hug_speed
				if wall_side == previous_kick_side:
					grip_speed = lerpf(wall_hug_speed, WALL_FATIGUE_SLIDE_SPEED, wall_fatigue_ratio())
				velocity.y = minf(velocity.y, grip_speed)
				if axis * wall_side > 0.0:
					velocity.x = wall_side * 90.0
				wall_state = "WALL FATIGUE" if wall_side == previous_kick_side and wall_fatigue_ratio() >= 0.95 else "WALL HUG"
		# Never snap the player: only limit upward velocity in a repeat-hop arc.
		if wall_repeat_flight and velocity.y < 0.0:
			velocity.y = maxf(velocity.y, minf(0.0, (_repeat_ceiling() - global_position.y) / delta))
	# Only a fresh press (or its one-use buffer) can jump. Holding never repeats.
	var wants_jump := jump_pressed or buffer_left > 0.0
	var can_wall_kick := not grounded and wall_lock_left <= 0.0 and wall_grace_left > 0.0 and last_wall_side != 0
	if wants_jump and can_wall_kick:
		_wall_kick(axis)
	elif wants_jump and (grounded or coyote_left > 0.0) and (not crouched or _can_stand()):
		var preserve_slide := sliding or slide_takeoff
		_set_crouched(false)
		sliding = false
		var timing_offset := landing_elapsed - jump_press_age
		var timed_hop := grounded and landing_elapsed <= 0.25 and timing_offset >= -HOP_EARLY_WINDOW - 0.0001 and timing_offset <= LAND_CHAIN_WINDOW + 0.0001
		var moving_forward := velocity.x * axis > 0.0 and absf(velocity.x) >= max_speed * 0.70
		if timed_hop and moving_forward:
			velocity.x = signf(velocity.x) * minf(absf(velocity.x) + BOOST_PER_HOP, max_speed * BOOST_LIMIT_RATIO)
			chain += 1
			hop_feedback = "HOP %+d ms" % roundi(timing_offset * 1000.0)
		else:
			chain = 0
			if grounded and landing_elapsed <= 0.25:
				if not timed_hop:
					hop_feedback = "EARLY" if timing_offset < -HOP_EARLY_WINDOW else "LATE"
				else:
					hop_feedback = "NEED SPEED"
			else:
				hop_feedback = "NORMAL JUMP"
			if not preserve_slide and absf(velocity.x) > max_speed:
				velocity.x = signf(velocity.x) * max_speed
		velocity.y = -_jump_launch_speed(absf(velocity.x))
		coyote_left = 0.0
		buffer_left = 0.0
		landing_window = 0.0
		landing_elapsed = 10.0
		air_time = 0.0
		jumps += 1
	elif not grounded and jump_pressed and air_jump_available and not _landing_imminent() and not _wall_arrival_imminent():
		# Do not consume a second jump for a near-landing buffered bunny-hop input.
		_air_jump()
	var incoming_x := velocity.x
	var before_move := global_position.x
	move_and_slide()
	if sliding:
		slide_distance += absf(global_position.x - before_move)
		if is_on_wall() or not is_on_floor():
			sliding = false
	if not is_on_floor() and is_on_wall() and wall_lock_left <= 0.0:
		var hit_side := -int(signf(get_wall_normal().x))
		if hit_side != 0:
			_remember_wall(hit_side, absf(incoming_x))
			_note_wall_contact(hit_side)
	if not grounded and is_on_floor():
		dash_jump_flight = false
		air_dashes_left = MAX_AIR_DASHES
		wall_chain = 0
		previous_kick_side = 0
		wall_fatigue_age = 0.0
		wall_repeat_active = false
		wall_repeat_flight = false
		wall_repeat_ceiling_y = 0.0
		wall_kick_flight = false
		wall_repeat_flight = false
		wall_arc_active = false
		wall_ignore_toward = false
		air_jump_available = true
		if air_time >= 0.10:
			landing_window = LAND_CHAIN_WINDOW
			landing_elapsed = 0.0
		air_time = 0.0
	if is_on_wall() and not is_on_floor():
		chain = 0
	_update_camera_and_feedback(delta)

func _start_dash_jump(direction: float, axis: float, delta: float) -> void:
	# Convert a ground dash into a low momentum jump instead of clamping to run speed.
	_finish_dash(false)
	dash_pending = false
	dash_jump_window = 0.0
	dash_jump_flight = true
	_set_crouched(false)
	sliding = false
	down_ground_latched = false
	wall_kick_flight = false
	wall_repeat_flight = false
	wall_arc_active = false
	wall_ignore_toward = false
	previous_kick_side = 0
	wall_fatigue_age = 0.0
	wall_repeat_active = false
	wall_repeat_flight = false
	wall_repeat_ceiling_y = 0.0
	wall_lock_left = 0.0
	wall_grace_left = 0.0
	wall_climb_left = WALL_CLIMB_TIME
	climb_wall_side = 0
	air_jump_available = true
	air_dashes_left = MAX_AIR_DASHES
	var travel := signf(direction) if not is_zero_approx(direction) else facing
	# Honor an intentional opposite direction without requiring a full stop.
	if not is_zero_approx(axis):
		travel = signf(axis)
	var speed := minf(maxf(absf(velocity.x), ground_dash_speed), max_speed * BOOST_LIMIT_RATIO)
	velocity.x = travel * speed
	velocity.y = -_jump_launch_speed(speed) * dash_jump_height_ratio
	facing = travel
	buffer_left = 0.0
	coyote_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	air_time = 0.0
	chain = 0
	wall_chain = 0
	jumps += 1
	hop_feedback = "DASH JUMP"
	wall_state = "DASH JUMP"
	move_and_slide()
	_update_camera_and_feedback(delta)

func _read_dash_axis(axis: float) -> float:
	# If both keys overlap, the newly pressed direction wins for dash intent.
	var left_pressed := Input.is_action_just_pressed("lab_left")
	var right_pressed := Input.is_action_just_pressed("lab_right")
	if left_pressed and not right_pressed:
		return -1.0
	if right_pressed and not left_pressed:
		return 1.0
	return signf(axis)

func _start_dash(axis: float, grounded: bool, charged: bool) -> void:
	dash_jump_flight = false
	dash_direction = signf(axis) if not is_zero_approx(axis) else facing
	dash_in_air = not grounded
	dash_launch_speed = maxf(absf(velocity.x), air_dash_speed if dash_in_air else ground_dash_speed)
	dash_min_time = air_dash_duration if dash_in_air else ground_dash_duration
	dash_max_time = dash_min_time + (air_dash_hold_bonus if dash_in_air else ground_dash_hold_bonus)
	dash_elapsed = 0.0
	dash_charged = charged
	dash_charge_ratio = 0.0
	dash_jump_window = 0.0
	dash_windup_left = dash_windup if charged else 0.0
	if charged and dash_windup_left <= 0.0:
		dash_charge_ratio = 1.0
	dash_left = 0.0 if dash_windup_left > 0.0 else (dash_max_time if dash_charged else dash_min_time)
	dash_turn_queued = false
	dash_cooldown_left = 0.0
	if dash_in_air:
		air_dashes_left = maxi(0, air_dashes_left - 1)
	_set_crouched(false)
	sliding = false
	down_ground_latched = false
	facing = dash_direction
	wall_side = 0
	last_wall_side = 0
	wall_grace_left = 0.0
	wall_lock_left = 0.0
	wall_approach_speed = 0.0
	wall_contact_side = 0
	wall_contact_age = 10.0
	# Air dashes do not refill the wall that was already used.
	if grounded:
		previous_kick_side = 0
		wall_fatigue_age = 0.0
		wall_repeat_active = false
		wall_repeat_flight = false
		wall_repeat_ceiling_y = 0.0
	wall_kick_flight = false
	wall_repeat_flight = false
	wall_arc_active = false
	wall_ignore_toward = false
	chain = 0
	wall_chain = 0
	buffer_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	velocity = Vector2.ZERO
	hop_feedback = "DASH WIND-UP" if dash_windup_left > 0.0 else ("CHARGED DASH" if charged else "TAP DASH")

func _update_dash_windup(delta: float) -> void:
	# Charge only while held. Early release fires the charge already accumulated.
	velocity = Vector2.ZERO
	wall_state = "DASH WIND-UP"
	var released := not Input.is_action_pressed("lab_dash") or Input.is_action_just_released("lab_dash")
	if not released:
		dash_windup_left = maxf(0.0, dash_windup_left - delta)
		dash_charge_ratio = clampf(1.0 - dash_windup_left / maxf(dash_windup, 0.0001), 0.0, 1.0)
	if released or dash_windup_left <= 0.00001:
		dash_windup_left = 0.0
		dash_max_time = lerpf(dash_min_time, dash_max_time, dash_charge_ratio)
		dash_charged = dash_charge_ratio > 0.0
		dash_left = dash_max_time
		hop_feedback = "CHARGE %d%%" % roundi(dash_charge_ratio * 100.0)
		if released:
			_update_dash(delta)
			return
	_update_camera_and_feedback(delta)

func _capture_dash_turn(axis: float) -> void:
	# Latch even a brief opposite tap; releasing A/D does not erase it.
	# A deliberate new press toward the original direction cancels the queued turn.
	var opposite_action: StringName = &"lab_left" if dash_direction > 0.0 else &"lab_right"
	var forward_action: StringName = &"lab_right" if dash_direction > 0.0 else &"lab_left"
	if Input.is_action_just_pressed(opposite_action) or axis * dash_direction < 0.0:
		dash_turn_queued = true
	elif Input.is_action_just_pressed(forward_action):
		dash_turn_queued = false

func _input(event: InputEvent) -> void:
	if web_mouse != null:
		return
	if event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if not click.pressed:
			return
		if click.button_index == MOUSE_BUTTON_LEFT:
			mouse_light_queued = true
		elif click.button_index == MOUSE_BUTTON_RIGHT:
			mouse_heavy_queued = true

func _bind_combat_inputs() -> void:
	for pair in [["combat_light", KEY_J], ["combat_heavy", KEY_K], ["combat_dodge", KEY_CTRL], ["combat_debug", KEY_F3]]:
		var action := StringName(pair[0])
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = pair[1]
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

func combat_interrupt_motion() -> void:
	if dash_left > 0.0 or dash_windup_left > 0.0:
		_finish_dash(false)
	dash_pending = false
	dash_pending_released = false
	dash_jump_window = 0.0
	dash_jump_flight = false
	wall_lock_left = 0.0
	wall_grace_left = 0.0
	wall_arc_active = false
	wall_repeat_flight = false
	wall_kick_flight = false
	wall_side = 0
	sliding = false
	# Never expand the collision body inside a low ceiling.
	if crouched and _can_stand():
		_set_crouched(false)
	buffer_left = 0.0

func is_traversal_invulnerable() -> bool:
	return dash_left > 0.0

func is_invulnerable() -> bool:
	return is_traversal_invulnerable() or (combat != null and combat.is_protected())

func _update_dash(delta: float) -> void:
	var duration := dash_max_time if dash_charged else dash_min_time
	dash_left = maxf(0.0, duration - dash_elapsed)
	if dash_left <= 0.00001:
		_finish_dash(true)
		_update_camera_and_feedback(delta)
		return
	var was_grounded := is_on_floor()
	velocity.x = dash_direction * dash_launch_speed
	# Air dash suspends vertical motion; a ground dash follows actual floor physics.
	if dash_in_air:
		velocity.y = 0.0
	else:
		velocity.y += gravity * delta
	wall_state = "AIR DASH" if dash_in_air else "GROUND DASH"
	peak_speed = maxf(peak_speed, absf(velocity.x))
	move_and_slide()
	dash_elapsed += delta
	dash_left = maxf(0.0, duration - dash_elapsed)
	if is_on_floor():
		air_dashes_left = MAX_AIR_DASHES
		air_jump_available = true
		previous_kick_side = 0
		wall_fatigue_age = 0.0
		wall_repeat_active = false
		wall_repeat_flight = false
		wall_repeat_ceiling_y = 0.0
		wall_climb_left = WALL_CLIMB_TIME
		climb_wall_side = 0
		wall_kick_flight = false
		wall_repeat_flight = false
		wall_arc_active = false
		wall_ignore_toward = false
		if not was_grounded:
			air_time = 0.0
	else:
		air_time += delta
	if is_on_wall():
		_finish_dash(false)
		# Solid obstacles stop the dash; no phasing or positional correction.
		var hit_side := -int(signf(get_wall_normal().x))
		if hit_side != 0 and not is_on_floor():
			_remember_wall(hit_side, dash_launch_speed)
			_note_wall_contact(hit_side)
	elif dash_left <= 0.00001:
		_finish_dash(true)
	_update_camera_and_feedback(delta)

func _finish_dash(completed: bool) -> void:
	dash_left = 0.0
	dash_windup_left = 0.0
	dash_jump_window = DASH_JUMP_EXIT_WINDOW if completed else 0.0
	dash_cooldown_left = maxf(dash_cooldown, MIN_DASH_RECOVERY)
	dash_pending = false
	dash_pending_released = false
	if dash_turn_queued:
		facing = -dash_direction
		hop_feedback = "DASH TURN"
	dash_turn_queued = false
	# Temporary dash speed never permanently raises the normal momentum cap.
	velocity.x = clampf(velocity.x, -max_speed * BOOST_LIMIT_RATIO, max_speed * BOOST_LIMIT_RATIO)
	wall_state = ""

func _reset_camera_feedback() -> void:
	camera_impulse = Vector2.ZERO
	camera_dash_burst = 0.0
	camera_previous_velocity = Vector2.ZERO
	camera_was_grounded = false
	camera_was_dashing = false
	camera_was_dash_jumping = false
	camera.position = CAMERA_REST_OFFSET
	camera.offset = Vector2.ZERO
	camera.zoom = Vector2.ONE
	camera.reset_smoothing()
	camera.force_update_scroll()

func _update_camera_and_feedback(delta: float) -> void:
	peak_speed = maxf(peak_speed, absf(velocity.x))
	var fall_limit := custom_fall_limit if custom_fall_limit > 0.0 else (2480.0 if global_position.x >= 26400.0 else 740.0)
	if global_position.y > fall_limit:
		reset_player()
		queue_redraw()
		return
	_update_action_camera(delta)
	queue_redraw()

func _update_action_camera(delta: float) -> void:
	var grounded := is_on_floor()
	var dashing := absf(velocity.x) >= 1.0 and dash_left > 0.0 and dash_windup_left <= 0.0
	var charging := dash_windup_left > 0.0
	var intensity := clampf(camera_intensity, 0.0, 1.5)
	var speed_ratio := clampf(absf(velocity.x) / maxf(max_speed, 1.0), 0.0, 2.0)
	var motion_weight := smoothstep(0.0, 1.5, speed_ratio)

	# Directional lead grows nonlinearly with speed, but leaves room for the player.
	var lead_x := signf(velocity.x) * lerpf(0.0, 220.0, motion_weight)
	if dashing:
		lead_x = dash_direction * 250.0
	var lead_y := 0.0 if grounded else clampf(velocity.y * 0.16, -105.0, 180.0)
	if charging:
		lead_x = dash_direction * 45.0
		lead_y = 0.0
	# Tighter framing on a wall, rather than pulling the camera into the wall.
	if wall_side != 0 and not dashing:
		lead_x *= 0.25
		lead_y *= 0.60

	# Short deterministic kicks, no constant random shake.
	var dash_started := dashing and (not camera_was_dashing or dash_elapsed <= delta + 0.0001)
	if dash_started or (dash_jump_flight and not camera_was_dash_jumping):
		camera_dash_burst = 1.0
		camera_impulse.x = clampf(camera_impulse.x - signf(velocity.x) * 18.0, -24.0, 24.0)
	if grounded and not camera_was_grounded and camera_previous_velocity.y > 350.0:
		camera_impulse.y = minf(camera_previous_velocity.y * 0.012, 14.0)
	camera_impulse = camera_impulse.lerp(Vector2.ZERO, 1.0 - exp(-14.0 * delta))
	camera_dash_burst = move_toward(camera_dash_burst, 0.0, delta * 3.8)

	# Frame the direction of movement with a quick response and softer settle.
	var target := CAMERA_REST_OFFSET + Vector2(lead_x, lead_y) * intensity
	var follow_x := 10.0 if absf(lead_x) > 10.0 else 5.5
	var follow_y := 8.0 if not grounded else 6.0
	camera.position.x = lerpf(camera.position.x, target.x, 1.0 - exp(-follow_x * delta))
	camera.position.y = lerpf(camera.position.y, target.y, 1.0 - exp(-follow_y * delta))

	# Pull out at speed, compress briefly during charge, and recover smoothly.
	var zoom_delta := -0.10 * motion_weight
	if not grounded and velocity.y > 550.0:
		zoom_delta -= 0.035 * smoothstep(550.0, 1400.0, velocity.y)
	if dashing:
		zoom_delta = minf(zoom_delta, -0.13)
	zoom_delta -= 0.035 * camera_dash_burst
	if charging:
		zoom_delta = 0.045 + 0.015 * dash_charge_ratio
	var target_zoom := clampf(1.0 + zoom_delta * intensity, 0.80, 1.09)
	var zoom_rate := 10.0 if charging or target_zoom < camera.zoom.x else 4.5
	var next_zoom := lerpf(camera.zoom.x, target_zoom, 1.0 - exp(-zoom_rate * delta))
	camera.zoom = Vector2.ONE * next_zoom
	camera.offset = camera_impulse * intensity
	camera_was_grounded = grounded
	camera_was_dashing = dashing
	camera_was_dash_jumping = dash_jump_flight
	camera_previous_velocity = velocity

func _can_stand() -> bool:
	if not crouched:
		return true
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = standing_probe
	query.transform = global_transform
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _set_crouched(value: bool) -> void:
	if crouched == value:
		return
	crouched = value
	var shape := body_shape.shape as RectangleShape2D
	shape.size = Vector2(20.0, CROUCH_HEIGHT if value else STAND_HEIGHT)
	body_shape.position.y = (STAND_HEIGHT - CROUCH_HEIGHT) * 0.5 if value else 0.0

func _update_ground_posture(down_held: bool, axis: float, delta: float) -> void:
	if down_held and not down_ground_latched:
		down_ground_latched = true
		_set_crouched(true)
		if absf(velocity.x) >= SLIDE_MIN_ENTRY:
			sliding = true
			slide_start_speed = absf(velocity.x)
			slide_distance = 0.0
	if not down_held:
		down_ground_latched = false
		if _can_stand():
			sliding = false
			_set_crouched(false)
			return
	# Stay crouched when blocked overhead, even after releasing down.
	if not crouched:
		return
	if sliding:
		# Friction, not a timer, determines distance. No extra speed on entry.
		var opposing := axis * velocity.x < 0.0
		var friction := slide_friction * (2.5 if opposing else 1.0)
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		if absf(velocity.x) <= SLIDE_STOP_SPEED:
			sliding = false
			velocity.x = 0.0
	else:
		# Slow crawl allows escape from low passages without generating slide speed.
		velocity.x = move_toward(velocity.x, axis * CROUCH_SPEED, braking * delta)

func _natural_gravity_scale() -> float:
	var normal_scale := fall_multiplier if velocity.y > 0.0 else 1.0
	if not wall_arc_active or wall_side != 0:
		return normal_scale
	# Ease through a broader, stylized apex rather than abruptly switching gravity.
	var edge := smoothstep(0.0, WALL_APEX_BAND, absf(velocity.y))
	var outside := fall_multiplier * wall_fall_gravity_ratio if velocity.y > 0.0 else 1.0
	return lerpf(wall_apex_gravity_ratio, outside, edge)

func _landing_imminent() -> bool:
	if velocity.y <= 0.0 or jump_buffer <= 0.0:
		return false
	# Preserve the existing landing buffer when a floor is within the next buffer window.
	var gravity_scale := _natural_gravity_scale()
	var predicted_y := velocity.y
	if Input.is_action_pressed("lab_down"):
		gravity_scale = fall_multiplier * 2.0
		predicted_y = maxf(predicted_y, fast_fall_speed)
	var distance := predicted_y * jump_buffer + 0.5 * gravity * gravity_scale * jump_buffer * jump_buffer
	var collision := KinematicCollision2D.new()
	var motion := Vector2(velocity.x * jump_buffer, distance)
	if test_move(global_transform, motion, collision):
		return collision.get_normal().dot(Vector2.UP) >= cos(floor_max_angle)
	return false

func _air_jump() -> void:
	dash_jump_flight = false
	wall_arc_active = false
	wall_repeat_flight = false
	air_jump_available = false
	velocity.y = -_jump_launch_speed(absf(velocity.x)) * air_jump_multiplier
	coyote_left = 0.0
	buffer_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	jumps += 1
	hop_feedback = "DOUBLE JUMP"

func _wall_arrival_imminent() -> bool:
	# Preserve a fresh, slightly early wall-hop input instead of spending the air jump.
	if jump_buffer <= 0.0:
		return false
	# Preserve a press on the opposite wall even if the old kick lock has
	# not quite expired yet (especially in the narrow tutorial shaft).
	if previous_kick_side != 0 and (_probe_wall(-previous_kick_side) or _probe_wall(previous_kick_side)):
		return true
	if absf(velocity.x) < 1.0:
		return false
	var horizon := minf(jump_buffer, WALL_HOP_EARLY)
	var hit := KinematicCollision2D.new()
	if not test_move(global_transform, velocity * horizon, hit):
		return false
	var normal := hit.get_normal()
	return absf(normal.x) > 0.9

func _note_wall_contact(side: int) -> void:
	# The timer starts on first contact, not on every frame spent touching the wall.
	if wall_contact_side != side:
		wall_contact_side = side
		wall_contact_age = 0.0
	elif wall_contact_age > WALL_HOP_LATE and wall_chain > 0:
		wall_chain = 0
		hop_feedback = "WALL HOP MISSED"

func _probe_wall(side: int) -> bool:
	var hit := KinematicCollision2D.new()
	if not test_move(global_transform, Vector2(float(side) * 3.0, 0.0), hit):
		return false
	return hit.get_normal().x * float(side) < -0.9

func _find_wall(axis: float) -> int:
	# Reject floors and corner contacts masquerading as side walls.
	if axis <= 0.0 and _probe_wall(-1):
		return -1
	if axis >= 0.0 and _probe_wall(1):
		return 1
	if _probe_wall(-1):
		return -1
	if _probe_wall(1):
		return 1
	return 0

func _remember_wall(side: int, approach_speed: float) -> void:
	if climb_wall_side != side:
		climb_wall_side = side
		wall_climb_left = 0.0 if side == previous_kick_side else WALL_CLIMB_TIME
		wall_approach_speed = approach_speed
	else:
		wall_approach_speed = maxf(wall_approach_speed, approach_speed)
	last_wall_side = side
	wall_grace_left = WALL_GRACE

func _jump_launch_speed(horizontal_speed: float) -> float:
	# Sample momentum only at takeoff. Holding/releasing jump never alters the arc.
	var speed_ratio := clampf(horizontal_speed / max_speed, 0.0, BOOST_LIMIT_RATIO)
	return jump_speed * (1.0 + jump_momentum_bonus * speed_ratio / BOOST_LIMIT_RATIO)

func wall_fatigue_ratio() -> float:
	if previous_kick_side == 0:
		return 0.0
	# Preserve an initial grip window, then ease in fatigue instead of draining linearly.
	var grace := minf(WALL_FATIGUE_GRACE, wall_fatigue_duration * 0.25)
	var progress := clampf((wall_fatigue_age - grace) / maxf(wall_fatigue_duration - grace, 0.01), 0.0, 1.0)
	return progress * progress

func _repeat_ceiling() -> float:
	return wall_repeat_ceiling_y + wall_fatigue_age * WALL_FATIGUE_DRIFT

func _wall_kick(axis: float) -> void:
	dash_jump_flight = false
	var kick_side := last_wall_side
	var away := -float(kick_side)
	var timing_offset := wall_contact_age - jump_press_age
	var alternating := previous_kick_side == 0 or previous_kick_side != kick_side
	if not alternating:
		_repeat_wall_kick(axis, kick_side)
		return
	wall_fatigue_age = 0.0
	wall_repeat_active = false
	wall_repeat_flight = false
	var timed := alternating and wall_contact_age <= 0.25 and timing_offset >= -WALL_HOP_EARLY - 0.0001 and timing_offset <= WALL_HOP_LATE + 0.0001
	var incoming := maxf(wall_approach_speed, absf(velocity.x))
	var wall_cap := max_speed * WALL_HOP_CAP_RATIO
	var directed := axis * away > 0.0
	var launch_speed := clampf(incoming, max_speed * 0.90, wall_cap) if directed else minf(wall_neutral_speed, wall_cap)
	var kick_cap := wall_cap if directed else minf(wall_neutral_speed + WALL_HOP_BOOST * 2.0, wall_cap)
	if timed and incoming >= max_speed * 0.70:
		launch_speed = minf(launch_speed + WALL_HOP_BOOST, kick_cap)
		wall_chain += 1
		hop_feedback = "WALL HOP %+d ms" % roundi(timing_offset * 1000.0)
	else:
		wall_chain = 0
		# A missed hop is still a valid kick, but loses chained excess speed.
		launch_speed = minf(launch_speed, max_speed * AIR_STRAFE_LIMIT_RATIO)
		hop_feedback = "WALL KICK" if directed else "SOFT WALL KICK"
	previous_kick_side = kick_side
	wall_kick_flight = true
	wall_arc_active = true
	wall_ignore_toward = false
	# This wall cannot provide another automatic upward climb burst until a valid reset.
	wall_climb_left = 0.0
	wall_contact_side = 0
	wall_contact_age = 10.0
	velocity.x = away * launch_speed
	# Reduced momentum multiplier relative to the ground jump.
	var momentum_ratio := clampf(launch_speed / wall_cap, 0.0, 1.0)
	velocity.y = -wall_jump_speed * (1.0 + WALL_VERTICAL_BONUS * momentum_ratio)
	facing = away
	wall_lock_left = WALL_KICK_LOCK
	wall_grace_left = 0.0
	wall_side = 0
	wall_approach_speed = 0.0
	coyote_left = 0.0
	buffer_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	air_time = 0.0
	chain = 0
	jumps += 1
	wall_jumps += 1
	wall_state = "WALL HOP" if wall_chain > 0 else "WALL KICK"

func _repeat_wall_kick(axis: float, kick_side: int) -> void:
	# Repeated same-side hops can regain position, but cannot ratchet the apex upward.
	# Time spent away from the wall or dashing does not restore the grip.
	if not wall_repeat_active:
		wall_repeat_active = true
		wall_repeat_ceiling_y = global_position.y - 12.0 - wall_fatigue_age * WALL_FATIGUE_DRIFT
	var away := -float(kick_side)
	var fatigue := wall_fatigue_ratio()
	var headroom := maxf(0.0, global_position.y - _repeat_ceiling())
	var rise_speed := minf(wall_repeat_strength * (1.0 - fatigue), sqrt(2.0 * gravity * headroom))
	# Account for the launch tick, which moves before the next gravity update.
	rise_speed = minf(rise_speed, headroom * float(Engine.physics_ticks_per_second))
	var directed := axis * away > 0.0
	velocity.x = away * (maxf(WALL_REPEAT_PUSH, wall_neutral_speed) if directed else WALL_REPEAT_PUSH)
	velocity.y = -rise_speed
	wall_kick_flight = true
	wall_arc_active = false
	wall_repeat_flight = true
	wall_ignore_toward = false
	wall_climb_left = 0.0
	wall_lock_left = WALL_REPEAT_LOCK
	wall_grace_left = 0.0
	wall_contact_side = 0
	wall_contact_age = 10.0
	wall_approach_speed = 0.0
	wall_side = 0
	facing = away
	coyote_left = 0.0
	buffer_left = 0.0
	landing_window = 0.0
	landing_elapsed = 10.0
	air_time = 0.0
	chain = 0
	wall_chain = 0
	jumps += 1
	wall_jumps += 1
	hop_feedback = "WALL RECOVERY %d%%" % roundi((1.0 - fatigue) * 100.0)
	wall_state = "RECOVERY HOP"

func _update_horizontal(axis: float, grounded: bool, delta: float) -> void:
	if not grounded:
		_update_air_strafe(axis, delta)
		return
	if is_zero_approx(axis):
		var stop_rate := braking
		if landing_elapsed <= PRECISION_LANDING_TIME and _on_narrow_surface():
			stop_rate = maxf(braking, precision_braking)
			precision_active = true
		velocity.x = move_toward(velocity.x, 0.0, stop_rate * delta)
		return
	var direction := signf(axis)
	if velocity.x * direction < 0.0:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * 1.55 * delta)
		chain = 0
		return
	if absf(velocity.x) < max_speed:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
	elif landing_window <= 0.0:
		velocity.x = move_toward(velocity.x, direction * max_speed, 2200.0 * delta)
	velocity.x = clampf(velocity.x, -max_speed * BOOST_LIMIT_RATIO, max_speed * BOOST_LIMIT_RATIO)

func _update_air_strafe(axis: float, delta: float) -> void:
	# Side-view adaptation: A/D controls air acceleration, not a teleport or extra jump.
	if is_zero_approx(axis):
		var stop_rate := maxf(air_braking, wall_neutral_braking) if wall_kick_flight else (AIR_DRAG if dash_jump_flight else air_braking)
		if velocity.y >= 0.0 and wall_side == 0 and not Input.is_action_pressed("lab_down") and _precision_surface_ahead():
			stop_rate = maxf(stop_rate, precision_braking)
			precision_active = true
		velocity.x = move_toward(velocity.x, 0.0, stop_rate * delta)
		return
	var direction := signf(axis)
	var target := max_speed * AIR_STRAFE_LIMIT_RATIO
	var hard_cap := max_speed * BOOST_LIMIT_RATIO
	if velocity.x * direction < 0.0:
		# Brake the old direction quickly; then accelerate into the new direction.
		# Split the physics tick at zero to avoid a direction-dependent speed spike.
		var time_to_stop := absf(velocity.x) / air_turn_acceleration
		if time_to_stop >= delta:
			velocity.x = move_toward(velocity.x, 0.0, air_turn_acceleration * delta)
		else:
			velocity.x = direction * minf(target, air_acceleration * (delta - time_to_stop))
		chain = 0
	elif absf(velocity.x) < target:
		velocity.x = move_toward(velocity.x, direction * target, air_acceleration * delta)
	# Matching the current direction preserves speed above the strafe cap from hops/kicks.
	velocity.x = clampf(velocity.x, -hard_cap, hard_cap)

func _floor_probe(x_offset: float, depth: float) -> Dictionary:
	# Only actual upward-facing collision surfaces count. No synthetic platforms.
	var origin := global_position + Vector2(x_offset, 14.0)
	var query := PhysicsRayQueryParameters2D.create(origin, origin + Vector2(0.0, depth), collision_mask, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {}
	var normal: Vector2 = hit["normal"]
	if normal.dot(Vector2.UP) < cos(floor_max_angle):
		return {}
	return hit

func _precision_surface_ahead() -> bool:
	if absf(velocity.x) < 1.0:
		return false
	if not _floor_probe(0.0, PRECISION_PROBE_DEPTH).is_empty():
		return true
	# Look only as far as the actual braking distance; never pull toward the surface.
	var stop_distance := velocity.x * absf(velocity.x) / (2.0 * maxf(precision_braking, 1.0))
	return not _floor_probe(stop_distance, PRECISION_PROBE_DEPTH).is_empty()

func _on_narrow_surface() -> bool:
	var center := _floor_probe(0.0, 10.0)
	if center.is_empty():
		return false
	var left := _floor_probe(-PRECISION_LEDGE_HALF_WIDTH, 10.0)
	var right := _floor_probe(PRECISION_LEDGE_HALF_WIDTH, 10.0)
	return left.is_empty() or right.is_empty()

func _draw() -> void:
	# Sprite art is independent of collision and combat. Keep procedural speed lines.
	var strength := clampf(absf(velocity.x) / max_speed, 0.0, BOOST_LIMIT_RATIO)
	if strength > 0.55:
		var travel := signf(velocity.x)
		for i in range(1, 4):
			var start := Vector2(-travel * (14.0 + i * 9.0), -12.0 + i * 7.0)
			draw_line(start, start - Vector2(travel * (8.0 + strength * 12.0), 0.0), Color(0.43, 0.73, 0.66, (strength - 0.45) * 0.45 / i), 2.0)
	if wall_state == "CLIMB" or wall_state == "WALL HUG" or wall_state == "WALL FATIGUE":
		draw_line(Vector2(wall_side * 13, -18), Vector2(wall_side * 13, 18), Color("#f1c77c"), 3.0)
	if dash_left > 0.0 and (character_visual == null or not character_visual.ready_to_draw):
		for i in range(1, 5):
			draw_rect(Rect2(-10.0 - dash_direction * float(i) * 16.0, -18.0, 20.0, 36.0), Color(0.43, 0.73, 0.66, 0.25 / float(i)))
	if wall_side != 0 and wall_side == previous_kick_side:
		draw_rect(Rect2(-14.0, -27.0, 28.0, 3.0), Color("#354650"))
		draw_rect(Rect2(-14.0, -27.0, 28.0 * (1.0 - wall_fatigue_ratio()), 3.0), Color("#f1c77c"))
	var top := 0.0 if crouched else -18.0
	var height := CROUCH_HEIGHT if crouched else STAND_HEIGHT
	if dash_windup_left > 0.0:
		draw_rect(Rect2(-14.0, -27.0, 28.0, 3.0), Color("#354650"))
		draw_rect(Rect2(-14.0, -27.0, 28.0 * dash_charge_ratio, 3.0), Color("#f1c77c"))
	if character_visual != null and character_visual.ready_to_draw:
		return
	draw_rect(Rect2(-10, top, 20, height), Color("#f1c77c") if dash_windup_left > 0.0 else (Color("#87d9ff") if is_invulnerable() else Color("#d5e3d9")))
	draw_rect(Rect2(-10, top, 20, 5), Color("#f1c77c") if sliding or chain > 0 or wall_chain > 0 else Color("#6ebba8"))
	draw_rect(Rect2(4 * facing - 3, top + 8.0, 6, 5), Color("#263841"))
	if dash_turn_queued:
		draw_line(Vector2(-dash_direction * 15.0, top + 8.0), Vector2(-dash_direction * 23.0, top + 8.0), Color("#f1c77c"), 2.0)
	draw_rect(Rect2(-10, 15, 20, 3), Color("#6ebba8"))
