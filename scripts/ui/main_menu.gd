extends Control

const FIRST_LEVEL_PATH := "res://scenes/levels/Level.tscn"
const LEVEL_SELECT_PATH := "res://scenes/main/LevelSelect.tscn"

@onready var title_label: Label = $Center/MenuPanel/Margin/VBox/TitleBadge/Title
@onready var play_button: Button = $Center/MenuPanel/Margin/VBox/PlayButton
@onready var level_select_button: Button = $Center/MenuPanel/Margin/VBox/LevelSelectButton
@onready var settings_button: Button = $Center/MenuPanel/Margin/VBox/SettingsButton
@onready var quit_button: Button = $Center/MenuPanel/Margin/VBox/QuitButton
@onready var message_label: Label = $Center/MenuPanel/Margin/VBox/MessageLabel
@onready var settings_overlay: Control = $SettingsOverlay
@onready var settings_title: Label = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/SettingsTitle
@onready var english_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/EnglishButton
@onready var polish_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/PolishButton
@onready var german_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/GermanButton
@onready var spanish_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/SpanishButton
@onready var chinese_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/ChineseButton
@onready var back_button: Button = $SettingsOverlay/Center/SettingsPanel/Margin/VBox/BackButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	level_select_button.pressed.connect(_on_level_select_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	english_button.pressed.connect(_on_language_pressed.bind("en"))
	polish_button.pressed.connect(_on_language_pressed.bind("pl"))
	german_button.pressed.connect(_on_language_pressed.bind("de"))
	spanish_button.pressed.connect(_on_language_pressed.bind("es"))
	chinese_button.pressed.connect(_on_language_pressed.bind("zh"))
	back_button.pressed.connect(_on_settings_back_pressed)
	settings_overlay.visible = false
	refresh_texts()

func refresh_texts() -> void:
	title_label.text = LanguageManager.tr_key("game_title")
	play_button.text = LanguageManager.tr_key("play")
	level_select_button.text = LanguageManager.tr_key("level_select")
	settings_button.text = LanguageManager.tr_key("settings")
	quit_button.text = LanguageManager.tr_key("quit")
	settings_title.text = LanguageManager.tr_key("language")
	back_button.text = LanguageManager.tr_key("back")

func _on_play_pressed() -> void:
	GameState.set_current_level(SaveSystem.highest_unlocked_level)
	get_tree().change_scene_to_file(FIRST_LEVEL_PATH)

func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file(LEVEL_SELECT_PATH)

func _on_settings_pressed() -> void:
	message_label.text = ""
	settings_overlay.visible = true

func _on_language_pressed(lang_code: String) -> void:
	LanguageManager.set_language(lang_code)
	refresh_texts()

func _on_settings_back_pressed() -> void:
	settings_overlay.visible = false

func _on_quit_pressed() -> void:
	get_tree().quit()
