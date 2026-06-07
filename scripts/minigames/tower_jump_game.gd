extends Node2D

signal stars_changed(collected: int, total: int)
signal goal_reached(saved: int, total_ducks: int, collected_stars: int, total_stars: int)

const VIEWPORT_SIZE := Vector2(1280, 720)
const DEFAULT_WORLD_HEIGHT := 1400.0
const DUCK_SIZE := Vector2(46, 42)
const MOVE_SPEED := 360.0
const JUMP_SPEED := -620.0
const GRAVITY := 1500.0
const FALL_RESET_Y := 900.0

var level_data: Dictionary = {}
var tower_data: Dictionary = {}
var duck: CharacterBody2D = null
var camera: Camera2D = null
var goal_area: Area2D = null
var star_areas: Array[Area2D] = []
var collected_stars := 0
var total_stars := 0
var completed := false
var world_height := DEFAULT_WORLD_HEIGHT
var start_position := Vector2(160, 620)
var left_pressed := false
var right_pressed := false
var jump_requested := false

func setup(data: Dictionary) -> void:
	level_data = data.duplicate(true)
	tower_data = level_data.get("tower_jump", {})
	_clear_game()

	world_height = float(tower_data.get("world_height", DEFAULT_WORLD_HEIGHT))
	start_position = _array_to_vector2(tower_data.get("start_position", [160, 620]))
	collected_stars = 0
	completed = false

	_create_platforms(tower_data.get("platforms", []))
	_create_goal(_array_to_vector2(tower_data.get("goal_position", [1080, 120])))
	_create_stars(tower_data.get("star_positions", []))
	_create_duck(start_position)
	_create_camera()
	_create_mobile_controls()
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
		"mode": "playing" if not completed else "completed",
		"stars": collected_stars,
		"total_stars": total_stars
	}

func _unhandled_input(event: InputEvent) -> void:
	if completed:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		jump_requested = true

func _physics_process(delta: float) -> void:
	if completed or duck == null:
		return

	var direction := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or left_pressed:
		direction -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or right_pressed:
		direction += 1.0

	duck.velocity.x = direction * MOVE_SPEED
	duck.velocity.y += GRAVITY * delta

	if duck.is_on_floor() and jump_requested:
		duck.velocity.y = JUMP_SPEED
	jump_requested = false

	duck.move_and_slide()
	duck.position.x = clamp(duck.position.x, DUCK_SIZE.x * 0.5, VIEWPORT_SIZE.x - DUCK_SIZE.x * 0.5)
	if duck.position.y > FALL_RESET_Y:
		duck.position = start_position
		duck.velocity = Vector2.ZERO

	_update_camera()

func _clear_game() -> void:
	for child in get_children():
		child.free()
	star_areas.clear()
	duck = null
	camera = null
	goal_area = null
	left_pressed = false
	right_pressed = false
	jump_requested = false

func _create_duck(position_value: Vector2) -> void:
	duck = CharacterBody2D.new()
	duck.name = "DuckPlayer"
	duck.position = position_value
	duck.collision_layer = 1
	duck.collision_mask = 1
	add_child(duck)

	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = DUCK_SIZE
	shape.shape = rectangle
	duck.add_child(shape)

	var body := Polygon2D.new()
	body.color = Color("#FFD44D")
	body.polygon = PackedVector2Array([
		Vector2(-22, -8),
		Vector2(-8, -22),
		Vector2(18, -18),
		Vector2(26, 0),
		Vector2(14, 20),
		Vector2(-18, 18)
	])
	duck.add_child(body)

	var beak := Polygon2D.new()
	beak.color = Color("#FF8A22")
	beak.polygon = PackedVector2Array([Vector2(20, -7), Vector2(36, -2), Vector2(20, 5)])
	duck.add_child(beak)

	var eye := ColorRect.new()
	eye.color = Color("#1E2B33")
	eye.size = Vector2(5, 5)
	eye.position = Vector2(8, -14)
	duck.add_child(eye)

func _create_platforms(platforms: Array) -> void:
	if platforms.is_empty():
		platforms = [
			{"position": [160, 660], "size": [260, 28]},
			{"position": [360, 560], "size": [190, 26]},
			{"position": [620, 460], "size": [190, 26]},
			{"position": [850, 350], "size": [190, 26]},
			{"position": [1080, 230], "size": [240, 26]}
		]

	for platform_data in platforms:
		if typeof(platform_data) != TYPE_DICTIONARY:
			continue
		var position_value := _array_to_vector2(platform_data.get("position", [160, 660]))
		var size_value := _array_to_vector2(platform_data.get("size", [220, 24]))
		var platform := StaticBody2D.new()
		platform.name = "TowerPlatform"
		platform.position = position_value
		platform.collision_layer = 1
		platform.collision_mask = 1
		add_child(platform)

		var shape := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = size_value
		shape.shape = rectangle
		platform.add_child(shape)

		var visual := ColorRect.new()
		visual.color = Color("#8B5A34")
		visual.size = size_value
		visual.position = -size_value * 0.5
		platform.add_child(visual)

		var top_line := ColorRect.new()
		top_line.color = Color("#E0B066")
		top_line.size = Vector2(size_value.x, 5)
		top_line.position = Vector2(-size_value.x * 0.5, -size_value.y * 0.5)
		platform.add_child(top_line)

func _create_goal(position_value: Vector2) -> void:
	goal_area = Area2D.new()
	goal_area.name = "GoalNest"
	goal_area.position = position_value
	goal_area.body_entered.connect(_on_goal_body_entered)
	add_child(goal_area)

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 42.0
	shape.shape = circle
	goal_area.add_child(shape)

	var nest := Polygon2D.new()
	nest.color = Color("#D69A43")
	nest.polygon = PackedVector2Array([
		Vector2(-54, 18),
		Vector2(-32, -12),
		Vector2(0, -24),
		Vector2(34, -12),
		Vector2(56, 18),
		Vector2(30, 34),
		Vector2(-30, 34)
	])
	goal_area.add_child(nest)

	var label := Label.new()
	label.text = "MAMA"
	label.position = Vector2(-44, -72)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color("#4B2C14"))
	goal_area.add_child(label)

func _create_stars(positions: Array) -> void:
	total_stars = positions.size()
	for star_position in positions:
		var star := Area2D.new()
		star.name = "TowerStar"
		star.position = _array_to_vector2(star_position)
		star.body_entered.connect(_on_star_body_entered.bind(star))
		add_child(star)
		star_areas.append(star)

		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 24.0
		shape.shape = circle
		star.add_child(shape)

		var visual := Polygon2D.new()
		visual.color = Color("#FFE66D")
		visual.polygon = _star_polygon(22.0, 9.0)
		star.add_child(visual)

func _create_camera() -> void:
	camera = Camera2D.new()
	camera.name = "TowerCamera"
	camera.position = Vector2(VIEWPORT_SIZE.x * 0.5, clamp(start_position.y, VIEWPORT_SIZE.y * 0.5, world_height - VIEWPORT_SIZE.y * 0.5))
	camera.enabled = true
	add_child(camera)
	_update_camera()

func _create_mobile_controls() -> void:
	var controls := CanvasLayer.new()
	controls.name = "MobileControls"
	controls.layer = 8
	controls.visible = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	add_child(controls)

	var root := Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls.add_child(root)

	var left_button := _make_touch_button("LEFT", Vector2(30, -112), Vector2(132, 82), Control.PRESET_BOTTOM_LEFT)
	var right_button := _make_touch_button("RIGHT", Vector2(172, -112), Vector2(132, 82), Control.PRESET_BOTTOM_LEFT)
	var jump_button := _make_touch_button("JUMP", Vector2(-172, -112), Vector2(148, 82), Control.PRESET_BOTTOM_RIGHT)
	root.add_child(left_button)
	root.add_child(right_button)
	root.add_child(jump_button)

	left_button.button_down.connect(func(): left_pressed = true)
	left_button.button_up.connect(func(): left_pressed = false)
	right_button.button_down.connect(func(): right_pressed = true)
	right_button.button_up.connect(func(): right_pressed = false)
	jump_button.pressed.connect(func(): jump_requested = true)

func _make_touch_button(text: String, position_value: Vector2, size_value: Vector2, preset: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = size_value
	button.set_anchors_preset(preset)
	button.offset_left = position_value.x
	button.offset_top = position_value.y
	button.offset_right = position_value.x + size_value.x
	button.offset_bottom = position_value.y + size_value.y
	button.add_theme_font_size_override("font_size", 24)
	button.modulate.a = 0.82
	return button

func _on_star_body_entered(body: Node, star: Area2D) -> void:
	if body != duck or completed:
		return
	collected_stars += 1
	star.hide()
	star.set_deferred("monitoring", false)
	stars_changed.emit(collected_stars, total_stars)

func _on_goal_body_entered(body: Node) -> void:
	if body != duck or completed:
		return
	_complete_game()

func _complete_game() -> void:
	completed = true
	if duck != null:
		duck.velocity = Vector2.ZERO
	goal_reached.emit(1, 1, collected_stars, total_stars)

func _update_camera() -> void:
	if camera == null or duck == null:
		return
	var min_y := VIEWPORT_SIZE.y * 0.5
	var max_y: float = max(min_y, world_height - VIEWPORT_SIZE.y * 0.5)
	camera.position = Vector2(VIEWPORT_SIZE.x * 0.5, clamp(duck.position.y, min_y, max_y))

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
