extends "res://scripts/gameplay/draggable_item.gd"

@export var lift_force := Vector2(40.0, -520.0)
@export var side_force := Vector2(80.0, 0.0)
var bodies: Array[Node] = []
var pulse_time := 0.0

func _ready() -> void:
	set("grab_radius", 88.0)
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body not in bodies:
		bodies.append(body)
	if body.has_method("push"):
		body.push(Vector2(0, -120))

func _on_body_exited(body: Node) -> void:
	bodies.erase(body)

func _physics_process(_delta: float) -> void:
	for body in bodies:
		if is_instance_valid(body) and body.has_method("add_soft_force"):
			body.add_soft_force((lift_force + side_force).rotated(rotation))

func _process(delta: float) -> void:
	pulse_time += delta
	queue_redraw()

func _draw() -> void:
	var radius: float = 54.0 + sin(pulse_time * 2.0) * 3.0
	draw_circle(Vector2.ZERO, radius, Color(0.72, 0.95, 1.0, 0.35))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 52, Color("#BDF6FF"), 4)
	draw_arc(Vector2(-8, -4), radius * 0.72, -2.45, -1.0, 24, Color(1, 1, 1, 0.55), 5)
	draw_circle(Vector2(-16, -18), 8, Color(1, 1, 1, 0.7))
	draw_circle(Vector2(18, 22), 5, Color(1, 1, 1, 0.48))
