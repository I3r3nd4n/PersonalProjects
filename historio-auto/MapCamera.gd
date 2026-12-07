# MapCamera.gd (Attach directly to MainGame/MapCamera)
extends Camera2D

@export var min_zoom: float = 1.0
@export var max_zoom: float = 4.0
@export var zoom_speed: float = 0.2
@export var limit_rect := Rect2(0, 0, 1920, 1080)

var _is_dragging: bool = false

func _ready() -> void:
	enabled = true
	make_current()
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position_smoothing_enabled = false
	offset = Vector2.ZERO
	position = limit_rect.get_center() # (960, 540)
	zoom = Vector2.ONE * min_zoom

func _input(event: InputEvent) -> void:
	# Block map zoom when R&D or Pitch Studio overlays are open
	var rd = get_node_or_null("../UI_Canvas/RD_Studio")
	var pitch = get_node_or_null("../UI_Canvas/Pitch_Studio")
	if (rd and rd.visible) or (pitch and pitch.visible):
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_apply_zoom(zoom.x + zoom_speed)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_apply_zoom(zoom.x - zoom_speed)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_is_dragging = event.pressed

	elif event is InputEventMouseMotion and _is_dragging:
		position -= event.relative / zoom.x
		_clamp_to_bounds()

func _apply_zoom(target_val: float) -> void:
	var new_zoom: float = clamp(target_val, min_zoom, max_zoom)
	if is_equal_approx(new_zoom, zoom.x):
		return

	# Get world position under cursor before zooming
	var mouse_before: Vector2 = get_global_mouse_position()

	zoom = Vector2(new_zoom, new_zoom)

	# Re-anchor camera so the exact spot under the cursor stays locked
	var mouse_after: Vector2 = get_global_mouse_position()
	position += (mouse_before - mouse_after)

	_clamp_to_bounds()

func _clamp_to_bounds() -> void:
	var half_screen: Vector2 = (get_viewport_rect().size * 0.5) / zoom.x
	var min_x: float = limit_rect.position.x + half_screen.x
	var max_x: float = limit_rect.end.x - half_screen.x
	var min_y: float = limit_rect.position.y + half_screen.y
	var max_y: float = limit_rect.end.y - half_screen.y

	position.x = limit_rect.get_center().x if min_x > max_x else clamp(position.x, min_x, max_x)
	position.y = limit_rect.get_center().y if min_y > max_y else clamp(position.y, min_y, max_y)
