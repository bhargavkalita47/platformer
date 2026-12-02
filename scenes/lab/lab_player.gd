extends CharacterBody2D

@export var max_speed: float = 365.0
@export var acceleration: float = 10000.0
@export var braking: float = 14000.0
@export var jump_speed: float = 540.0
@export var gravity: float = 1900.0
@export var fall_multiplier: float = 1.55
@export var coyote_time: float = 0.10
@export var jump_buffer: float = 0.10

var coyote_left: float = 0.0
var buffer_left: float = 0.0
var facing: float = 1.0
var jumps: int = 0
var spawn_position: Vector2

func _ready() -> void:
	spawn_position = global_position

func reset_player() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	coyote_left = 0.0
	buffer_left = 0.0
	jumps = 0
	$Camera2D.reset_smoothing()

func _physics_process(delta: float) -> void:
	var grounded := is_on_floor()
	coyote_left = coyote_time if grounded else maxf(0.0, coyote_left - delta)
	buffer_left = maxf(0.0, buffer_left - delta)
	var jump_pressed := Input.is_action_just_pressed("lab_jump")
	if jump_pressed:
		buffer_left = jump_buffer
	var axis := Input.get_axis("lab_left", "lab_right")
	if not is_zero_approx(axis):
		facing = signf(axis)
	# Strong ground and air control. Reversals are deliberately faster than acceleration.
	var rate := braking if is_zero_approx(axis) else acceleration
	if not grounded:
		rate *= 0.82
	if not is_zero_approx(axis) and velocity.x * axis < 0.0:
		rate = maxf(rate, acceleration * 1.8)
	velocity.x = move_toward(velocity.x, axis * max_speed, rate * delta)
	if not grounded:
		var gravity_scale := fall_multiplier if velocity.y > 0.0 else 1.0
		var fall_cap := 1200.0
		# Intentional fast-fall, only once descending; never cancels the ascent.
		if velocity.y >= 0.0 and Input.is_action_pressed("lab_down"):
			gravity_scale *= 2.0
			fall_cap = 1600.0
			velocity.y = maxf(velocity.y, 420.0)
		velocity.y = minf(velocity.y + gravity * gravity_scale * delta, fall_cap)
	if (jump_pressed or buffer_left > 0.0) and (grounded or coyote_left > 0.0):
		velocity.y = -jump_speed if Input.is_action_pressed("lab_jump") else -jump_speed * 0.42
		coyote_left = 0.0
		buffer_left = 0.0
		jumps += 1
	if Input.is_action_just_released("lab_jump") and velocity.y < -jump_speed * 0.42:
		velocity.y = -jump_speed * 0.42
	move_and_slide()
	if global_position.y > 740.0 or Input.is_action_just_pressed("lab_reset"):
		reset_player()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-10, -18, 20, 36), Color("#d5e3d9"))
	draw_rect(Rect2(-10, -18, 20, 5), Color("#6ebba8"))
	draw_rect(Rect2(4 * facing - 3, -10, 6, 5), Color("#263841"))
	draw_rect(Rect2(-10, 15, 20, 3), Color("#6ebba8"))
