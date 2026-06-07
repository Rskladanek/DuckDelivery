extends StaticBody2D

@export var obstacle_size := Vector2(120, 34)
@export var obstacle_type := "wall"

func setup(size: Vector2, obstacle_kind: String = "wall") -> void:
	obstacle_size = size
	obstacle_type = obstacle_kind
	var shape: Shape2D
	if obstacle_type == "rock":
		var circle := CircleShape2D.new()
		circle.radius = max(obstacle_size.x, obstacle_size.y) * 0.5
		shape = circle
	else:
		var rectangle := RectangleShape2D.new()
		rectangle.size = obstacle_size
		shape = rectangle
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	queue_redraw()

func _draw() -> void:
	if obstacle_type == "rock":
		_draw_rock()
		return

	var rect := Rect2(-obstacle_size * 0.5, obstacle_size)
	var fill := Color("#6F7F86")
	var outline := Color("#394A52")
	var accent := Color("#9DB1B8")
	match obstacle_type:
		"platform":
			fill = Color("#8C6A48")
			outline = Color("#4D3828")
			accent = Color("#C79A68")
		"wall", "gate":
			fill = Color("#657078")
			outline = Color("#303A42")
			accent = Color("#8E9EA6")
		"ceiling_block":
			fill = Color("#59646B")
			outline = Color("#283139")
			accent = Color("#84929A")
		"floor_block":
			fill = Color("#6F8A62")
			outline = Color("#354B31")
			accent = Color("#99B986")

	draw_rect(rect, fill, true)
	draw_rect(rect, outline, false, 3.0)
	for x in range(0, int(max(1.0, obstacle_size.x / 44.0))):
		var px := -obstacle_size.x * 0.42 + x * 44.0
		draw_line(Vector2(px, rect.position.y + 5), Vector2(px + 20, rect.end.y - 5), accent, 2)

func _draw_rock() -> void:
	var radius: float = max(obstacle_size.x, obstacle_size.y) * 0.5
	draw_circle(Vector2.ZERO, radius, Color("#707B80"))
	draw_circle(Vector2(-radius * 0.18, -radius * 0.18), radius * 0.72, Color("#879398"))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 44, Color("#37424A"), 4)
	draw_circle(Vector2(-radius * 0.28, -radius * 0.16), radius * 0.12, Color("#A8B5BA"))
	draw_circle(Vector2(radius * 0.20, radius * 0.18), radius * 0.08, Color("#5E686E"))
