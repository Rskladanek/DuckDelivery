extends Node

const SAVE_PATH := "user://save_game.json"

var highest_unlocked_level: int = 1
var completed_levels: Array[int] = []
var level_stars: Dictionary = {}

func _ready() -> void:
	load_save()

func load_save() -> void:
	highest_unlocked_level = 1
	completed_levels.clear()
	level_stars.clear()

	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		save_game()
		return

	highest_unlocked_level = max(1, int(parsed.get("highest_unlocked_level", 1)))

	for level_id in parsed.get("completed_levels", []):
		completed_levels.append(int(level_id))

	var saved_stars: Dictionary = parsed.get("level_stars", {})
	for level_id in saved_stars.keys():
		level_stars[str(level_id)] = int(saved_stars[level_id])

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	var data := {
		"highest_unlocked_level": highest_unlocked_level,
		"completed_levels": completed_levels,
		"level_stars": level_stars
	}
	file.store_string(JSON.stringify(data, "\t"))

func unlock_level(level_id: int) -> void:
	if level_id > highest_unlocked_level:
		highest_unlocked_level = level_id
		save_game()

func complete_level(level_id: int) -> void:
	if level_id not in completed_levels:
		completed_levels.append(level_id)
		save_game()

func set_level_stars(level_id: int, stars: int) -> void:
	var key := str(level_id)
	level_stars[key] = max(get_level_stars(level_id), clamp(stars, 0, 3))
	save_game()

func get_level_stars(level_id: int) -> int:
	return int(level_stars.get(str(level_id), 0))

func is_level_unlocked(level_id: int) -> bool:
	return level_id <= highest_unlocked_level

func unlock_all_levels(level_count: int) -> void:
	highest_unlocked_level = max(1, level_count)
	save_game()

func clear_save() -> void:
	highest_unlocked_level = 1
	completed_levels.clear()
	level_stars.clear()
	save_game()
