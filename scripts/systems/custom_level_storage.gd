extends Node

const CUSTOM_LEVEL_DIR := "user://custom_levels"

func get_custom_level_path(level_id: int) -> String:
	return "%s/level_%d.json" % [CUSTOM_LEVEL_DIR, level_id]

func has_custom_level(level_id: int) -> bool:
	return FileAccess.file_exists(get_custom_level_path(level_id))

func load_custom_level(level_id: int) -> Dictionary:
	if not has_custom_level(level_id):
		return {}

	var file: FileAccess = FileAccess.open(get_custom_level_path(level_id), FileAccess.READ)
	if file == null:
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed as Dictionary
	return {}

func save_custom_level(level_id: int, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(CUSTOM_LEVEL_DIR)
	var file: FileAccess = FileAccess.open(get_custom_level_path(level_id), FileAccess.WRITE)
	if file == null:
		push_error("Cannot save custom level: %s" % get_custom_level_path(level_id))
		return

	file.store_string(JSON.stringify(data, "\t"))

func delete_custom_level(level_id: int) -> void:
	var path: String = get_custom_level_path(level_id)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
