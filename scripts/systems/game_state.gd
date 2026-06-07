extends Node

var current_level_id: int = 1
var dev_mode_enabled: bool = true
var selected_language: String = "en"

func set_current_level(level_id: int) -> void:
	current_level_id = max(1, level_id)
