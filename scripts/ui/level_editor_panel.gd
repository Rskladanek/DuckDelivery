extends CanvasLayer

# DEV LEVEL EDITOR - can be adapted later for player-created levels.

const WORLD_OPTIONS: Array[String] = ["dark_forest", "cave", "meadow", "hell", "sky", "homecoming"]

@onready var root: Control = $Root
@onready var panel: PanelContainer = $Root/Panel
@onready var level_info_label: Label = $Root/Panel/Margin/VBox/LevelInfoLabel
@onready var selected_label: Label = $Root/Panel/Margin/VBox/SelectedLabel
@onready var name_edit: LineEdit = $Root/Panel/Margin/VBox/NameEdit
@onready var world_option: OptionButton = $Root/Panel/Margin/VBox/WorldOption
@onready var hint_edit: LineEdit = $Root/Panel/Margin/VBox/HintEdit
@onready var duck_count_label: Label = $Root/Panel/Margin/VBox/DuckRow/DuckCountLabel
@onready var required_ducks_label: Label = $Root/Panel/Margin/VBox/RequiredRow/RequiredDucksLabel
@onready var planks_label: Label = $Root/Panel/Margin/VBox/ItemsGrid/PlanksLabel
@onready var lilies_label: Label = $Root/Panel/Margin/VBox/ItemsGrid/LiliesLabel
@onready var fans_label: Label = $Root/Panel/Margin/VBox/ItemsGrid/FansLabel
@onready var bubbles_label: Label = $Root/Panel/Margin/VBox/ItemsGrid/BubblesLabel
@onready var save_button: Button = get_node_or_null("Root/Panel/Margin/VBox/SaveButton") as Button

var selected_object: Node2D = null
var dragging_selected := false
var duck_count := 1
var required_ducks := 1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_setup_world_options()
	_connect_buttons()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F9:
			toggle_editor()
			get_viewport().set_input_as_handled()
			return
		if root.visible and event.keycode == KEY_DELETE:
			_delete_selected()
			get_viewport().set_input_as_handled()
			return

	if not root.visible:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _is_point_inside_panel(event.position):
				return
			_select_object_at(event.position)
			dragging_selected = selected_object != null
		else:
			dragging_selected = false
	elif event is InputEventMouseMotion and dragging_selected and selected_object != null:
		selected_object.global_position = event.position
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed:
			if _is_point_inside_panel(event.position):
				return
			_select_object_at(event.position)
			dragging_selected = selected_object != null
		else:
			dragging_selected = false
	elif event is InputEventScreenDrag and dragging_selected and selected_object != null:
		selected_object.global_position = event.position
		get_viewport().set_input_as_handled()

func toggle_editor() -> void:
	set_editor_visible(not root.visible)

func set_editor_visible(value: bool) -> void:
	root.visible = value
	var manager: Variant = _get_level_manager()
	if manager != null and manager.has_method("set_editor_mode"):
		manager.set_editor_mode(value)
	if value:
		_refresh_from_manager()
	else:
		dragging_selected = false
		selected_object = null

func _setup_world_options() -> void:
	world_option.clear()
	for world_key in WORLD_OPTIONS:
		world_option.add_item(_world_label(world_key))
		world_option.set_item_metadata(world_option.item_count - 1, world_key)

func _connect_buttons() -> void:
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddStarButton", _add_object.bind("star"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddWallButton", _add_object.bind("wall"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddPlatformButton", _add_object.bind("platform"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddRockButton", _add_object.bind("rock"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddLilyButton", _add_object.bind("lily_pad"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddPlankButton", _add_object.bind("plank"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddFanButton", _add_object.bind("fan"))
	_connect_button("Root/Panel/Margin/VBox/AddGrid/AddBubbleButton", _add_object.bind("bubble"))
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/DeleteButton", _delete_selected)
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/RotateMinusButton", _rotate_selected.bind(-15.0))
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/RotatePlusButton", _rotate_selected.bind(15.0))
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/ScaleMinusButton", _scale_selected.bind(0.9))
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/ScalePlusButton", _scale_selected.bind(1.1))
	_connect_button("Root/Panel/Margin/VBox/TransformGrid/CloseButton", _on_close_pressed)
	_connect_button("Root/Panel/Margin/VBox/DuckRow/DuckMinusButton", _change_duck_count.bind(-1))
	_connect_button("Root/Panel/Margin/VBox/DuckRow/DuckPlusButton", _change_duck_count.bind(1))
	_connect_button("Root/Panel/Margin/VBox/RequiredRow/RequiredMinusButton", _change_required_ducks.bind(-1))
	_connect_button("Root/Panel/Margin/VBox/RequiredRow/RequiredPlusButton", _change_required_ducks.bind(1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/PlanksMinusButton", _change_item_count.bind("plank", -1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/PlanksPlusButton", _change_item_count.bind("plank", 1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/LiliesMinusButton", _change_item_count.bind("lily_pad", -1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/LiliesPlusButton", _change_item_count.bind("lily_pad", 1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/FansMinusButton", _change_item_count.bind("fan", -1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/FansPlusButton", _change_item_count.bind("fan", 1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/BubblesMinusButton", _change_item_count.bind("bubble", -1))
	_connect_button("Root/Panel/Margin/VBox/ItemsGrid/BubblesPlusButton", _change_item_count.bind("bubble", 1))
	_connect_button("Root/Panel/Margin/VBox/SaveButton", _save_level)

func _connect_button(path: String, callback: Callable) -> void:
	var button: Button = get_node_or_null(path) as Button
	if button == null:
		push_warning("LevelEditorPanel: missing button: %s" % path)
		return
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

func _on_close_pressed() -> void:
	set_editor_visible(false)

func _refresh_from_manager() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("export_current_level_data"):
		level_info_label.text = "No LevelManager in current scene"
		return

	var data: Dictionary = manager.export_current_level_data() as Dictionary
	level_info_label.text = "Level %d" % int(data.get("id", 1))
	name_edit.text = str(data.get("name", ""))
	hint_edit.text = str(data.get("hint", ""))
	duck_count = max(1, int(data.get("duck_count", 1)))
	required_ducks = clamp(int(data.get("required_ducks", duck_count)), 1, duck_count)
	_select_world(str(data.get("world", "dark_forest")))
	_refresh_count_labels()
	selected_label.text = "Selected: none"

func _select_world(world_key: String) -> void:
	for i in range(world_option.item_count):
		if str(world_option.get_item_metadata(i)) == world_key:
			world_option.select(i)
			return
	world_option.select(0)

func _selected_world() -> String:
	return str(world_option.get_item_metadata(world_option.selected))

func _refresh_count_labels() -> void:
	var manager: Variant = _get_level_manager()
	duck_count_label.text = str(duck_count)
	required_ducks_label.text = str(required_ducks)
	if manager == null:
		return
	planks_label.text = str(manager.editor_get_available_item("plank"))
	lilies_label.text = str(manager.editor_get_available_item("lily_pad"))
	fans_label.text = str(manager.editor_get_available_item("fan"))
	bubbles_label.text = str(manager.editor_get_available_item("bubble"))

func _add_object(editor_type: String) -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("editor_add_object"):
		return
	selected_object = manager.editor_add_object(editor_type)
	_update_selected_label()

func _delete_selected() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or selected_object == null:
		return
	manager.editor_delete_object(selected_object)
	selected_object = null
	_update_selected_label()

func _rotate_selected(degrees: float) -> void:
	if selected_object == null:
		return
	selected_object.rotation_degrees += degrees

func _scale_selected(multiplier: float) -> void:
	if selected_object == null:
		return
	var next_scale: Vector2 = selected_object.scale * multiplier
	next_scale.x = clamp(next_scale.x, 0.4, 2.5)
	next_scale.y = clamp(next_scale.y, 0.4, 2.5)
	selected_object.scale = next_scale

func _change_duck_count(delta: int) -> void:
	duck_count = max(1, duck_count + delta)
	required_ducks = clamp(required_ducks, 1, duck_count)
	_refresh_count_labels()

func _change_required_ducks(delta: int) -> void:
	required_ducks = clamp(required_ducks + delta, 1, duck_count)
	_refresh_count_labels()

func _change_item_count(item_type: String, delta: int) -> void:
	var manager: Variant = _get_level_manager()
	if manager == null:
		return
	var current: int = manager.editor_get_available_item(item_type)
	manager.editor_set_available_item(item_type, current + delta)
	_refresh_count_labels()

func _save_level() -> void:
	var manager: Variant = _get_level_manager()
	if manager == null or not manager.has_method("save_current_level_override"):
		return
	if manager.has_method("editor_update_basic_data"):
		manager.editor_update_basic_data(name_edit.text, _selected_world(), hint_edit.text, duck_count, required_ducks)
	manager.save_current_level_override()
	var data: Dictionary = manager.export_current_level_data() as Dictionary
	level_info_label.text = "Saved Level %d" % int(data.get("id", 1))

func _select_object_at(point: Vector2) -> void:
	var best: Node2D = null
	var best_distance := 90.0
	for node in get_tree().get_nodes_in_group("editable_level_object"):
		if not (node is Node2D):
			continue
		var node_2d: Node2D = node as Node2D
		var distance: float = node_2d.global_position.distance_to(point)
		if distance < best_distance:
			best = node_2d
			best_distance = distance
	selected_object = best
	_update_selected_label()

func _update_selected_label() -> void:
	if selected_object == null:
		selected_label.text = "Selected: none"
		return
	selected_label.text = "Selected: %s" % str(selected_object.get_meta("editor_type", selected_object.name))

func _is_point_inside_panel(point: Vector2) -> bool:
	return panel.get_global_rect().has_point(point)

func _world_label(world_key: String) -> String:
	match world_key:
		"dark_forest":
			return "Mroczny Las"
		"cave":
			return "Jaskinia"
		"meadow":
			return "Łąka"
		"hell":
			return "Piekło"
		"sky":
			return "Niebo"
		"homecoming":
			return "Powrót do Mamy"
	return world_key

func _get_level_manager() -> Variant:
	var managers: Array = get_tree().get_nodes_in_group("level_manager")
	if managers.size() > 0:
		return managers[0]
	return null
