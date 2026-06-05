extends CanvasLayer

signal start_pressed
signal reset_pressed
signal menu_pressed

func _ready() -> void:
	$Root/TopBar/MenuButton.pressed.connect(func(): menu_pressed.emit())
	$Root/BottomBar/StartButton.pressed.connect(func(): start_pressed.emit())
	$Root/BottomBar/ResetButton.pressed.connect(func(): reset_pressed.emit())

func set_saved(count: int, total: int) -> void:
	$Root/TopBar/SavedLabel.text = "Ducklings saved: %d/%d" % [count, total]

func set_status(text: String) -> void:
	$Root/TopBar/StatusLabel.text = text

func set_build_mode(is_building: bool) -> void:
	$Root/BottomBar/StartButton.disabled = not is_building
