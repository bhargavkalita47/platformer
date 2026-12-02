extends CharacterBody2D
const COMBAT = preload("res://scenes/combat/fighter_combat.gd")
var combat
var target: CharacterBody2D
var home := Vector2.ZERO
var leash: float = 170.0
var dummy: bool = false
var defeated: bool = false
var retry_left: float = 0.0
var attack_wait: float = 0.0
var facing: float = -1.0
var decision: int = 0

func _ready() -> void:
	home = global_position
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 4.0
	var hit := CollisionShape2D.new()
	hit.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20,36)
	hit.shape = shape
	add_child(hit)
	combat = COMBAT.new()
	add_child(combat)
	combat.setup(self, 1)
	combat.facing = facing

func _physics_process(delta: float) -> void:
	if defeated:
		if dummy:
			retry_left -= delta
			if retry_left <= 0.0:
				restore()
		return
	if combat.damage >= 180.0 or global_position.y > 735.0 or absf(global_position.x-home.x) > 800.0:
		defeated = true
		combat.disabled = true
		velocity = Vector2.ZERO
		hide()
		retry_left = 1.2
		return
	attack_wait = maxf(0.0, attack_wait-delta)
	var axis := 0.0
	var vertical := 0.0
	var light := false
	var heavy := false
	var dodge := false
	if not dummy and is_instance_valid(target):
		var offset := target.global_position-global_position
		if absf(offset.x) < 270.0 and absf(offset.y) < 115.0 and absf(target.global_position.x-home.x) < leash+90.0:
			facing = signf(offset.x) if absf(offset.x)>1.0 else facing
			var travel := facing if absf(offset.x)>34.0 else 0.0
			if absf(global_position.x-home.x) < leash or travel*(global_position.x-home.x)<0.0:
				axis = travel
			if attack_wait <= 0.0 and absf(offset.x)<62.0 and absf(offset.y)<46.0 and not combat.is_busy():
				decision += 1
				heavy = decision % 5 == 0
				light = not heavy
				axis = facing
				vertical = 1.0 if decision % 3 == 0 else 0.0
				dodge = decision % 7 == 0 and combat.dodge_cd == 0
				attack_wait = 0.55 if light else 0.90
		elif absf(global_position.x-home.x)>12.0:
			axis = signf(home.x-global_position.x)
	if combat.tick(delta,axis,vertical,light,heavy,false,dodge,false):
		queue_redraw()
		return
	velocity.x = move_toward(velocity.x,axis*235.0,2600.0*delta)
	velocity.y = minf(velocity.y+2100.0*delta,1350.0)
	move_and_slide()
	queue_redraw()

func restore() -> void:
	global_position = home
	velocity = Vector2.ZERO
	defeated = false
	combat.reset()
	attack_wait = 0.8
	show()
	queue_redraw()

func _draw() -> void:
	var tint := Color("#d58e75") if not dummy else Color("#c4a57b")
	if combat != null and combat.hitstun > 0:
		tint = Color("#ffdfab")
	draw_rect(Rect2(-10,-18,20,36), tint)
	draw_rect(Rect2(-10,-18,20,5), Color("#6f3c50"))
	draw_rect(Rect2(4*facing-3,-10,6,5), Color("#26222d"))
