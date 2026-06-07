extends CanvasLayer

signal start_pressed
signal stop_pressed
signal reset_pressed
signal menu_pressed
signal pause_pressed
signal resume_pressed
signal level_select_pressed
signal next_pressed
signal repeat_pressed
signal dev_editor_requested

@onready var level_label: Label = $Root/TopBar/TopMargin/TopRow/LevelLabel
@onready var saved_label: Label = $Root/TopBar/TopMargin/TopRow/SavedLabel
@onready var stars_label: Label = $Root/TopBar/TopMargin/TopRow/StarsLabel
@onready var top_bar: PanelContainer = $Root/TopBar
@onready var bottom_bar: PanelContainer = $Root/BottomBar
@onready var pause_button: Button = $Root/TopBar/TopMargin/TopRow/PauseButton
@onready var start_button: Button = $Root/BottomBar/BottomMargin/BottomStack/BottomRow/StartButton
@onready var stop_button: Button = $Root/BottomBar/BottomMargin/BottomStack/BottomRow/StopButton
@onready var reset_button: Button = $Root/BottomBar/BottomMargin/BottomStack/BottomRow/ResetButton
@onready var hint_label: Label = $Root/BottomBar/BottomMargin/BottomStack/HintLabel
@onready var win_overlay: ColorRect = $Root/WinOverlay
@onready var win_title: Label = $Root/WinOverlay/WinCenter/WinPanel/WinMargin/WinBox/WinTitle
@onready var win_text: Label = $Root/WinOverlay/WinCenter/WinPanel/WinMargin/WinBox/WinText
@onready var next_button: Button = $Root/WinOverlay/WinCenter/WinPanel/WinMargin/WinBox/NextButton
@onready var repeat_button: Button = $Root/WinOverlay/WinCenter/WinPanel/WinMargin/WinBox/RepeatButton
@onready var menu_button: Button = $Root/WinOverlay/WinCenter/WinPanel/WinMargin/WinBox/MenuButton
@onready var pause_overlay: ColorRect = $Root/PauseOverlay
@onready var resume_button: Button = $Root/PauseOverlay/PauseCenter/PausePanel/PauseMargin/PauseBox/ResumeButton
@onready var pause_reset_button: Button = $Root/PauseOverlay/PauseCenter/PausePanel/PauseMargin/PauseBox/PauseResetButton
@onready var level_select_button: Button = $Root/PauseOverlay/PauseCenter/PausePanel/PauseMargin/PauseBox/LevelSelectButton
@onready var main_menu_button: Button = $Root/PauseOverlay/PauseCenter/PausePanel/PauseMargin/PauseBox/MainMenuButton
@onready var story_overlay: ColorRect = $Root/StoryOverlay
@onready var story_label: Label = $Root/StoryOverlay/StoryLabel

var level_label_tap_count := 0
var level_label_tap_timer := 0.0

func _ready() -> void:
	_apply_button_text_colors()
	level_label.mouse_filter = Control.MOUSE_FILTER_STOP
	level_label.gui_input.connect(_on_level_label_gui_input)
	pause_button.pressed.connect(func(): pause_pressed.emit())
	start_button.pressed.connect(func(): start_pressed.emit())
	stop_button.pressed.connect(func(): stop_pressed.emit())
	reset_button.pressed.connect(func(): reset_pressed.emit())
	next_button.pressed.connect(func(): next_pressed.emit())
	repeat_button.pressed.connect(func(): repeat_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())
	resume_button.pressed.connect(func(): resume_pressed.emit())
	pause_reset_button.pressed.connect(func(): reset_pressed.emit())
	level_select_button.pressed.connect(func(): level_select_pressed.emit())
	main_menu_button.pressed.connect(func(): menu_pressed.emit())
	hide_win_panel()
	hide_pause_panel()
	set_build_mode(true)

func _process(delta: float) -> void:
	if level_label_tap_count <= 0:
		return
	level_label_tap_timer -= delta
	if level_label_tap_timer <= 0.0:
		level_label_tap_count = 0

func _on_level_label_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_register_level_label_tap()
	elif event is InputEventScreenTouch and event.pressed:
		_register_level_label_tap()

func _register_level_label_tap() -> void:
	level_label_tap_count += 1
	level_label_tap_timer = 1.6
	if level_label_tap_count >= 5:
		level_label_tap_count = 0
		dev_editor_requested.emit()

func set_saved(count: int, total: int) -> void:
	saved_label.text = "Kaczki: %d/%d" % [count, total]

func set_stars(count: int, total: int = 3) -> void:
	stars_label.text = "Gwiazdki: %d/%d" % [count, total]

func set_level(value: int) -> void:
	level_label.text = "Level: %d" % value

func set_world_theme(world_key: String) -> void:
	var style := top_bar.get_theme_stylebox("panel").duplicate()
	var flat_style := style as StyleBoxFlat
	if flat_style:
		flat_style.bg_color = _hud_color_for_world(world_key)
		top_bar.add_theme_stylebox_override("panel", flat_style)

func set_status(text: String) -> void:
	hint_label.text = text

func set_game_mode(game_mode: String) -> void:
	var is_route_puzzle := game_mode == "route_puzzle"
	start_button.visible = is_route_puzzle
	stop_button.visible = is_route_puzzle
	bottom_bar.visible = true

func set_build_mode(is_building: bool) -> void:
	start_button.disabled = not is_building
	stop_button.disabled = true
	reset_button.disabled = false
	pause_button.disabled = false

func set_running_mode(is_running: bool) -> void:
	start_button.disabled = is_running
	stop_button.disabled = not is_running
	reset_button.disabled = false
	pause_button.disabled = false

func show_win_panel(saved: int, total: int, result_stars: int, has_next_level: bool) -> void:
	win_overlay.visible = true
	win_title.text = "POZIOM UKOŃCZONY!"
	start_button.disabled = true
	stop_button.disabled = true
	pause_button.disabled = true
	next_button.disabled = not has_next_level
	var star_text := ""
	for i in range(3):
		star_text += "★" if i < result_stars else "☆"
	win_text.text = "Uratowano: %d/%d\nGwiazdki: %s" % [saved, total, star_text]

func show_final_panel() -> void:
	win_overlay.visible = true
	win_title.text = "WRÓCIŁA DO MAMY!"
	win_text.text = "Mama czekała nad spokojnym stawem.\nDziękujemy za grę!"
	start_button.disabled = true
	stop_button.disabled = true
	pause_button.disabled = true
	next_button.disabled = true

func hide_win_panel() -> void:
	win_overlay.visible = false

func show_pause_panel() -> void:
	if win_overlay.visible:
		return
	pause_overlay.visible = true
	pause_button.disabled = true

func hide_pause_panel() -> void:
	pause_overlay.visible = false
	if not win_overlay.visible:
		pause_button.disabled = false

func is_pause_panel_visible() -> bool:
	return pause_overlay.visible

func show_story_text(text: String) -> void:
	story_label.text = text
	story_overlay.modulate.a = 1.0
	story_overlay.visible = true
	var tween := create_tween()
	tween.tween_interval(2.8)
	tween.tween_property(story_overlay, "modulate:a", 0.0, 0.55)
	tween.tween_callback(func():
		story_overlay.visible = false
		story_overlay.modulate.a = 1.0
	)

func _apply_button_text_colors() -> void:
	start_button.add_theme_color_override("font_color", Color("#25180A"))
	start_button.add_theme_color_override("font_hover_color", Color("#25180A"))
	start_button.add_theme_color_override("font_pressed_color", Color("#25180A"))
	stop_button.add_theme_color_override("font_color", Color.WHITE)
	stop_button.add_theme_color_override("font_hover_color", Color.WHITE)
	stop_button.add_theme_color_override("font_pressed_color", Color.WHITE)
	stop_button.add_theme_color_override("font_disabled_color", Color("#6B7280"))
	reset_button.add_theme_color_override("font_color", Color("#081F33"))
	reset_button.add_theme_color_override("font_hover_color", Color("#081F33"))
	reset_button.add_theme_color_override("font_pressed_color", Color("#081F33"))

func _hud_color_for_world(world_key: String) -> Color:
	match world_key:
		"cave":
			return Color(0.16, 0.19, 0.27, 0.90)
		"meadow":
			return Color(0.18, 0.50, 0.34, 0.88)
		"hell":
			return Color(0.62, 0.19, 0.12, 0.90)
		"sky":
			return Color(0.28, 0.58, 0.80, 0.86)
		"homecoming":
			return Color(0.55, 0.36, 0.16, 0.88)
	return Color(0.07, 0.28, 0.18, 0.90)
