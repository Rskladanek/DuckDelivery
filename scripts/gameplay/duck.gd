extends CharacterBody2D

signal reached_home
signal duck_lost

@export var base_speed: float = 130.0
@export var gravity: float = 360.0
@export var max_fall_speed: float = 300.0
@export var water_drag: float = 0.992
@export var bounds_min := Vector2(-100.0, -120.0)
@export var bounds_max := Vector2(1380.0, 780.0)

var started := false
var saved := false
var start_position := Vector2.ZERO
var external_force := Vector2.ZERO
var quack_timer := 0.0
var bob_time := 0.0

func _ready() -> void:
	start_position = global_position
	set_physics_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	bob_time += delta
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
	velocity.y = clamp(velocity.y, -900.0, max_fall_speed)
	external_force = Vector2.ZERO

	move_and_slide()
	rotation = clamp(velocity.y / 900.0, -0.35, 0.35)

	if (
		global_position.x < bounds_min.x
		or global_position.x > bounds_max.x
		or global_position.y < bounds_min.y
		or global_position.y > bounds_max.y
	):
		started = false
		duck_lost.emit()

	queue_redraw()

func _draw() -> void:
	var bob := sin(bob_time * 4.0) * 2.0
	draw_circle(Vector2(-4, 4 + bob), 29, Color("#FFD84D"))
	draw_circle(Vector2(24, -17 + bob), 20, Color("#FFE779"))
	draw_circle(Vector2(-10, 8 + bob), 14, Color("#F3B943"))
	draw_arc(Vector2(-7, 8 + bob), 17, 0.15, 2.75, 24, Color("#E5A53A"), 3)
	draw_polygon([Vector2(40, -18 + bob), Vector2(66, -10 + bob), Vector2(40, -2 + bob)], PackedColorArray([Color("#FF8C2B")]))
	draw_line(Vector2(42, -10 + bob), Vector2(61, -10 + bob), Color("#D96320"), 2)
	draw_circle(Vector2(31, -24 + bob), 5, Color("#222222"))
	draw_circle(Vector2(33, -26 + bob), 1.7, Color.WHITE)
	draw_line(Vector2(-10, 25 + bob), Vector2(-19, 33 + bob), Color("#FF8C2B"), 4)
	draw_line(Vector2(10, 24 + bob), Vector2(1, 33 + bob), Color("#FF8C2B"), 4)
	if saved:
		draw_arc(Vector2(0, -42), 18, 0, TAU, 32, Color("#BDF6FF"), 3)
