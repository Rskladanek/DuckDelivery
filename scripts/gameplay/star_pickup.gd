extends Area2D

signal collected(star: Area2D)

var collected_already := false
var twinkle_time := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _process(delta: float) -> void:
	twinkle_time += delta
	queue_redraw()

func _on_body_entered(body: Node) -> void:
	if collected_already:
		return
	if body is CharacterBody2D:
		collected_already = true
		hide()
		collected.emit(self)

func _draw() -> void:
	var points := PackedVector2Array()
	var pulse := 1.0 + sin(twinkle_time * 4.0) * 0.08
	for i in range(10):
		var radius := (18.0 if i % 2 == 0 else 8.0) * pulse
		var angle := -PI / 2.0 + i * PI / 5.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_circle(Vector2.ZERO, 25 * pulse, Color(1, 0.95, 0.35, 0.22))
	draw_colored_polygon(points, Color("#FFD84D"))
	draw_polyline(outline, Color("#B97816"), 2.0)
