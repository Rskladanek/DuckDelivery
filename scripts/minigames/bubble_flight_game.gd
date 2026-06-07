extends Node2D

signal stars_changed(collected: int, total: int)
signal minigame_completed(collected_stars: int, total_stars: int, rating: int)

const VIEWPORT_SIZE := Vector2(1280, 720)
const BUBBLE_RADIUS := 34.0
const FORWARD_SPEED := 170.0
const LIFT_SPEED := -290.0
const FALL_ACCELERATION := 520.0
const MAX_FALL_SPEED := 260.0

var level_data: Dictionary = {}
var bubble_data: Dictionary = {}
var bubble: Area2D = null
var velocity := Vector2.ZERO
var start_position := Vector2(120, 360)
var collected_stars := 0
var total_stars := 0
var completed := false
var touch_pressed := false
var star_areas: Array[Area2D] = []

func setup(data: Dictionary) -> void:
	level_data = data.duplicate(true)
	bubble_data = level_data.get("bubble_flight", {})
	_clear_game()

	start_position = _array_to_vector2(bubble_data.get("start_position", [120, 360]))
	collected_stars = 0
	completed = false
	velocity = Vector2(FORWARD_SPEED, 0.0)

	_create_goal(_array_to_vector2(bubble_data.get("goal_position", [1140, 300])))
	_create_obstacles(bubble_data.get("obstacles", []))
	_create_stars(bubble_data.get("star_positions", []))
	_create_bubble(start_position)
	stars_changed.emit(collected_stars, total_stars)

func reset_game() -> void:
	setup(level_data)

func force_complete() -> void:
	if completed:
		return
	collected_stars = total_stars
	stars_changed.emit(collected_stars, total_stars)
	_complete_game()

func dev_win_level() -> void:
	force_complete()

func collect_all_stars() -> void:
	collected_stars = total_stars
	for star in star_areas:
		if is_instance_valid(star):
			star.hide()
			star.set_deferred("monitoring", false)
	stars_changed.emit(collected_stars, total_stars)

func get_dev_info() -> Dictionary:
	return {
		"mode": "flying" if not completed else "completed",
		"stars": collected_stars,
		"total_stars": total_stars
	}

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		touch_pressed = event.pressed

func _physics_process(delta: float) -> void:
	if completed or bubble == null:
		return

	var lift_active: bool = Input.is_key_pressed(KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or touch_pressed
	velocity.x = FORWARD_SPEED
	if lift_active:
		velocity.y = LIFT_SPEED
	else:
		velocity.y = min(velocity.y + FALL_ACCELERATION * delta, MAX_FALL_SPEED)

	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		velocity.x -= 70.0
	elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		velocity.x += 70.0

	bubble.position += velocity * delta
	bubble.position.y = clamp(bubble.position.y, 95.0, VIEWPORT_SIZE.y - 95.0)
	if bubble.position.x > VIEWPORT_SIZE.x + 80.0:
		_complete_game()

func _clear_game() -> void:
	for child in get_children():
		child.free()
	bubble = null
	star_areas.clear()
	touch_pressed = false

func _create_bubble(position_value: Vector2) -> void:
	bubble = Area2D.new()
	bubble.name = "BubbleDuck"
	bubble.position = position_value
	bubble.area_entered.connect(_on_bubble_area_entered)
	add_child(bubble)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = BUBBLE_RADIUS
	shape.shape = circle
	bubble.add_child(shape)

	var bubble_visual := Polygon2D.new()
	bubble_visual.color = Color(0.66, 0.92, 1.0, 0.42)
	bubble_visual.polygon = _circle_polygon(BUBBLE_RADIUS, 28)
	bubble.add_child(bubble_visual)

	var duck_body := Polygon2D.new()
	duck_body.color = Color("#FFD44D")
	duck_body.polygon = PackedVector2Array([
		Vector2(-20, -4),
		Vector2(-8, -17),
		Vector2(14, -14),
		Vector2(24, 1),
		Vector2(10, 17),
		Vector2(-18, 14)
	])
	bubble.add_child(duck_body)

	var beak := Polygon2D.new()
	beak.color = Color("#FF8A22")
	beak.polygon = PackedVector2Array([Vector2(18, -5), Vector2(33, 0), Vector2(18, 6)])
	bubble.add_child(beak)

func _create_obstacles(obstacles: Array) -> void:
	if obstacles.is_empty():
		obstacles = [
			{"position": [420, 260], "size": [60, 180]},
			{"position": [680, 420], "size": [60, 180]},
			{"position": [900, 250], "size": [60, 160]}
		]

	for obstacle_data in obstacles:
		if typeof(obstacle_data) != TYPE_DICTIONARY:
			continue
		var position_value: Vector2 = _array_to_vector2(obstacle_data.get("position", [420, 260]))
		var size_value: Vector2 = _array_to_vector2(obstacle_data.get("size", [60, 180]))
		var obstacle := Area2D.new()
		obstacle.name = "BubbleObstacle"
		obstacle.add_to_group("bubble_obstacle")
		obstacle.position = position_value
		add_child(obstacle)

		var shape := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = size_value
		shape.shape = rectangle
		obstacle.add_child(shape)

		var visual := ColorRect.new()
		visual.color = Color("#7B6DA8")
		visual.size = size_value
		visual.position = -size_value * 0.5
		obstacle.add_child(visual)

func _create_goal(position_value: Vector2) -> void:
	var goal := Area2D.new()
	goal.name = "BubbleGoal"
	goal.add_to_group("bubble_goal")
	goal.position = position_value
	add_child(goal)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 46.0
	shape.shape = circle
	goal.add_child(shape)

	var visual := Polygon2D.new()
	visual.color = Color("#F6C35B")
	visual.polygon = _circle_polygon(46.0, 24)
	goal.add_child(visual)

	var label := Label.new()
	label.text = "DOM"
	label.position = Vector2(-28, -74)
	label.add_theme_font_size_override("font_size", 24)
	goal.add_child(label)

func _create_stars(positions: Array) -> void:
	total_stars = positions.size()
	for star_position in positions:
		var star := Area2D.new()
		star.name = "BubbleStar"
		star.add_to_group("bubble_star")
		star.position = _array_to_vector2(star_position)
		add_child(star)
		star_areas.append(star)

		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 22.0
		shape.shape = circle
		star.add_child(shape)

		var visual := Polygon2D.new()
		visual.color = Color("#FFE66D")
		visual.polygon = _star_polygon(21.0, 8.0)
		star.add_child(visual)

func _on_bubble_area_entered(area: Area2D) -> void:
	if completed:
		return
	if area.is_in_group("bubble_star"):
		collected_stars += 1
		area.hide()
		area.set_deferred("monitoring", false)
		stars_changed.emit(collected_stars, total_stars)
	elif area.is_in_group("bubble_goal"):
		_complete_game()
	elif area.is_in_group("bubble_obstacle"):
		_reset_bubble()

func _reset_bubble() -> void:
	if bubble == null:
		return
	bubble.position = start_position
	velocity = Vector2(FORWARD_SPEED, 0.0)

func _complete_game() -> void:
	completed = true
	var rating: int = 1
	if total_stars > 0 and collected_stars >= total_stars:
		rating = 3
	elif collected_stars >= min(2, total_stars):
		rating = 2
	minigame_completed.emit(collected_stars, total_stars, rating)

func _circle_polygon(radius: float, points_count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(points_count):
		var angle := TAU * float(i) / float(points_count)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points

func _star_polygon(outer_radius: float, inner_radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(10):
		var radius := outer_radius if i % 2 == 0 else inner_radius
		var angle := -PI * 0.5 + float(i) * PI / 5.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points

func _array_to_vector2(value) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO
