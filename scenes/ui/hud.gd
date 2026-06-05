extends CanvasLayer

signal start_pressed
signal reset_pressed
signal menu_pressed

@onready var start_button: Button = $Root/BottomBar/StartButton
@onready var reset_button: Button = $Root/BottomBar/ResetButton
@onready var menu_button: Button = $Root/TopBar/MenuButton
@onready var win_reset_button: Button = $Root/WinPanel/WinBox/WinResetButton

@onready var status_label: Label = $Root/TopBar/StatusLabel
@onready var saved_label: Label = $Root/TopBar/SavedLabel
@onready var stars_label: Label = $Root/TopBar/StarsLabel
@onready var win_panel: PanelContainer = $Root/WinPanel
@onready var win_text: Label = $Root/WinPanel/WinBox/WinText

func _ready() -> void:
	start_button.pressed.connect(func(): start_pressed.emit())
	reset_button.pressed.connect(func(): reset_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())
	win_reset_button.pressed.connect(func(): reset_pressed.emit())

	hide_win_panel()

func set_saved(count: int, total: int) -> void:
	saved_label.text = "Kaczki: %d/%d" % [count, total]

func set_stars(count: int, total: int = 3) -> void:
	stars_label.text = "★ %d/%d" % [count, total]

func set_status(text: String) -> void:
	status_label.text = text

func set_build_mode(is_building: bool) -> void:
	start_button.disabled = not is_building

func show_win_panel(saved: int, total: int, stars: int) -> void:
	win_panel.visible = true
	win_text.text = "Uratowano: %d/%d    Gwiazdki: %d/3" % [saved, total, stars]

func hide_win_panel() -> void:
	win_panel.visible = false
