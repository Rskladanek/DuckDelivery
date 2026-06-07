extends Node2D

@export var can_rotate := true
@export var rotation_step_degrees := 15.0
@export var locked_after_start := true
@export var grab_radius: float = 95.0
@export var grab_size: Vector2 = Vector2.ZERO

var dragging := false
var drag_offset := Vector2.ZERO
var active := true

func set_active(value: bool) -> void:
	active = value
	modulate.a = 1.0 if active else 0.75

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _is_mouse_over():
				dragging = true
				drag_offset = global_position - get_global_mouse_position()
				get_viewport().set_input_as_handled()
			elif not event.pressed:
				dragging = false
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and _is_mouse_over():
			_rotate_item()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and _is_point_over(event.position):
			dragging = true
			drag_offset = global_position - event.position
		elif not event.pressed:
			dragging = false
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R and dragging:
		_rotate_item()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if dragging and active:
		global_position = get_global_mouse_position() + drag_offset

func _rotate_item() -> void:
	if can_rotate:
		rotation_degrees = snapped(rotation_degrees + rotation_step_degrees, rotation_step_degrees)

func _is_mouse_over() -> bool:
	return _is_point_over(get_global_mouse_position())

func _is_point_over(point: Vector2) -> bool:
	var local_point := to_local(point)
	if grab_size.x > 0.0 and grab_size.y > 0.0:
		return Rect2(-grab_size * 0.5, grab_size).has_point(local_point)
	return local_point.length() <= grab_radius
