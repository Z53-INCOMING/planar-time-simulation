extends Camera2D

var start = Vector2.ZERO
var mouseStart = Vector2.ZERO
var zoom_speed = 16

@export var min_zoom := 0.0625
@export var max_zoom := 16.0

func _ready():
	process_mode = PROCESS_MODE_ALWAYS

func _process(delta):
	if Input.is_action_just_pressed("pan"):
		mouseStart = get_viewport().get_mouse_position()
		start = global_position
	if Input.is_action_pressed("pan"):
		global_position = start + ((mouseStart - get_viewport().get_mouse_position()) / zoom)
	if Input.is_action_just_released("zoom_in"):
		var pastMousePos = get_local_mouse_position()
		zoom.x += zoom.x * zoom_speed * delta / Engine.time_scale
		zoom.x = clamp(zoom.x, min_zoom, max_zoom)
		zoom.y = zoom.x
		position += pastMousePos - get_local_mouse_position()
	if Input.is_action_just_released("zoom_out"):
		var pastMousePos = get_local_mouse_position()
		zoom.x -= zoom.x * zoom_speed * delta / Engine.time_scale
		zoom.x = clamp(zoom.x, min_zoom, max_zoom)
		zoom.y = zoom.x
		position += pastMousePos - get_local_mouse_position()
