extends Area2D

signal duck_entered_home

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if body.has_method("mark_saved"):
		body.mark_saved()
		duck_entered_home.emit()

func _draw() -> void:
	draw_rect(Rect2(Vector2(-62, -18), Vector2(124, 78)), Color("#FFD48A"), true)
	draw_rect(Rect2(Vector2(-62, -18), Vector2(124, 78)), Color("#A86935"), false, 4)
	draw_polygon([Vector2(-78, -18), Vector2(0, -88), Vector2(78, -18)], PackedColorArray([Color("#F26D52")]))
	draw_polyline(PackedVector2Array([Vector2(-78, -18), Vector2(0, -88), Vector2(78, -18)]), Color("#A74334"), 4)
	draw_rect(Rect2(Vector2(-24, 10), Vector2(48, 50)), Color("#8B5A2B"), true)
	draw_rect(Rect2(Vector2(-24, 10), Vector2(48, 50)), Color("#5F3B22"), false, 3)
	draw_circle(Vector2(14, 36), 4, Color("#FFE66D"))
	draw_circle(Vector2(-36, 6), 12, Color("#BDF6FF"))
	draw_string(ThemeDB.fallback_font, Vector2(-60, -96), "MAMA", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#5B3A1D"))
