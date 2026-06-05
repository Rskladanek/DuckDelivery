extends Node2D

func _draw() -> void:
	# sky
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#8EE7FF"), true)
	# far hills
	draw_circle(Vector2(250, 540), 260, Color("#92D86F"))
	draw_circle(Vector2(760, 555), 300, Color("#79C964"))
	draw_circle(Vector2(1100, 545), 250, Color("#9BE077"))
	# water
	draw_rect(Rect2(Vector2(0, 420), Vector2(1280, 210)), Color("#54C9F2"), true)
	for i in range(8):
		draw_arc(Vector2(80 + i * 170, 470 + (i % 2) * 22), 55, 0, PI, 24, Color("#BDF6FF"), 3)
	# grass foreground
	draw_rect(Rect2(Vector2(0, 620), Vector2(1280, 100)), Color("#55B95E"), true)
	# Start dock
	draw_rect(Rect2(Vector2(40, 375), Vector2(180, 35)), Color("#A46A3A"), true)
	for x in range(45, 220, 35):
		draw_line(Vector2(x, 376), Vector2(x, 408), Color("#6F4328"), 2)
