extends Node2D

@onready var time_cell_scene := preload("res://time_cell.tscn")

var time_cells = []

@onready var animation_viewer := $AnimationViewer/Visual

func float_to_base(number: float, base: int, key := "0123456789ABCDEF") -> String:
	var negative := number < 0.0
	number = abs(number)
	
	var whole := int(number)
	var result := ""
	while whole > 0:
		var remainder = whole % base
		result = key[remainder] + result
		whole -= remainder
		whole /= base
	
	var resolution := "00000000"
	var fraction := int((number - floor(number)) * pow(float(base), float(resolution.length())))
	var fraction_result := ""
	for i in resolution.length():
		var remainder = fraction % base
		fraction_result = key[remainder] + fraction_result
		fraction -= remainder
		fraction /= base
	
	if result == "":
		result = "0"
	if fraction_result != resolution:
		fraction_result = "." + fraction_result
		while fraction_result.ends_with("0"):
			fraction_result = fraction_result.substr(0, fraction_result.length() - 1)
	else:
		fraction_result = ""
	
	return ("-" if negative else "") + result + fraction_result

func _ready():
	for t2 in 16:
		var row = []
		time_cells.append(row)
		for t1 in 16:
			var time_cell := time_cell_scene.instantiate() as TimeCell
			
			time_cell.position = Vector2(t1, t2) * 128.0
			time_cell.time_coord = Vector2i(t1, t2)
			
			if t2 != 0:
				time_cell.vertical_past = time_cells[t2 - 1][t1]
			if t1 != 0:
				time_cell.horizontal_past = time_cells[t2][t1 - 1]
			
			row.append(time_cell)
			add_child(time_cell)

func _process(delta):
	if Input.is_action_just_pressed("render"):
		render_anim()
	
	var mouse_position_transformed := (get_global_mouse_position() - Vector2(2340.5, 656)) / 64.0
	var frame := clampi(int(mouse_position_transformed.x), 0, 15) + (clampi(int(mouse_position_transformed.y), 0, 15) * 16)
	
	if mouse_position_transformed.clamp(Vector2.ZERO, Vector2.ONE * 16.0).distance_squared_to(mouse_position_transformed) < 0.01:
		animation_viewer.frame = frame

func render_anim():
	var image := Image.create_empty(256, 16, false, Image.FORMAT_RGB8)
	image.fill(Color.SKY_BLUE)
	
	for t2 in 16:
		for t1 in 16:
			var particle_coordinate := Vector2i(floor(time_cells[t2][t1].particle_location), 0)
			var time_coordinate := Vector2i(t1 * 16, t2)
			
			if particle_coordinate.x > -1 and particle_coordinate.x < 16:
				image.set_pixelv(particle_coordinate + time_coordinate, Color.WEB_GREEN)
	
	#for x in 16:
		#image.fill_rect(Rect2i(Vector2i((x * 16) + 9, 0), Vector2i(7, 16)), Color.FIREBRICK)
	
	#image.save_png("user://" + float_to_base(floor(randf() * 4096.0), 16, "012345678ABCDEFG") + ".png")
	
	animation_viewer.texture = ImageTexture.create_from_image(image)
