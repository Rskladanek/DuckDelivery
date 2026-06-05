extends Node2D

@onready var duck: CharacterBody2D = $Duck
@onready var hud: CanvasLayer = $HUD
@onready var home: Area2D = $Home
@onready var draggable_items: Array[Node] = [$Plank, $LilyPad, $Fan, $Bubble]

var saved_count := 0
var total_ducks := 1
var running := false

func _ready() -> void:
	duck.reached_home.connect(_on_duck_saved)
	duck.duck_lost.connect(_on_duck_lost)
	hud.start_pressed.connect(start_level)
	hud.reset_pressed.connect(reset_level)
	hud.menu_pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn"))
	hud.set_saved(saved_count, total_ducks)
	hud.set_status("Ustaw elementy i kliknij START")

func start_level() -> void:
	if running:
		return
	running = true
	hud.set_build_mode(false)
	hud.set_status("Kaczuszka płynie do domu!")
	for item in draggable_items:
		if item.has_method("set_active"):
			item.set_active(false)
	duck.start_duck()

func reset_level() -> void:
	running = false
	saved_count = 0
	duck.reset_duck()
	hud.set_build_mode(true)
	hud.set_saved(saved_count, total_ducks)
	hud.set_status("Popraw trasę i spróbuj jeszcze raz")
	for item in draggable_items:
		if item.has_method("set_active"):
			item.set_active(true)

func _on_duck_saved() -> void:
	saved_count += 1
	hud.set_saved(saved_count, total_ducks)
	hud.set_status("Sukces! Kaczuszka wróciła do mamy ⭐⭐⭐")
	running = false

func _on_duck_lost() -> void:
	hud.set_status("Prawie! Reset i popraw trasę")
	running = false
