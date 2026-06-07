extends Node2D

signal stars_changed(collected: int, total: int)
signal minigame_completed(collected_stars: int, total_stars: int, rating: int)

const CELL_SIZE := Vector2(108, 92)
const BOARD_ORIGIN := Vector2(410, 145)
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var level_data: Dictionary = {}
var pipe_data: Dictionary = {}
var grid_size := Vector2i(4, 4)
var start_cell := Vector2i(0, 1)
var goal_cell := Vector2i(3, 2)
var tiles: Dictionary = {}
var tile_buttons: Dictionary = {}
var moves := 0
var move_limit := 12
var completed := false
var status_label: Label = null
var moves_label: Label = null

func setup(data: Dictionary) -> void:
	level_data = data.duplicate(true)
	pipe_data = level_data.get("pipe_connect", {})
	_clear_game()

	grid_size = _array_to_vector2i(pipe_data.get("grid_size", [4, 4]))
	start_cell = _array_to_vector2i(pipe_data.get("start_cell", [0, 1]))
	goal_cell = _array_to_vector2i(pipe_data.get("goal_cell", [3, 2]))
	move_limit = max(1, int(pipe_data.get("move_limit", 12)))
	moves = 0
	completed = false

	_create_ui()
	_load_tiles(pipe_data.get("tiles", []))
	_refresh_tiles()
	stars_changed.emit(0, 3)

func reset_game() -> void:
	setup(level_data)

func force_complete() -> void:
	if completed:
		return
	_complete_game(3)

func dev_win_level() -> void:
	force_complete()

func collect_all_stars() -> void:
	stars_changed.emit(3, 3)

func get_dev_info() -> Dictionary:
	return {
		"mode": "connecting" if not completed else "completed",
		"stars": 0,
		"total_stars": 3
	}

func _clear_game() -> void:
	for child in get_children():
		child.free()
	tiles.clear()
	tile_buttons.clear()
	status_label = null
	moves_label = null

func _create_ui() -> void:
	var title := Label.new()
	title.text = "Połącz rury do domu"
	title.position = Vector2(430, 86)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#2F1A0B"))
	add_child(title)

	moves_label = Label.new()
	moves_label.position = Vector2(690, 92)
	moves_label.add_theme_font_size_override("font_size", 22)
	moves_label.add_theme_color_override("font_color", Color("#2F1A0B"))
	add_child(moves_label)

	status_label = Label.new()
	status_label.text = "Obracaj kafelki i kliknij CHECK."
	status_label.position = Vector2(420, 548)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color("#2F1A0B"))
	add_child(status_label)

	var check_button := Button.new()
	check_button.text = "CHECK"
	check_button.position = Vector2(730, 536)
	check_button.custom_minimum_size = Vector2(150, 58)
	check_button.add_theme_font_size_override("font_size", 24)
	check_button.pressed.connect(_check_solution)
	add_child(check_button)

func _load_tiles(tile_list: Array) -> void:
	if tile_list.is_empty():
		tile_list = [
			{"cell": [0, 1], "type": "straight", "rotation": 0, "locked": true},
			{"cell": [1, 1], "type": "corner", "rotation": 90},
			{"cell": [1, 2], "type": "corner", "rotation": 180},
			{"cell": [2, 2], "type": "straight", "rotation": 0},
			{"cell": [3, 2], "type": "straight", "rotation": 0, "locked": true}
		]

	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var cell := Vector2i(x, y)
			tiles[cell] = {"type": "empty", "rotation": 0, "locked": true}

	for raw_tile in tile_list:
		if typeof(raw_tile) != TYPE_DICTIONARY:
			continue
		var tile_data: Dictionary = raw_tile
		var cell_value: Vector2i = _array_to_vector2i(tile_data.get("cell", [0, 0]))
		if cell_value.x < 0 or cell_value.y < 0 or cell_value.x >= grid_size.x or cell_value.y >= grid_size.y:
			continue
		tiles[cell_value] = {
			"type": str(tile_data.get("type", "empty")),
			"rotation": _normalize_rotation(int(tile_data.get("rotation", 0))),
			"locked": bool(tile_data.get("locked", false))
		}

	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var cell_key := Vector2i(x, y)
			var button := Button.new()
			button.position = BOARD_ORIGIN + Vector2(cell_key.x * CELL_SIZE.x, cell_key.y * CELL_SIZE.y)
			button.custom_minimum_size = CELL_SIZE - Vector2(8, 8)
			button.add_theme_font_size_override("font_size", 25)
			button.pressed.connect(_rotate_tile.bind(cell_key))
			add_child(button)
			tile_buttons[cell_key] = button

func _rotate_tile(cell: Vector2i) -> void:
	if completed:
		return
	var tile: Dictionary = tiles.get(cell, {})
	if bool(tile.get("locked", false)) or str(tile.get("type", "empty")) == "empty":
		return
	tile["rotation"] = _normalize_rotation(int(tile.get("rotation", 0)) + 90)
	tiles[cell] = tile
	moves += 1
	_refresh_tiles()

func _check_solution() -> void:
	if completed:
		return
	if _has_connection():
		var rating: int = 1
		if moves <= max(1, move_limit / 2):
			rating = 3
		elif moves <= move_limit:
			rating = 2
		_complete_game(rating)
	else:
		status_label.text = "Jeszcze nie ma połączenia."

func _complete_game(rating: int) -> void:
	completed = true
	stars_changed.emit(rating, 3)
	minigame_completed.emit(rating, 3, rating)

func _has_connection() -> bool:
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [start_cell]
	var queue_index := 0
	visited[start_cell] = true

	while queue_index < queue.size():
		var cell: Vector2i = queue[queue_index]
		queue_index += 1
		if cell == goal_cell:
			return true
		for direction in _open_dirs(cell):
			var next_cell: Vector2i = cell + direction
			if next_cell.x < 0 or next_cell.y < 0 or next_cell.x >= grid_size.x or next_cell.y >= grid_size.y:
				continue
			if visited.has(next_cell):
				continue
			if _open_dirs(next_cell).has(-direction):
				visited[next_cell] = true
				queue.append(next_cell)
	return false

func _open_dirs(cell: Vector2i) -> Array[Vector2i]:
	var tile: Dictionary = tiles.get(cell, {})
	var tile_type: String = str(tile.get("type", "empty"))
	var rotation: int = _normalize_rotation(int(tile.get("rotation", 0)))
	match tile_type:
		"straight":
			if rotation == 90 or rotation == 270:
				return [Vector2i(0, -1), Vector2i(0, 1)]
			return [Vector2i(-1, 0), Vector2i(1, 0)]
		"corner":
			match rotation:
				90:
					return [Vector2i(0, 1), Vector2i(-1, 0)]
				180:
					return [Vector2i(-1, 0), Vector2i(0, -1)]
				270:
					return [Vector2i(0, -1), Vector2i(1, 0)]
			return [Vector2i(1, 0), Vector2i(0, 1)]
		"t_cross":
			var dirs: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
			dirs.erase(DIRS[int(rotation / 90) % 4])
			return dirs
	return []

func _refresh_tiles() -> void:
	if moves_label != null:
		moves_label.text = "Ruchy: %d/%d" % [moves, move_limit]
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var cell_key := Vector2i(x, y)
			var button: Button = tile_buttons[cell_key] as Button
			var tile: Dictionary = tiles.get(cell_key, {})
			var tile_type: String = str(tile.get("type", "empty"))
			var rotation: int = int(tile.get("rotation", 0))
			var prefix: String = ""
			if cell_key == start_cell:
				prefix = "S "
			elif cell_key == goal_cell:
				prefix = "G "
			button.text = "%s%s\n%d deg" % [prefix, _pipe_symbol(tile_type), rotation]
			button.disabled = bool(tile.get("locked", false)) or tile_type == "empty" or completed

func _pipe_symbol(tile_type: String) -> String:
	match tile_type:
		"straight":
			return "I"
		"corner":
			return "L"
		"t_cross":
			return "T"
	return " "

func _normalize_rotation(value: int) -> int:
	var result: int = value % 360
	if result < 0:
		result += 360
	return result

func _array_to_vector2i(value) -> Vector2i:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO
