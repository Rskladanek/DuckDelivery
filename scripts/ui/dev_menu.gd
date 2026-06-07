extends CanvasLayer

# DEV ONLY: disable before release.
const LEVEL_SCENE_PATH := "res://scenes/levels/Level.tscn"
const MAIN_MENU_PATH := "res://scenes/main/MainMenu.tscn"
const LEVEL_SELECT_PATH := "res://scenes/main/LevelSelect.tscn"

@onready var panel: PanelContainer = $Root/Panel
@onready var info_label: Label = $Root/Panel/Margin/VBox/InfoLabel
@onready var level_input: LineEdit = $Root/Panel/Margin/VBox/GoRow/LevelInput

func _ready() -> void:
	layer = 100
	panel.visible = false
	_connect_buttons()
	_refresh_info()

func _process(_delta: float) -> void:
	if panel.visible:
		_refresh_info()

func _unhandled_input(event: InputEvent) -> void:
	if not GameState.dev_mode_enabled:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_F1:
			toggle()
			get_viewport().set_input_as_handled()
		KEY_F2:
			dev_prev_level()
		KEY_F3:
			dev_next_level()
		KEY_F4:
			dev_restart_level()
		KEY_F5:
			dev_win_level()
		KEY_F6:
			unlock_all()
		KEY_F7:
			clear_save()
		KEY_F8:
			dev_collect_all_stars()
		KEY_W:
			if event.ctrl_pressed:
				dev_win_level()
		KEY_N:
			if event.ctrl_pressed:
				dev_next_level()
		KEY_P:
			if event.ctrl_pressed:
				dev_prev_level()

func toggle() -> void:
	if not GameState.dev_mode_enabled:
		return
	panel.visible = not panel.visible
	_refresh_info()

func close() -> void:
	panel.visible = false

func _connect_buttons() -> void:
	$Root/Panel/Margin/VBox/ButtonGrid/PrevButton.pressed.connect(dev_prev_level)
	$Root/Panel/Margin/VBox/ButtonGrid/NextButton.pressed.connect(dev_next_level)
	$Root/Panel/Margin/VBox/ButtonGrid/RestartButton.pressed.connect(dev_restart_level)
	$Root/Panel/Margin/VBox/ButtonGrid/WinButton.pressed.connect(dev_win_level)
	$Root/Panel/Margin/VBox/ButtonGrid/StarsButton.pressed.connect(dev_collect_all_stars)
	$Root/Panel/Margin/VBox/ButtonGrid/UnlockButton.pressed.connect(unlock_all)
	$Root/Panel/Margin/VBox/ButtonGrid/ClearButton.pressed.connect(clear_save)
	$Root/Panel/Margin/VBox/ButtonGrid/MainMenuButton.pressed.connect(func(): get_tree().change_scene_to_file(MAIN_MENU_PATH))
	$Root/Panel/Margin/VBox/ButtonGrid/LevelSelectButton.pressed.connect(func(): get_tree().change_scene_to_file(LEVEL_SELECT_PATH))
	$Root/Panel/Margin/VBox/ButtonGrid/CloseButton.pressed.connect(close)
	$Root/Panel/Margin/VBox/GoRow/GoButton.pressed.connect(_go_to_input_level)

func _refresh_info() -> void:
	var manager: Variant = _get_level_manager()
	var level_data: Dictionary = LevelDatabase.get_level(GameState.current_level_id)
	var lines: Array[String] = ["DEV MENU"]
	if manager != null and manager.has_method("get_dev_info"):
		var info: Dictionary = manager.get_dev_info()
		lines.append("Level: %s / %s" % [info.get("level_id", GameState.current_level_id), LevelDatabase.get_level_count()])
		lines.append("World: %s" % info.get("world", level_data.get("world", "-")))
		lines.append("Game Mode: %s" % info.get("game_mode", level_data.get("game_mode", "route_puzzle")))
		lines.append("Ducks: %s/%s" % [info.get("saved", 0), info.get("ducks", level_data.get("duck_count", 0))])
		lines.append("Stars: %s/%s" % [info.get("stars", 0), info.get("total_stars", 0)])
		lines.append("Mode: %s" % info.get("mode", "-"))
	else:
		lines.append("No LevelManager in current scene")
		lines.append("Level: %d / %d" % [GameState.current_level_id, LevelDatabase.get_level_count()])
		lines.append("World: %s" % level_data.get("world", "-"))
		lines.append("Game Mode: %s" % level_data.get("game_mode", "route_puzzle"))
	info_label.text = "\n".join(PackedStringArray(lines))

func _go_to_input_level() -> void:
	var level_id: int = int(level_input.text)
	if level_id <= 0:
		level_id = GameState.current_level_id
	load_level(level_id)

func load_level(level_id: int) -> void:
	if not LevelDatabase.level_exists(level_id):
		push_warning("Level does not exist: %s" % level_id)
		return
	GameState.set_current_level(level_id)
	get_tree().change_scene_to_file(LEVEL_SCENE_PATH)

func dev_next_level() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("dev_next_level"):
		load_level(min(GameState.current_level_id + 1, LevelDatabase.get_level_count()))
		return
	manager.dev_next_level()

func dev_prev_level() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("dev_prev_level"):
		load_level(max(GameState.current_level_id - 1, 1))
		return
	manager.dev_prev_level()

func dev_restart_level() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("dev_restart_level"):
		load_level(GameState.current_level_id)
		return
	manager.dev_restart_level()

func dev_win_level() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("dev_win_level"):
		return
	manager.dev_win_level()

func dev_collect_all_stars() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("dev_collect_all_stars"):
		return
	manager.dev_collect_all_stars()

func unlock_all() -> void:
	SaveSystem.unlock_all_levels(LevelDatabase.get_level_count())
	_refresh_current_scene_ui()
	_refresh_info()

func clear_save() -> void:
	SaveSystem.clear_save()
	GameState.set_current_level(1)
	_refresh_current_scene_ui()
	_refresh_info()

func _refresh_current_scene_ui() -> void:
	var root: Node = get_tree().current_scene
	if root == null:
		return
	if root.has_method("_show_world"):
		root.call_deferred("_show_world", int(root.get("current_world_index")))

func _get_level_manager() -> Variant:
	var managers: Array = get_tree().get_nodes_in_group("level_manager")
	if managers.size() > 0:
		return managers[0]
	return null
