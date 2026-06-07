extends "res://scripts/gameplay/draggable_item.gd"

# Softer bounce keeps the duck controllable instead of launching it like a catapult.
@export var bounce_force := Vector2(200.0, -460.0)

func _ready() -> void:
	grab_radius = 82.0
	$Area2D.body_entered.connect(_on_body_entered)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body.has_method("push"):
		body.push(bounce_force.rotated(rotation))
		_scale_pulse()

func _scale_pulse() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 0.88), 0.06)
	tween.tween_property(self, "scale", Vector2.ONE, 0.10)

func _draw() -> void:
	draw_circle(Vector2(0, 4), 46, Color("#43B85A"))
	draw_circle(Vector2(-8, -2), 34, Color("#67D86F"))
	draw_arc(Vector2(0, 4), 42, deg_to_rad(25), deg_to_rad(340), 42, Color("#247C3B"), 4)
	draw_polygon([Vector2(0, 4), Vector2(48, -8), Vector2(24, 22)], PackedColorArray([Color("#A5EFA5")]))
	draw_circle(Vector2(-18, -18), 7, Color("#F7A6D7"))
	draw_circle(Vector2(-8, -24), 5, Color("#FFD4EF"))
