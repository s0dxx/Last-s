extends Node2D

signal completed

const Player = preload("res://scripts/player.gd")
const WIDTH := 2400
const LADDER := Rect2(888, 170, 24, 130)
const RADIO := Vector2(2300, 300)
const PUDDLES := [Rect2(620, 296, 40, 4), Rect2(1640, 296, 40, 4), Rect2(2000, 296, 40, 4)]

var controls
var player
var camera := Camera2D.new()
var solids: Array = []
var items: Array = []
var scrap := 0
var energy := 0
var checkpoint := 60.0
var message := "Find 5 scrap and 3 energy cells. Fix the radio."
var message_time := 6.0
var clock := 0.0
var hud := Label.new()

func _ready():
	add_solid(Rect2(0, 300, WIDTH, 60))
	add_solid(Rect2(-20, -200, 20, 500))
	add_solid(Rect2(WIDTH, -200, 20, 500))
	add_solid(Rect2(870, 180, 190, 8), true)
	add_solid(Rect2(1300, 100, 90, 182))
	add_solid(Rect2(1760, 250, 80, 10), true)
	for x in [260, 500, 1020, 1800, 2150]:
		items.append([Vector2(x, 165 if x == 1020 else (238 if x == 1800 else 288)), "scrap"])
	for p in [Vector2(950, 165), Vector2(1345, 292), Vector2(1900, 288)]:
		items.append([p, "energy"])
	player = Player.new()
	player.controls = controls
	player.ladder = LADDER
	player.position = Vector2(checkpoint, 300)
	add_child(player)
	camera.limit_left = 0
	camera.limit_right = WIDTH
	camera.limit_top = 0
	camera.limit_bottom = 360
	player.add_child(camera)
	var layer = CanvasLayer.new()
	hud.position = Vector2(10, 8)
	hud.add_theme_font_size_override("font_size", 13)
	layer.add_child(hud)
	add_child(layer)

func add_solid(r: Rect2, one_way := false):
	var body = StaticBody2D.new()
	var c = CollisionShape2D.new()
	c.shape = RectangleShape2D.new()
	c.shape.size = r.size
	c.position = r.get_center()
	c.one_way_collision = one_way
	body.add_child(c)
	add_child(body)
	if r.position.x >= 0 and r.position.x < WIDTH:
		solids.append(r)

func say(text: String):
	message = text
	message_time = 3.0

func _physics_process(delta):
	clock += delta
	message_time -= delta
	var body = player.position + Vector2(0, -10)
	for item in items.duplicate():
		if body.distance_to(item[0]) < 18:
			items.erase(item)
			if item[1] == "scrap":
				scrap += 1
			else:
				energy += 1
			say("Collected " + item[1])
	for p in PUDDLES:
		if player.position.y > 295 and player.position.x > p.position.x and player.position.x < p.end.x:
			player.position = Vector2(checkpoint, 300)
			player.velocity = Vector2.ZERO
			say("Live wire in the water! Jump over puddles.")
	for x in [760, 1500, 2080]:
		if player.position.x > x and checkpoint < x:
			checkpoint = x
			say("Checkpoint")
	if controls.interact:
		controls.interact = false
		if player.position.distance_to(RADIO) < 45:
			if scrap >= 5 and energy >= 3:
				completed.emit()
			else:
				say("Radio needs 5 scrap and 3 energy cells.")
	hud.text = "Scrap %d/5   Energy %d/3   Stamina %d\n%s" % [scrap, energy, int(player.stamina), message if message_time > 0 else ""]
	queue_redraw()

func _draw():
	var view = get_viewport_rect().size
	var left = camera.get_screen_center_position().x - view.x / 2
	draw_rect(Rect2(left - 20, -20, view.x + 40, view.y + 40), Color("0d1526"))
	for layer in [[0.8, Color("152039"), 70], [0.5, Color("1d2b47"), 110]]:
		for i in range(-1, 30):
			var x = i * 110 + left * layer[0]
			var h = layer[2] + (i * i * 37) % 90
			draw_rect(Rect2(x, 300 - h, 80, h), layer[1])
			for w in range(3):
				if (i + w) % 3 == 0:
					draw_rect(Rect2(x + 12 + w * 22, 312 - h, 6, 8), Color("5a5240"))
	for r in solids:
		draw_rect(r, Color("2b303b"))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color("4d6a5a"))
	for y in range(182, 300, 10):
		draw_rect(Rect2(892, y, 16, 2), Color("a8793f"))
	for p in PUDDLES:
		draw_rect(p, Color("35e0e0"))
		if int(clock * 8) % 2 == 0:
			draw_line(p.position, p.position + Vector2(20, -9), Color.WHITE)
	for item in items:
		var at: Vector2 = item[0] + Vector2(-5, -5 + round(sin(clock * 4) * 2))
		draw_rect(Rect2(at, Vector2(10, 10)), Color("c58b55") if item[1] == "scrap" else Color("39ff88"))
	draw_rect(Rect2(RADIO + Vector2(-14, -22), Vector2(28, 22)), Color("ff9a3c"))
	draw_line(RADIO + Vector2(8, -22), RADIO + Vector2(16, -60), Color("39ff88"), 2)
	for i in range(90):
		var x = left + fposmod(i * 83 - clock * 60, view.x)
		var y = fposmod(i * 47 + clock * 320, 360.0)
		draw_line(Vector2(x, y), Vector2(x - 2, y + 8), Color(0.6, 0.8, 1, 0.3))
