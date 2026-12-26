extends CharacterBody2D

var controls
var ladder := Rect2()
var stamina := 100.0
var crouched := false
var climbing := false
var facing := 1.0
var anim := 0.0
var landed := 0.0
var shape := CollisionShape2D.new()

func _ready():
	shape.shape = RectangleShape2D.new()
	set_crouch(false)
	add_child(shape)

func set_crouch(value: bool):
	crouched = value
	shape.shape.size = Vector2(14, 16 if value else 28)
	shape.position = Vector2(0, -8 if value else -14)

func _physics_process(delta):
	var dir = controls.direction()
	if controls.crouch and not crouched:
		set_crouch(true)
	elif not controls.crouch and crouched and not test_move(global_transform, Vector2(0, -13)):
		set_crouch(false)
	var running = controls.sprint and not crouched and dir.x != 0 and stamina > 0
	stamina = clamp(stamina + (-30.0 if running else 18.0) * delta, 0.0, 100.0)
	var speed = 55.0 if crouched else (160.0 if running else 95.0)
	velocity.x = dir.x * speed if abs(dir.x) > 0.2 else 0.0
	if velocity.x != 0:
		facing = sign(velocity.x)
	if ladder.has_point(position) and abs(dir.y) > 0.5:
		climbing = true
	if not ladder.has_point(position) or controls.jump:
		climbing = false
	var was_air = not is_on_floor()
	if climbing:
		velocity = Vector2.ZERO
		position += Vector2(dir.x * 50, sign(dir.y) * 70 if abs(dir.y) > 0.4 else 0.0) * delta
		position.y = min(position.y, 300.0)
		controls.jump = false
	else:
		velocity.y += 900 * delta
		if controls.jump and is_on_floor() and not crouched:
			velocity.y = -330
		controls.jump = false
		move_and_slide()
		if was_air and is_on_floor():
			landed = 0.15
	landed = max(landed - delta, 0.0)
	anim += delta * (abs(velocity.x) / 8.0 if velocity.x != 0 else 2.0)
	queue_redraw()

func _draw():
	var air = not is_on_floor() and not climbing
	var walk = velocity.x != 0 and not air
	var step = roundi(sin(anim) * 3) if walk or climbing else 0
	var h = 16 if crouched or landed > 0 else 28
	var bob = 1 if not walk and sin(anim) > 0 else 0
	var top = -h + bob
	draw_rect(Rect2(-6 + step, -7, 5, 4 if air else 7), Color("26344f"))
	draw_rect(Rect2(1 - step, -7, 5, 7), Color("26344f"))
	draw_rect(Rect2(-7, top + 8, 14, h - 15 - bob), Color("3f7056"))
	draw_rect(Rect2(-5, top, 10, 9), Color("e0a878"))
	draw_rect(Rect2(-6, top - 1, 12, 4), Color("ff9a3c"))
	draw_rect(Rect2(2 * facing - 1, top + 4, 2, 2), Color.BLACK)
