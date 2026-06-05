extends "res://scripts/gameplay/draggable_item.gd"

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2(-90, -12), Vector2(180, 24)), Color("#B97842"), true)
	draw_rect(Rect2(Vector2(-90, -12), Vector2(180, 24)), Color("#6F4328"), false, 3)
	for x in [-55, 0, 55]:
		draw_line(Vector2(x, -10), Vector2(x, 10), Color("#6F4328"), 2)
