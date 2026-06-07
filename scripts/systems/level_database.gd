extends Node

const LEVELS_PATH := "res://data/levels.json"

var levels: Array = []
var levels_by_id: Dictionary = {}

func _ready() -> void:
	load_levels()

func load_levels() -> void:
	levels.clear()
	levels_by_id.clear()

	if not FileAccess.file_exists(LEVELS_PATH):
		push_error("Missing levels file: %s" % LEVELS_PATH)
		return

	var file := FileAccess.open(LEVELS_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("levels"):
		push_error("Invalid levels JSON format")
		return

	for level_data in parsed["levels"]:
		if typeof(level_data) == TYPE_DICTIONARY and level_data.has("id"):
			var safe_level := _sanitize_level(level_data)
			levels.append(safe_level)
			levels_by_id[int(safe_level["id"])] = safe_level

func get_level(level_id: int) -> Dictionary:
	return levels_by_id.get(level_id, {})

func has_level(level_id: int) -> bool:
	return levels_by_id.has(level_id)

func level_exists(level_id: int) -> bool:
	return has_level(level_id)

func get_level_count() -> int:
	return levels.size()

func get_all_levels() -> Array:
	return levels.duplicate()

func _sanitize_level(raw_level: Dictionary) -> Dictionary:
	var level := raw_level.duplicate(true)
	var level_id: int = int(level.get("id", 1))
	var duck_count: int = max(1, int(level.get("duck_count", 1)))
	var required_ducks: int = clamp(int(level.get("required_ducks", duck_count)), 1, duck_count)
	level["id"] = level_id
	level["duck_count"] = duck_count
	level["required_ducks"] = required_ducks
	var game_mode: String = str(level.get("game_mode", "route_puzzle"))
	if not ["route_puzzle", "tower_jump", "bubble_flight", "pipe_connect"].has(game_mode):
		game_mode = "route_puzzle"
	level["game_mode"] = game_mode

	if not _is_position(level.get("start_position")):
		level["start_position"] = [120, 410]
	if not _is_position(level.get("home_position")):
		level["home_position"] = [1120, 430]

	var items: Dictionary = {}
	if level.get("available_items", {}) is Dictionary:
		items = level.get("available_items", {})
	for key in ["plank", "lily_pad", "fan", "bubble"]:
		items[key] = max(0, int(items.get(key, 0)))

	var useful_items: int = int(items["plank"]) + int(items["lily_pad"]) + int(items["fan"]) + int(items["bubble"])
	if useful_items <= 0:
		items["plank"] = 2
		items["lily_pad"] = 1

	level["available_items"] = items

	if typeof(level.get("star_positions", [])) != TYPE_ARRAY:
		level["star_positions"] = []
	if typeof(level.get("obstacles", [])) != TYPE_ARRAY:
		level["obstacles"] = []
	if game_mode == "tower_jump":
		level["tower_jump"] = _sanitize_tower_jump(level.get("tower_jump", {}))
	elif game_mode == "bubble_flight":
		level["bubble_flight"] = _sanitize_bubble_flight(level.get("bubble_flight", {}))
	elif game_mode == "pipe_connect":
		level["pipe_connect"] = _sanitize_pipe_connect(level.get("pipe_connect", {}))

	return level

func _sanitize_tower_jump(raw_data) -> Dictionary:
	var data: Dictionary = {}
	if raw_data is Dictionary:
		data = raw_data.duplicate(true)
	if not _is_position(data.get("start_position")):
		data["start_position"] = [160, 620]
	if not _is_position(data.get("goal_position")):
		data["goal_position"] = [1080, 120]
	if typeof(data.get("platforms", [])) != TYPE_ARRAY:
		data["platforms"] = []
	if typeof(data.get("star_positions", [])) != TYPE_ARRAY:
		data["star_positions"] = []
	data["world_height"] = max(900, int(data.get("world_height", 1400)))
	return data

func _sanitize_bubble_flight(raw_data) -> Dictionary:
	var data: Dictionary = {}
	if raw_data is Dictionary:
		data = raw_data.duplicate(true)
	if not _is_position(data.get("start_position")):
		data["start_position"] = [120, 360]
	if not _is_position(data.get("goal_position")):
		data["goal_position"] = [1140, 300]
	if typeof(data.get("obstacles", [])) != TYPE_ARRAY:
		data["obstacles"] = []
	if typeof(data.get("star_positions", [])) != TYPE_ARRAY:
		data["star_positions"] = []
	return data

func _sanitize_pipe_connect(raw_data) -> Dictionary:
	var data: Dictionary = {}
	if raw_data is Dictionary:
		data = raw_data.duplicate(true)
	if not _is_position(data.get("grid_size")):
		data["grid_size"] = [4, 4]
	if not _is_position(data.get("start_cell")):
		data["start_cell"] = [0, 1]
	if not _is_position(data.get("goal_cell")):
		data["goal_cell"] = [3, 2]
	if typeof(data.get("tiles", [])) != TYPE_ARRAY:
		data["tiles"] = []
	data["move_limit"] = max(1, int(data.get("move_limit", 12)))
	return data

func _is_position(value) -> bool:
	if not (value is Array) or value.size() < 2:
		return false
	return (value[0] is float or value[0] is int) and (value[1] is float or value[1] is int)
