extends "res://scripts/gameplay/draggable_item.gd"

@export var wind_force := Vector2(420.0, -60.0)
var bodies: Array[Node] = []
var blade_angle := 0.0

func _ready() -> void:
	grab_size = Vector2(190, 150)
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body not in bodies:
		bodies.append(body)

func _on_body_exited(body: Node) -> void:
	bodies.erase(body)

func _physics_process(_delta: float) -> void:
	for body in bodies:
		if is_instance_valid(body) and body.has_method("add_soft_force"):
			body.add_soft_force(wind_force.rotated(rotation))

func _process(delta: float) -> void:
	blade_angle += delta * 7.5
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 36, Color("#BDEEFF"))
	draw_circle(Vector2.ZERO, 30, Color("#62BDF2"))
	draw_circle(Vector2.ZERO, 12, Color("#2F6FA3"))
	for angle in [0.0, 120.0, 240.0]:
		var dir := Vector2.RIGHT.rotated(deg_to_rad(angle) + blade_angle)
		draw_polygon([dir * 8, dir.rotated(0.65) * 32, dir.rotated(-0.65) * 32], PackedColorArray([Color("#F2FCFF")]))
	for i in range(3):
		draw_arc(Vector2(54 + i * 24, -12 + i * 8), 20 + i * 5, -0.6, 0.6, 16, Color("#D8F8FF"), 3)
