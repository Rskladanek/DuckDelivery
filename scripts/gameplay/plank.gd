extends "res://scripts/gameplay/draggable_item.gd"

func _ready() -> void:
	grab_size = Vector2(470, 110)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2(-195, -18), Vector2(390, 36)), Color("#D99555"), true)
	draw_rect(Rect2(Vector2(-195, -18), Vector2(390, 36)), Color("#7A4B2E"), false, 4)
	draw_line(Vector2(-178, -6), Vector2(178, -6), Color("#E8B071"), 3)
	for x in [-130, -65, 0, 65, 130]:
		draw_line(Vector2(x, -15), Vector2(x, 15), Color("#8A5433"), 2)
	for x in [-172, 172]:
		draw_circle(Vector2(x, 0), 4, Color("#7A4B2E"))
