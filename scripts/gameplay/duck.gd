extends CharacterBody2D

signal reached_home
signal duck_lost

@export var base_speed: float = 95.0
@export var gravity: float = 420.0
@export var max_fall_speed: float = 340.0
@export var water_drag: float = 0.985

var started := false
var saved := false
var start_position := Vector2.ZERO
var external_force := Vector2.ZERO
var quack_timer := 0.0

func _ready() -> void:
	start_position = global_position
	set_physics_process(true)
	queue_redraw()

func start_duck() -> void:
	if saved:
		return
	started = true
	velocity = Vector2(base_speed, -20.0)

func reset_duck() -> void:
	started = false
	saved = false
	global_position = start_position
	velocity = Vector2.ZERO
	external_force = Vector2.ZERO
	rotation = 0.0
	show()
	queue_redraw()

func push(force: Vector2) -> void:
	velocity += force

func add_soft_force(force: Vector2) -> void:
	external_force += force

func mark_saved() -> void:
	if saved:
		return
	saved = true
	started = false
	velocity = Vector2.ZERO
	reached_home.emit()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not started or saved:
		return

	velocity.x = max(velocity.x, base_speed)
	velocity.y += gravity * delta
	velocity += external_force * delta
	velocity *= water_drag
	velocity.y = clamp(velocity.y, -420.0, max_fall_speed)
	external_force = Vector2.ZERO

	move_and_slide()
	rotation = clamp(velocity.y / 900.0, -0.35, 0.35)

	if global_position.y > 780 or global_position.x > 1380:
		started = false
		duck_lost.emit()

	queue_redraw()

func _draw() -> void:
	# Body / head placeholders
	draw_circle(Vector2(-4, 0), 26, Color("#FFD84D"))
	draw_circle(Vector2(22, -17), 18, Color("#FFE66D"))
	draw_circle(Vector2(-4, 2), 13, Color("#F4B83F"))
	# Beak
	draw_polygon([Vector2(38, -18), Vector2(62, -10), Vector2(38, -4)], PackedColorArray([Color("#FF8C2B")]))
	# Eye
	draw_circle(Vector2(29, -24), 4, Color("#222222"))
	draw_circle(Vector2(31, -26), 1.4, Color.WHITE)
	# Tiny feet
	draw_line(Vector2(-10, 16), Vector2(-17, 24), Color("#FF8C2B"), 3)
	draw_line(Vector2(8, 16), Vector2(1, 24), Color("#FF8C2B"), 3)
	# Saved halo / happy sparkle
	if saved:
		draw_arc(Vector2(0, -42), 18, 0, TAU, 32, Color("#BDF6FF"), 3)
