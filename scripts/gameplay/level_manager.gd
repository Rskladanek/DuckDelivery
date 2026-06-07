extends Node2D

const LEVEL_SCENE_PATH := "res://scenes/levels/Level.tscn"
const MENU_SCENE_PATH := "res://scenes/main/MainMenu.tscn"
const LEVEL_SELECT_SCENE_PATH := "res://scenes/main/LevelSelect.tscn"
const GAME_MODE_ROUTE_PUZZLE := "route_puzzle"
const GAME_MODE_TOWER_JUMP := "tower_jump"
const GAME_MODE_BUBBLE_FLIGHT := "bubble_flight"
const GAME_MODE_PIPE_CONNECT := "pipe_connect"

const DUCK_SCENE := preload("res://scenes/gameplay/Duck.tscn")
const HOME_SCENE := preload("res://scenes/gameplay/Home.tscn")
const PLANK_SCENE := preload("res://scenes/gameplay/Plank.tscn")
const LILY_PAD_SCENE := preload("res://scenes/gameplay/LilyPad.tscn")
const FAN_SCENE := preload("res://scenes/gameplay/Fan.tscn")
const BUBBLE_SCENE := preload("res://scenes/gameplay/Bubble.tscn")
const STAR_SCRIPT := preload("res://scripts/gameplay/star_pickup.gd")
const OBSTACLE_SCRIPT := preload("res://scripts/gameplay/obstacle.gd")
const LEVEL_EDITOR_PANEL_SCENE := preload("res://scenes/ui/LevelEditorPanel.tscn")
const TOWER_JUMP_GAME_SCENE := preload("res://scenes/minigames/TowerJumpGame.tscn")
const BUBBLE_FLIGHT_GAME_SCENE := preload("res://scenes/minigames/BubbleFlightGame.tscn")
const PIPE_CONNECT_GAME_SCENE := preload("res://scenes/minigames/PipeConnectGame.tscn")

const WORLD_STORIES := {
	"dark_forest": "Kaczuszka zgubiła się w mrocznym lesie...",
	"cave": "Po wyjściu z lasu trafiła do głębokiej jaskini.",
	"meadow": "Wreszcie zobaczyła jasną łąkę.",
	"hell": "Ale przed nią była jeszcze bajkowa kraina ognia...",
	"sky": "Potem wzniosła się aż do nieba.",
	"homecoming": "Na końcu odnalazła drogę do mamy."
}

@onready var hud: CanvasLayer = $HUD
@onready var background: Node2D = $Background

var level_data: Dictionary = {}
var current_available_items: Dictionary = {}
var ducks: Array[CharacterBody2D] = []
var draggable_items: Array[Node] = []
var stars: Array[Area2D] = []
var dynamic_nodes: Array[Node] = []
var duck_spawn_marker: Node2D = null
var editor_panel: CanvasLayer = null
var active_minigame: Node = null
var current_game_mode := GAME_MODE_ROUTE_PUZZLE

var saved_count := 0
var collected_stars := 0
var total_ducks := 1
var required_ducks := 1
var total_stars := 0
var running := false
var level_completed := false
var is_paused := false
var override_result_stars := -1

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	if event.keycode == KEY_ESCAPE:
		toggle_pause()
		return
	if event.keycode == KEY_F9:
		_toggle_level_editor()
		return
	if event.keycode == KEY_M and is_paused:
		_go_to_menu()
		return

	# Debug/dev helper for quick level progression while tuning gameplay.
	if event.keycode == KEY_N:
		_go_to_next_level()
	elif event.keycode == KEY_W:
		_debug_force_complete_level()
	elif event.keycode == KEY_R and not _is_dragging_item():
		reset_level()

func _ready() -> void:
	add_to_group("level_manager")
	hud.start_pressed.connect(start_level)
	hud.stop_pressed.connect(stop_level)
	hud.reset_pressed.connect(reset_level)
	hud.pause_pressed.connect(pause_level)
	hud.resume_pressed.connect(resume_level)
	hud.menu_pressed.connect(_go_to_menu)
	hud.level_select_pressed.connect(_go_to_level_select)
	hud.next_pressed.connect(_go_to_next_level)
	hud.repeat_pressed.connect(reset_level)
	if hud.has_signal("dev_editor_requested"):
		hud.connect("dev_editor_requested", Callable(self, "_toggle_level_editor"))
	_ensure_level_editor_panel()

	_load_current_level()

func _load_current_level() -> void:
	var requested_level_id: int = GameState.current_level_id
	if not LevelDatabase.has_level(requested_level_id):
		requested_level_id = 1
		GameState.set_current_level(1)

	var loaded_data: Dictionary = LevelDatabase.get_level(requested_level_id).duplicate(true)
	var custom_level_storage: Variant = _get_custom_level_storage()
	if custom_level_storage != null and custom_level_storage.has_custom_level(requested_level_id):
		var custom_data: Dictionary = custom_level_storage.load_custom_level(requested_level_id)
		if not custom_data.is_empty():
			loaded_data = custom_data
	apply_level_data(loaded_data)

func apply_level_data(data: Dictionary) -> void:
	_clear_dynamic_nodes()
	_clear_active_minigame()

	level_data = data.duplicate(true)
	current_game_mode = str(level_data.get("game_mode", GAME_MODE_ROUTE_PUZZLE))
	match current_game_mode:
		GAME_MODE_ROUTE_PUZZLE:
			_apply_route_puzzle_data()
		GAME_MODE_TOWER_JUMP:
			_apply_tower_jump_data()
		GAME_MODE_BUBBLE_FLIGHT:
			_apply_signal_minigame_data(BUBBLE_FLIGHT_GAME_SCENE, GAME_MODE_BUBBLE_FLIGHT, "Przytrzymaj ekran, żeby unieść bańkę.")
		GAME_MODE_PIPE_CONNECT:
			_apply_signal_minigame_data(PIPE_CONNECT_GAME_SCENE, GAME_MODE_PIPE_CONNECT, "Obracaj rury i połącz start z domkiem.")
		_:
			push_warning("Unknown game_mode '%s'. Falling back to route_puzzle." % current_game_mode)
			current_game_mode = GAME_MODE_ROUTE_PUZZLE
			_apply_route_puzzle_data()

func _apply_route_puzzle_data() -> void:
	var requested_level_id: int = int(level_data.get("id", GameState.current_level_id))
	var world_key: String = str(level_data.get("world", "staw_startowy"))
	total_ducks = int(level_data.get("duck_count", 1))
	required_ducks = int(level_data.get("required_ducks", total_ducks))
	var star_positions: Array = level_data.get("star_positions", [])
	var available_items: Dictionary = level_data.get("available_items", {})
	current_available_items = available_items.duplicate(true)
	var obstacles: Array = level_data.get("obstacles", [])
	var placed_elements: Array = level_data.get("placed_static_elements", [])
	total_stars = star_positions.size()
	saved_count = 0
	collected_stars = 0
	running = false
	level_completed = false
	is_paused = false
	override_result_stars = -1

	_create_home(_array_to_vector2(level_data.get("home_position", [1120, 500])))
	_create_duck_spawn_marker(_array_to_vector2(level_data.get("start_position", [120, 400])))
	_create_ducks(_array_to_vector2(level_data.get("start_position", [120, 400])), total_ducks)
	_create_items(available_items, placed_elements)
	_create_stars(star_positions)
	_create_obstacles(obstacles)

	if background.has_method("set_world_theme"):
		background.set_world_theme(world_key)
	if hud.has_method("set_world_theme"):
		hud.set_world_theme(world_key)
	if hud.has_method("set_game_mode"):
		hud.set_game_mode(GAME_MODE_ROUTE_PUZZLE)
	hud.hide_win_panel()
	hud.hide_pause_panel()
	hud.set_level(int(level_data.get("id", requested_level_id)))
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	hud.set_status(str(level_data.get("hint", "Ustaw trasę dla kaczuszek.")))
	hud.set_build_mode(true)
	if _is_first_level_in_world(int(level_data.get("id", requested_level_id))) and hud.has_method("show_story_text"):
		hud.show_story_text(str(WORLD_STORIES.get(world_key, "Kaczuszka rusza dalej...")))

func _apply_tower_jump_data() -> void:
	var requested_level_id: int = int(level_data.get("id", GameState.current_level_id))
	var world_key: String = str(level_data.get("world", "dark_forest"))
	var tower_data: Dictionary = level_data.get("tower_jump", {})
	var star_positions: Array = tower_data.get("star_positions", [])

	total_ducks = 1
	required_ducks = 1
	total_stars = star_positions.size()
	saved_count = 0
	collected_stars = 0
	running = true
	level_completed = false
	is_paused = false
	override_result_stars = -1
	current_available_items.clear()

	if background.has_method("set_world_theme"):
		background.set_world_theme(world_key)
	if hud.has_method("set_world_theme"):
		hud.set_world_theme(world_key)
	if hud.has_method("set_game_mode"):
		hud.set_game_mode(GAME_MODE_TOWER_JUMP)
	hud.hide_win_panel()
	hud.hide_pause_panel()
	hud.set_level(int(level_data.get("id", requested_level_id)))
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	hud.set_status(str(level_data.get("hint", "Wskakuj po platformach do mamy.")))
	hud.set_build_mode(false)

	active_minigame = TOWER_JUMP_GAME_SCENE.instantiate()
	active_minigame.name = "TowerJumpGame"
	add_child(active_minigame)
	active_minigame.connect("stars_changed", Callable(self, "_on_tower_jump_stars_changed"))
	active_minigame.connect("goal_reached", Callable(self, "_on_tower_jump_goal_reached"))
	active_minigame.call("setup", level_data)

	if _is_first_level_in_world(int(level_data.get("id", requested_level_id))) and hud.has_method("show_story_text"):
		hud.show_story_text(str(WORLD_STORIES.get(world_key, "Kaczuszka rusza dalej...")))

func _apply_signal_minigame_data(scene: PackedScene, game_mode: String, default_hint: String) -> void:
	var requested_level_id: int = int(level_data.get("id", GameState.current_level_id))
	var world_key: String = str(level_data.get("world", "dark_forest"))
	var total_from_data: int = _get_minigame_total_stars(game_mode)

	total_ducks = 1
	required_ducks = 1
	total_stars = total_from_data
	saved_count = 0
	collected_stars = 0
	running = true
	level_completed = false
	is_paused = false
	override_result_stars = -1
	current_available_items.clear()

	if background.has_method("set_world_theme"):
		background.set_world_theme(world_key)
	if hud.has_method("set_world_theme"):
		hud.set_world_theme(world_key)
	if hud.has_method("set_game_mode"):
		hud.set_game_mode(game_mode)
	hud.hide_win_panel()
	hud.hide_pause_panel()
	hud.set_level(int(level_data.get("id", requested_level_id)))
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	hud.set_status(str(level_data.get("hint", default_hint)))
	hud.set_build_mode(false)

	active_minigame = scene.instantiate()
	active_minigame.name = _display_game_mode_name(game_mode)
	add_child(active_minigame)
	if active_minigame.has_signal("stars_changed"):
		active_minigame.connect("stars_changed", Callable(self, "_on_minigame_stars_changed"))
	if active_minigame.has_signal("minigame_completed"):
		active_minigame.connect("minigame_completed", Callable(self, "_on_minigame_completed"))
	active_minigame.call("setup", level_data)

	if _is_first_level_in_world(int(level_data.get("id", requested_level_id))) and hud.has_method("show_story_text"):
		hud.show_story_text(str(WORLD_STORIES.get(world_key, "Kaczuszka rusza dalej...")))

func start_level() -> void:
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE:
		return
	if running or level_completed or is_paused:
		return

	running = true
	hud.set_running_mode(true)
	for item in draggable_items:
		if item.has_method("set_active"):
			item.set_active(false)
	for duck in ducks:
		if is_instance_valid(duck):
			duck.start_duck()

func reset_level() -> void:
	resume_level()
	if level_completed:
		_load_current_level()
		return

	_load_current_level()

func stop_level() -> void:
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE:
		return
	if not running or level_completed or is_paused:
		return

	running = false
	saved_count = 0
	collected_stars = 0
	hud.hide_win_panel()
	hud.set_build_mode(true)
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)

	for duck in ducks:
		if is_instance_valid(duck):
			duck.reset_duck()
	for star in stars:
		if is_instance_valid(star):
			star.set("collected_already", false)
			star.show()
	for item in draggable_items:
		if item.has_method("set_active"):
			item.set_active(true)

func _on_duck_saved() -> void:
	if level_completed:
		return

	saved_count += 1
	hud.set_saved(saved_count, total_ducks)

	if saved_count >= required_ducks:
		_complete_level()

func _on_duck_lost() -> void:
	if level_completed:
		return
	hud.set_status("Spróbuj inaczej. Popraw trasę i kliknij START.")
	stop_level()

func _on_star_collected(_star: Area2D) -> void:
	collected_stars += 1
	hud.set_stars(collected_stars, total_stars)

func _on_tower_jump_stars_changed(count: int, total: int) -> void:
	collected_stars = count
	total_stars = total
	hud.set_stars(collected_stars, total_stars)

func _on_tower_jump_goal_reached(saved: int, total: int, stars_count: int, stars_total: int) -> void:
	if level_completed:
		return
	saved_count = saved
	total_ducks = total
	required_ducks = min(required_ducks, total_ducks)
	collected_stars = stars_count
	total_stars = stars_total
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	_complete_level()

func _on_minigame_stars_changed(count: int, total: int) -> void:
	collected_stars = count
	total_stars = total
	hud.set_stars(collected_stars, total_stars)

func _on_minigame_completed(stars_count: int, stars_total: int, rating: int) -> void:
	if level_completed:
		return
	saved_count = 1
	total_ducks = 1
	required_ducks = 1
	collected_stars = stars_count
	total_stars = stars_total
	override_result_stars = clamp(rating, 1, 3)
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	_complete_level()

func _complete_level() -> void:
	level_completed = true
	running = false
	is_paused = false
	_set_gameplay_process_enabled(true)
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE and is_instance_valid(active_minigame):
		active_minigame.process_mode = Node.PROCESS_MODE_DISABLED
	hud.hide_pause_panel()
	var level_id: int = int(level_data.get("id", GameState.current_level_id))
	var earned_stars: int = _calculate_result_stars()
	var next_level_id: int = level_id + 1
	var has_next: bool = LevelDatabase.has_level(next_level_id)

	SaveSystem.complete_level(level_id)
	SaveSystem.set_level_stars(level_id, earned_stars)
	if has_next:
		SaveSystem.unlock_level(next_level_id)

	hud.set_build_mode(false)
	if level_id == 24 and hud.has_method("show_final_panel"):
		hud.show_final_panel()
	else:
		hud.show_win_panel(saved_count, total_ducks, earned_stars, has_next)

func _debug_force_complete_level() -> void:
	if level_completed:
		return
	if active_minigame != null and active_minigame.has_method("dev_win_level"):
		active_minigame.call("dev_win_level")
		return
	if active_minigame != null and active_minigame.has_method("force_complete"):
		active_minigame.call("force_complete")
		return
	saved_count = max(saved_count, required_ducks)
	collected_stars = total_stars
	hud.set_saved(saved_count, total_ducks)
	hud.set_stars(collected_stars, total_stars)
	_complete_level()

func dev_go_to_level(level_id: int) -> void:
	if not LevelDatabase.level_exists(level_id):
		push_warning("Level does not exist: %s" % level_id)
		return
	resume_level()
	GameState.set_current_level(level_id)
	get_tree().change_scene_to_file(LEVEL_SCENE_PATH)

func dev_next_level() -> void:
	dev_go_to_level(min(GameState.current_level_id + 1, LevelDatabase.get_level_count()))

func dev_prev_level() -> void:
	dev_go_to_level(max(GameState.current_level_id - 1, 1))

func dev_restart_level() -> void:
	reset_level()

func dev_win_level() -> void:
	_debug_force_complete_level()

func dev_collect_all_stars() -> void:
	if active_minigame != null and active_minigame.has_method("collect_all_stars"):
		active_minigame.call("collect_all_stars")
		return
	collected_stars = total_stars
	for star in stars:
		if is_instance_valid(star):
			star.set("collected_already", true)
			star.hide()
	hud.set_stars(collected_stars, total_stars)

func set_editor_mode(enabled: bool) -> void:
	is_paused = enabled
	_set_gameplay_process_enabled(not enabled)

func export_current_level_data() -> Dictionary:
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE:
		return level_data.duplicate(true)
	var data: Dictionary = level_data.duplicate(true)
	var level_id: int = int(data.get("id", GameState.current_level_id))
	data["id"] = level_id
	data["duck_count"] = total_ducks
	data["required_ducks"] = required_ducks
	data["start_position"] = _vector2_to_array(_get_duck_spawn_position())
	data["home_position"] = _vector2_to_array(_get_home_position())
	data["star_positions"] = _export_positions_for_types(["star"])
	data["obstacles"] = _export_obstacles()
	data["placed_static_elements"] = _export_static_elements()
	data["available_items"] = current_available_items.duplicate(true)
	return data

func save_current_level_override() -> void:
	var level_id: int = int(level_data.get("id", GameState.current_level_id))
	var custom_level_storage: Variant = _get_custom_level_storage()
	if custom_level_storage != null:
		custom_level_storage.save_custom_level(level_id, export_current_level_data())
	hud.set_status("Zapisano custom level do user://custom_levels/level_%d.json" % level_id)

func editor_update_basic_data(level_name: String, world_key: String, hint: String, duck_amount: int, required_amount: int) -> void:
	level_data["name"] = level_name
	level_data["world"] = world_key
	level_data["hint"] = hint
	total_ducks = max(1, duck_amount)
	required_ducks = clamp(required_amount, 1, total_ducks)

func editor_add_object(editor_type: String) -> Node2D:
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE:
		hud.set_status("Edytor obiektów działa teraz tylko dla route_puzzle.")
		return null
	var position: Vector2 = Vector2(640, 360)
	var created: Node2D = null
	match editor_type:
		"star":
			created = _create_star_at(position)
		"wall", "platform", "rock":
			created = _create_obstacle_at(editor_type, position)
		"plank", "lily_pad", "fan", "bubble":
			created = _create_static_item_at(editor_type, position)
	if created != null:
		hud.set_status("Dodano: %s" % editor_type)
	return created

func editor_delete_object(node: Node) -> void:
	if node == null or not node.is_in_group("editable_level_object"):
		return
	if node == duck_spawn_marker:
		hud.set_status("Spawn kaczki można przesuwać, ale nie usuwać.")
		return
	if dynamic_nodes.has(node):
		dynamic_nodes.erase(node)
	if stars.has(node):
		stars.erase(node)
	node.queue_free()

func editor_set_available_item(item_type: String, value: int) -> void:
	if not current_available_items.has(item_type):
		current_available_items[item_type] = 0
	current_available_items[item_type] = max(0, value)

func editor_get_available_item(item_type: String) -> int:
	return int(current_available_items.get(item_type, 0))

func get_dev_info() -> Dictionary:
	var minigame_info: Dictionary = {}
	if active_minigame != null and active_minigame.has_method("get_dev_info"):
		minigame_info = active_minigame.call("get_dev_info")
	return {
		"level_id": int(level_data.get("id", GameState.current_level_id)),
		"world": str(level_data.get("world", "-")),
		"game_mode": current_game_mode,
		"ducks": total_ducks,
		"saved": saved_count,
		"stars": collected_stars,
		"total_stars": total_stars,
		"mode": _get_dev_mode(),
		"minigame_mode": minigame_info.get("mode", "")
	}

func _get_dev_mode() -> String:
	if level_completed:
		return "completed"
	if is_paused:
		return "paused"
	if running:
		return "running"
	return "build"

func _is_dragging_item() -> bool:
	for item in draggable_items:
		if is_instance_valid(item) and bool(item.get("dragging")):
			return true
	return false

func _calculate_result_stars() -> int:
	if override_result_stars > 0:
		return override_result_stars
	if saved_count < required_ducks:
		return 0
	if current_game_mode != GAME_MODE_ROUTE_PUZZLE:
		if total_stars > 0 and collected_stars >= total_stars:
			return 3
		if collected_stars >= min(2, total_stars):
			return 2
		return 1
	if saved_count < total_ducks:
		return 1
	if total_stars > 0 and collected_stars >= total_stars:
		return 3
	return 2

func _go_to_next_level() -> void:
	resume_level()
	var next_level_id: int = int(level_data.get("id", GameState.current_level_id)) + 1
	if LevelDatabase.has_level(next_level_id):
		GameState.set_current_level(next_level_id)
		get_tree().change_scene_to_file(LEVEL_SCENE_PATH)
	else:
		get_tree().change_scene_to_file(LEVEL_SELECT_SCENE_PATH)

func _go_to_menu() -> void:
	resume_level()
	get_tree().change_scene_to_file(MENU_SCENE_PATH)

func _go_to_level_select() -> void:
	resume_level()
	get_tree().change_scene_to_file(LEVEL_SELECT_SCENE_PATH)

func toggle_pause() -> void:
	if level_completed:
		return
	if is_paused:
		resume_level()
	else:
		pause_level()

func pause_level() -> void:
	if level_completed or is_paused:
		return
	is_paused = true
	_set_gameplay_process_enabled(false)
	hud.show_pause_panel()

func resume_level() -> void:
	if not is_paused:
		return
	is_paused = false
	_set_gameplay_process_enabled(true)
	hud.hide_pause_panel()

func _set_gameplay_process_enabled(enabled: bool) -> void:
	var mode := Node.PROCESS_MODE_INHERIT if enabled else Node.PROCESS_MODE_DISABLED
	for node in dynamic_nodes:
		if is_instance_valid(node):
			node.process_mode = mode
	if is_instance_valid(active_minigame):
		active_minigame.process_mode = mode
	background.process_mode = mode

func _clear_dynamic_nodes() -> void:
	for node in dynamic_nodes:
		if is_instance_valid(node):
			node.free()
	dynamic_nodes.clear()
	ducks.clear()
	draggable_items.clear()
	stars.clear()
	duck_spawn_marker = null

	for child_name in ["Duck", "Home", "Plank", "LilyPad", "Fan", "Bubble"]:
		var child: Node = get_node_or_null(child_name)
		if child:
			child.free()

func _clear_active_minigame() -> void:
	if is_instance_valid(active_minigame):
		active_minigame.free()
	active_minigame = null

func _get_minigame_total_stars(game_mode: String) -> int:
	match game_mode:
		GAME_MODE_BUBBLE_FLIGHT:
			var bubble_data: Dictionary = level_data.get("bubble_flight", {})
			var bubble_stars: Array = bubble_data.get("star_positions", [])
			return bubble_stars.size()
		GAME_MODE_PIPE_CONNECT:
			return 3
	return 0

func _display_game_mode_name(game_mode: String) -> String:
	match game_mode:
		GAME_MODE_BUBBLE_FLIGHT:
			return "BubbleFlightGame"
		GAME_MODE_PIPE_CONNECT:
			return "PipeConnectGame"
		GAME_MODE_TOWER_JUMP:
			return "TowerJumpGame"
	return "RoutePuzzleGame"

func _create_home(position: Vector2) -> void:
	var home := HOME_SCENE.instantiate()
	home.name = "Home"
	home.position = position
	_mark_editable(home, "home")
	add_child(home)
	dynamic_nodes.append(home)

func _create_duck_spawn_marker(position: Vector2) -> void:
	duck_spawn_marker = Node2D.new()
	duck_spawn_marker.name = "DuckSpawn"
	duck_spawn_marker.position = position
	var marker := Polygon2D.new()
	marker.color = Color(1.0, 0.85, 0.1, 0.82)
	marker.polygon = PackedVector2Array([Vector2(0, -22), Vector2(22, 0), Vector2(0, 22), Vector2(-22, 0)])
	duck_spawn_marker.add_child(marker)
	var label := Label.new()
	label.text = "SPAWN"
	label.position = Vector2(-34, 22)
	label.add_theme_font_size_override("font_size", 14)
	duck_spawn_marker.add_child(label)
	_mark_editable(duck_spawn_marker, "duck_spawn")
	add_child(duck_spawn_marker)
	dynamic_nodes.append(duck_spawn_marker)

func _create_ducks(start_position: Vector2, count: int) -> void:
	for i in range(count):
		var duck: CharacterBody2D = DUCK_SCENE.instantiate()
		duck.name = "Duck%d" % (i + 1)
		duck.position = start_position + Vector2(0, i * 34)
		duck.reached_home.connect(_on_duck_saved)
		duck.duck_lost.connect(_on_duck_lost)
		add_child(duck)
		ducks.append(duck)
		dynamic_nodes.append(duck)

func _create_items(available_items: Dictionary, placed_elements: Array = []) -> void:
	var scenes := {
		"plank": PLANK_SCENE,
		"lily_pad": LILY_PAD_SCENE,
		"fan": FAN_SCENE,
		"bubble": BUBBLE_SCENE
	}
	var item_index := 0

	for element_data in placed_elements:
		if typeof(element_data) != TYPE_DICTIONARY:
			continue
		var item_type: String = str(element_data.get("type", ""))
		if not scenes.has(item_type):
			continue
		var scene: PackedScene = scenes[item_type]
		var item: Node2D = scene.instantiate()
		item.name = "Static%s%d" % [_display_item_name(item_type), item_index + 1]
		item.position = _array_to_vector2(element_data.get("position", [260 + item_index * 120, 500]))
		item.rotation_degrees = float(element_data.get("rotation_degrees", element_data.get("rotation", 0.0)))
		item.scale = _array_to_vector2(element_data.get("scale", [1.0, 1.0]))
		add_child(item)
		if item.has_method("set_active"):
			item.set_active(false)
		_mark_editable(item, item_type)
		item.set_meta("editor_static", true)
		dynamic_nodes.append(item)
		item_index += 1

	for item_type in ["plank", "lily_pad", "fan", "bubble"]:
		var count: int = int(available_items.get(item_type, 0))
		for i in range(count):
			var scene: PackedScene = scenes[item_type]
			var item: Node2D = scene.instantiate()
			item.name = "%s%d" % [_display_item_name(item_type), i + 1]
			item.position = Vector2(210 + (item_index % 8) * 122, 500 + int(item_index / 8) * 58)
			add_child(item)
			draggable_items.append(item)
			dynamic_nodes.append(item)
			item_index += 1

func _create_stars(star_positions: Array) -> void:
	for star_position in star_positions:
		_create_star_at(_array_to_vector2(star_position))

func _create_obstacles(obstacles: Array) -> void:
	for obstacle_data in obstacles:
		if typeof(obstacle_data) != TYPE_DICTIONARY:
			continue
		var obstacle_type: String = str(obstacle_data.get("type", "wall"))
		var obstacle: Node2D = _create_obstacle_at(
			obstacle_type,
			_array_to_vector2(obstacle_data.get("position", [640, 520])),
			_array_to_vector2(obstacle_data.get("size", [120, 34]))
		)
		obstacle.rotation_degrees = float(obstacle_data.get("rotation_degrees", obstacle_data.get("rotation", 0.0)))
		obstacle.scale = _array_to_vector2(obstacle_data.get("scale", [1.0, 1.0]))

func _create_star_at(position: Vector2) -> Area2D:
	var star := Area2D.new()
	star.name = "Star"
	star.set_script(STAR_SCRIPT)
	star.position = position
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	shape.shape = circle
	star.add_child(shape)
	star.connect("collected", Callable(self, "_on_star_collected"))
	_mark_editable(star, "star")
	add_child(star)
	stars.append(star)
	dynamic_nodes.append(star)
	return star

func _create_obstacle_at(obstacle_type: String, position: Vector2, size: Vector2 = Vector2.ZERO) -> Node2D:
	var obstacle := StaticBody2D.new()
	obstacle.name = "Obstacle"
	obstacle.set_script(OBSTACLE_SCRIPT)
	obstacle.position = position
	var final_size := size
	if final_size == Vector2.ZERO:
		match obstacle_type:
			"platform":
				final_size = Vector2(190, 28)
			"rock":
				final_size = Vector2(84, 84)
			_:
				final_size = Vector2(48, 170)
	add_child(obstacle)
	obstacle.call("setup", final_size, obstacle_type)
	_mark_editable(obstacle, obstacle_type)
	dynamic_nodes.append(obstacle)
	return obstacle

func _create_static_item_at(item_type: String, position: Vector2) -> Node2D:
	var scenes := {
		"plank": PLANK_SCENE,
		"lily_pad": LILY_PAD_SCENE,
		"fan": FAN_SCENE,
		"bubble": BUBBLE_SCENE
	}
	if not scenes.has(item_type):
		return null
	var scene: PackedScene = scenes[item_type]
	var item: Node2D = scene.instantiate()
	item.name = "Static%s" % _display_item_name(item_type)
	item.position = position
	add_child(item)
	if item.has_method("set_active"):
		item.set_active(false)
	_mark_editable(item, item_type)
	item.set_meta("editor_static", true)
	dynamic_nodes.append(item)
	return item

func _mark_editable(node: Node, editor_type: String) -> void:
	node.add_to_group("editable_level_object")
	node.set_meta("editor_type", editor_type)

func _get_duck_spawn_position() -> Vector2:
	if is_instance_valid(duck_spawn_marker):
		return duck_spawn_marker.position
	if ducks.size() > 0 and is_instance_valid(ducks[0]):
		var duck_start: Variant = ducks[0].get("start_position")
		if duck_start is Vector2:
			return duck_start
	return _array_to_vector2(level_data.get("start_position", [120, 400]))

func _get_home_position() -> Vector2:
	for node in get_tree().get_nodes_in_group("editable_level_object"):
		if node.get_meta("editor_type", "") == "home":
			var node_2d: Node2D = node as Node2D
			return node_2d.position
	return _array_to_vector2(level_data.get("home_position", [1120, 500]))

func _export_positions_for_types(types: Array[String]) -> Array:
	var result: Array = []
	for node in get_tree().get_nodes_in_group("editable_level_object"):
		var editor_type: String = str(node.get_meta("editor_type", ""))
		if types.has(editor_type) and node is Node2D:
			result.append(_vector2_to_array((node as Node2D).position))
	return result

func _export_obstacles() -> Array:
	var result: Array = []
	for node in get_tree().get_nodes_in_group("editable_level_object"):
		var editor_type: String = str(node.get_meta("editor_type", ""))
		if not ["wall", "platform", "rock", "gate", "ceiling_block", "floor_block"].has(editor_type):
			continue
		var node_2d: Node2D = node as Node2D
		var item: Dictionary = {
			"type": editor_type,
			"position": _vector2_to_array(node_2d.position),
			"rotation": node_2d.rotation_degrees,
			"scale": _vector2_to_array(node_2d.scale)
		}
		var size: Variant = node.get("obstacle_size")
		if size is Vector2:
			item["size"] = _vector2_to_array(size)
		result.append(item)
	return result

func _export_static_elements() -> Array:
	var result: Array = []
	for node in get_tree().get_nodes_in_group("editable_level_object"):
		var editor_type: String = str(node.get_meta("editor_type", ""))
		if not ["plank", "lily_pad", "fan", "bubble"].has(editor_type):
			continue
		if not bool(node.get_meta("editor_static", false)):
			continue
		var node_2d: Node2D = node as Node2D
		result.append({
			"type": editor_type,
			"position": _vector2_to_array(node_2d.position),
			"rotation": node_2d.rotation_degrees,
			"scale": _vector2_to_array(node_2d.scale)
		})
	return result

func _array_to_vector2(value) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO

func _vector2_to_array(value: Vector2) -> Array:
	return [round(value.x), round(value.y)]

func _display_item_name(item_type: String) -> String:
	match item_type:
		"plank":
			return "Plank"
		"lily_pad":
			return "LilyPad"
		"fan":
			return "Fan"
		"bubble":
			return "Bubble"
	return "Item"

func _is_first_level_in_world(level_id: int) -> bool:
	return level_id in [1, 5, 9, 13, 17, 21]

func _ensure_level_editor_panel() -> void:
	editor_panel = get_node_or_null("LevelEditorPanel") as CanvasLayer
	if editor_panel == null:
		editor_panel = LEVEL_EDITOR_PANEL_SCENE.instantiate()
		editor_panel.name = "LevelEditorPanel"
		add_child(editor_panel)

func _toggle_level_editor() -> void:
	_ensure_level_editor_panel()
	if editor_panel != null and editor_panel.has_method("toggle_editor"):
		editor_panel.call("toggle_editor")

func _get_custom_level_storage() -> Variant:
	return get_node_or_null("/root/CustomLevelStorage")
