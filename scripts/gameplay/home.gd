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
	# Cozy duck house placeholder
	draw_rect(Rect2(Vector2(-55, -15), Vector2(110, 70)), Color("#F4C06A"), true)
	draw_polygon([Vector2(-70,-15), Vector2(0,-80), Vector2(70,-15)], PackedColorArray([Color("#E85D3D")]))
	draw_rect(Rect2(Vector2(-22, 12), Vector2(44, 43)), Color("#8B5A2B"), true)
	draw_circle(Vector2(14, 34), 3, Color("#FFD84D"))
	draw_string(ThemeDB.fallback_font, Vector2(-42, -92), "HOME", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#5B3A1D"))
