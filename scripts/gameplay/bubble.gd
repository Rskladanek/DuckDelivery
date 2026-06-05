extends "res://scripts/gameplay/draggable_item.gd"

@export var lift_force := Vector2(40.0, -520.0)
@export var side_force := Vector2(80.0, 0.0)
var bodies: Array[Node] = []

func _ready() -> void:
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

func _draw() -> void:
	draw_circle(Vector2.ZERO, 46, Color(0.72, 0.95, 1.0, 0.35))
	draw_arc(Vector2.ZERO, 46, 0, TAU, 48, Color("#BDF6FF"), 4)
	draw_circle(Vector2(-16, -18), 8, Color(1, 1, 1, 0.65))
	draw_circle(Vector2(18, 22), 5, Color(1, 1, 1, 0.45))
