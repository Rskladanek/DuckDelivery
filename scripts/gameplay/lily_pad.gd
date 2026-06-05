extends "res://scripts/gameplay/draggable_item.gd"

@export var bounce_force := Vector2(110.0, -360.0)

func _ready() -> void:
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
	draw_circle(Vector2.ZERO, 42, Color("#56C76B"))
	draw_arc(Vector2.ZERO, 38, deg_to_rad(25), deg_to_rad(340), 40, Color("#2F8B43"), 4)
	draw_polygon([Vector2(0,0), Vector2(45,-5), Vector2(21,16)], PackedColorArray([Color("#85E394")]))
