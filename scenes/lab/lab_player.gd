extends CharacterBody2D

@export var max_speed: float = 540.0
@export var acceleration: float = 4200.0
@export var braking: float = 2800.0
@export var jump_speed: float = 760.0
@export var gravity: float = 2100.0
@export var fall_multiplier: float = 1.55
@export var coyote_time: float = 0.10
@export var jump_buffer: float = 0.12

const HOP_EARLY_WINDOW: float = 0.050
const LAND_CHAIN_WINDOW: float = 0.067
const BOOST_LIMIT_RATIO: float = 1.50
const BOOST_PER_HOP: float = 85.0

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

@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	spawn_position = global_position

func reset_player() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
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
	camera.position.x = 0.0
	camera.reset_smoothing()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("lab_reset"):
		reset_player()
		queue_redraw()
		return
	var grounded := is_on_floor()
	coyote_left = coyote_time if grounded else maxf(0.0, coyote_left - delta)
	buffer_left = maxf(0.0, buffer_left - delta)
	landing_window = maxf(0.0, landing_window - delta)
	landing_elapsed += delta
	jump_press_age += delta
	var jump_pressed := Input.is_action_just_pressed("lab_jump")
	var jump_held := Input.is_action_pressed("lab_jump")
	if jump_pressed:
		buffer_left = jump_buffer
		jump_press_age = 0.0
	var axis := Input.get_axis("lab_left", "lab_right")
	if not is_zero_approx(axis):
		facing = signf(axis)
	_update_horizontal(axis, grounded, delta)
	if grounded and landing_window <= 0.0:
		if chain > 0:
			hop_feedback = "MISSED WINDOW"
		chain = 0
	if not grounded:
		air_time += delta
		var gravity_scale := fall_multiplier if velocity.y > 0.0 else 1.0
		var fall_cap := 1350.0
		if velocity.y >= 0.0 and Input.is_action_pressed("lab_down"):
			gravity_scale *= 2.0
			fall_cap = 1800.0
			velocity.y = maxf(velocity.y, 500.0)
		velocity.y = minf(velocity.y + gravity * gravity_scale * delta, fall_cap)
	# Only a fresh press (or its one-use buffer) can jump. Holding never repeats.
	if (jump_pressed or buffer_left > 0.0) and (grounded or coyote_left > 0.0):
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
			if absf(velocity.x) > max_speed:
				velocity.x = signf(velocity.x) * max_speed
		velocity.y = -jump_speed if jump_held else -jump_speed * 0.42
		coyote_left = 0.0
		buffer_left = 0.0
		landing_window = 0.0
		landing_elapsed = 10.0
		air_time = 0.0
		jumps += 1
	if Input.is_action_just_released("lab_jump") and velocity.y < -jump_speed * 0.42:
		velocity.y = -jump_speed * 0.42
	move_and_slide()
	if not grounded and is_on_floor():
		if air_time >= 0.10:
			landing_window = LAND_CHAIN_WINDOW
			landing_elapsed = 0.0
		air_time = 0.0
	if is_on_wall():
		chain = 0
	peak_speed = maxf(peak_speed, absf(velocity.x))
	var look_ahead := clampf(velocity.x * 0.20, -120.0, 120.0)
	camera.position.x = lerpf(camera.position.x, look_ahead, 1.0 - exp(-9.0 * delta))
	if global_position.y > 740.0:
		reset_player()
	queue_redraw()

func _update_horizontal(axis: float, grounded: bool, delta: float) -> void:
	if is_zero_approx(axis):
		# Releasing input on the ground stops deliberately; in air it preserves momentum.
		velocity.x = move_toward(velocity.x, 0.0, (braking if grounded else 180.0) * delta)
		return
	var direction := signf(axis)
	if velocity.x * direction < 0.0:
		# Opposite input first brakes the old direction instead of teleporting velocity.
		var turn_rate := acceleration * (1.55 if grounded else 0.95)
		velocity.x = move_toward(velocity.x, direction * max_speed, turn_rate * delta)
		chain = 0
		return
	if absf(velocity.x) < max_speed:
		# Strong launch, slightly weaker air acceleration, no forced speed reset on jump.
		var drive := acceleration if grounded else acceleration * 0.55
		velocity.x = move_toward(velocity.x, direction * max_speed, drive * delta)
	elif grounded and landing_window <= 0.0:
		velocity.x = move_toward(velocity.x, direction * max_speed, 2200.0 * delta)
	velocity.x = clampf(velocity.x, -max_speed * BOOST_LIMIT_RATIO, max_speed * BOOST_LIMIT_RATIO)

func _draw() -> void:
	# Placeholder speed feedback; collision body stays unchanged.
	var strength := clampf(absf(velocity.x) / max_speed, 0.0, BOOST_LIMIT_RATIO)
	if strength > 0.55:
		var travel := signf(velocity.x)
		for i in range(1, 4):
			var start := Vector2(-travel * (14.0 + i * 9.0), -12.0 + i * 7.0)
			draw_line(start, start - Vector2(travel * (8.0 + strength * 12.0), 0.0), Color(0.43, 0.73, 0.66, (strength - 0.45) * 0.45 / i), 2.0)
	draw_rect(Rect2(-10, -18, 20, 36), Color("#d5e3d9"))
	draw_rect(Rect2(-10, -18, 20, 5), Color("#6ebba8") if chain == 0 else Color("#f1c77c"))
	draw_rect(Rect2(4 * facing - 3, -10, 6, 5), Color("#263841"))
	draw_rect(Rect2(-10, 15, 20, 3), Color("#6ebba8"))
