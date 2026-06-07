extends Control

const LEVEL_SCENE_PATH := "res://scenes/levels/Level.tscn"
const MAIN_MENU_PATH := "res://scenes/main/MainMenu.tscn"

const WORLDS: Array[Dictionary] = [
	{
		"key": "dark_forest",
		"name": "Mroczny Las",
		"description": "Początek przygody wśród drzew i mgły.",
		"levels": [1, 2, 3, 4],
		"color": Color("#173D2E")
	},
	{
		"key": "cave",
		"name": "Jaskinia",
		"description": "Kamienie, kryształy i podziemna woda.",
		"levels": [5, 6, 7, 8],
		"color": Color("#384052")
	},
	{
		"key": "meadow",
		"name": "Łąka",
		"description": "Jasna trawa, kwiaty i więcej przestrzeni.",
		"levels": [9, 10, 11, 12],
		"color": Color("#67B96F")
	},
	{
		"key": "hell",
		"name": "Piekło",
		"description": "Bajkowa kraina ognia i gorących skał.",
		"levels": [13, 14, 15, 16],
		"color": Color("#B74725")
	},
	{
		"key": "sky",
		"name": "Niebo",
		"description": "Chmury, wiatr i wysokie przeloty.",
		"levels": [17, 18, 19, 20],
		"color": Color("#68AEEB")
	},
	{
		"key": "homecoming",
		"name": "Powrót do Mamy",
		"description": "Ciepły staw i ostatnia droga do domu.",
		"levels": [21, 22, 23, 24],
		"color": Color("#E2A64F")
	}
]

@onready var sky: ColorRect = $Sky
@onready var water: ColorRect = $Water
@onready var grass: ColorRect = $Grass
@onready var title_label: Label = $Center/Panel/Margin/VBox/Title
@onready var world_title_label: Label = $Center/Panel/Margin/VBox/WorldTitleLabel
@onready var world_description_label: Label = $Center/Panel/Margin/VBox/WorldDescriptionLabel
@onready var level_buttons_container: GridContainer = $Center/Panel/Margin/VBox/LevelButtonsContainer
@onready var prev_world_button: Button = $Center/Panel/Margin/VBox/NavRow/PrevWorldButton
@onready var next_world_button: Button = $Center/Panel/Margin/VBox/NavRow/NextWorldButton
@onready var back_button: Button = $Center/Panel/Margin/VBox/BackButton
@onready var message_label: Label = $Center/Panel/Margin/VBox/MessagePanel/MessageLabel

var current_world_index := 0

func _ready() -> void:
	prev_world_button.pressed.connect(_on_prev_world_pressed)
	next_world_button.pressed.connect(_on_next_world_pressed)
	back_button.pressed.connect(_on_back_pressed)
	_refresh_static_texts()
	_show_world(0)

func _refresh_static_texts() -> void:
	var language_manager: Variant = get_node_or_null("/root/LanguageManager")
	if language_manager != null:
		title_label.text = language_manager.tr_key("level_select")
		back_button.text = language_manager.tr_key("back")
	else:
		title_label.text = "WYBÓR POZIOMU"
		back_button.text = "POWRÓT"

func _show_world(index: int) -> void:
	current_world_index = wrapi(index, 0, WORLDS.size())
	var world: Dictionary = WORLDS[current_world_index]
	world_title_label.text = str(world["name"])
	world_description_label.text = str(world["description"])
	message_label.text = ""
	_apply_world_colors(world)
	_build_level_buttons(world)

func _build_level_buttons(world: Dictionary) -> void:
	for child in level_buttons_container.get_children():
		child.free()

	var levels: Array = world["levels"]
	var color: Color = world["color"]
	for level_id_value in levels:
		var level_id: int = int(level_id_value)
		var button := Button.new()
		button.custom_minimum_size = Vector2(150, 108)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 26)
		button.add_theme_color_override("font_color", Color("#15100A"))
		button.add_theme_color_override("font_disabled_color", Color("#39434A"))
		button.add_theme_stylebox_override("normal", _make_button_style(color.lightened(0.28)))
		button.add_theme_stylebox_override("hover", _make_button_style(color.lightened(0.38)))
		button.add_theme_stylebox_override("pressed", _make_button_style(color.darkened(0.08)))
		button.add_theme_stylebox_override("disabled", _make_button_style(Color("#A9B2B8")))

		var game_mode := _game_mode_for_level(level_id)
		var mode_label := _mode_label(game_mode)
		var mode_color := _mode_color(game_mode, color)
		button.add_theme_stylebox_override("normal", _make_button_style(mode_color))
		button.add_theme_stylebox_override("hover", _make_button_style(mode_color.lightened(0.12)))
		button.add_theme_stylebox_override("pressed", _make_button_style(mode_color.darkened(0.12)))
		if SaveSystem.is_level_unlocked(level_id):
			button.text = "%d\n%s\n%s" % [level_id, mode_label, _stars_text(SaveSystem.get_level_stars(level_id))]
			button.pressed.connect(_on_level_pressed.bind(level_id))
		else:
			button.text = "🔒 %d\n%s\n☆☆☆" % [level_id, mode_label]
			button.disabled = true

		level_buttons_container.add_child(button)

func _game_mode_for_level(level_id: int) -> String:
	var level_data: Dictionary = LevelDatabase.get_level(level_id)
	return str(level_data.get("game_mode", "route_puzzle"))

func _mode_label(game_mode: String) -> String:
	match game_mode:
		"tower_jump":
			return "Jump"
		"bubble_flight":
			return "Bubble"
		"pipe_connect":
			return "Pipes"
		"river_dodge":
			return "River"
		"memory_ducks":
			return "Memory"
		"star_catch":
			return "Stars"
		"shape_match":
			return "Match"
	return "Puzzle"

func _mode_color(game_mode: String, fallback: Color) -> Color:
	match game_mode:
		"route_puzzle":
			return Color("#72C76B")
		"tower_jump":
			return Color("#6EB7F2")
		"bubble_flight":
			return Color("#A9D9FF")
		"pipe_connect":
			return Color("#F4B84E")
	return fallback.lightened(0.28)

func _stars_text(count: int) -> String:
	var text := ""
	for i in range(3):
		text += "★" if i < count else "☆"
	return text

func _make_button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_width_bottom = 5
	style.border_color = color.darkened(0.36)
	style.corner_radius_top_left = 22
	style.corner_radius_top_right = 22
	style.corner_radius_bottom_right = 22
	style.corner_radius_bottom_left = 22
	return style

func _apply_world_colors(world: Dictionary) -> void:
	var key: String = str(world["key"])
	match key:
		"dark_forest":
			sky.color = Color("#274259")
			water.color = Color("#1E5D67")
			grass.color = Color("#173D2E")
		"cave":
			sky.color = Color("#252A38")
			water.color = Color("#344B68")
			grass.color = Color("#3D344E")
		"meadow":
			sky.color = Color("#8BD7FF")
			water.color = Color("#48B7DF")
			grass.color = Color("#6FCA65")
		"hell":
			sky.color = Color("#743224")
			water.color = Color("#D8642A")
			grass.color = Color("#3B211C")
		"sky":
			sky.color = Color("#9EDCFF")
			water.color = Color("#EAF8FF")
			grass.color = Color("#F2C95C")
		"homecoming":
			sky.color = Color("#F5B66B")
			water.color = Color("#5CBAD1")
			grass.color = Color("#6EBB61")

func _on_prev_world_pressed() -> void:
	_show_world(current_world_index - 1)

func _on_next_world_pressed() -> void:
	_show_world(current_world_index + 1)

func _on_level_pressed(level_id: int) -> void:
	if not SaveSystem.is_level_unlocked(level_id):
		message_label.text = "Poziom jest zablokowany"
		return
	GameState.set_current_level(level_id)
	get_tree().change_scene_to_file(LEVEL_SCENE_PATH)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
