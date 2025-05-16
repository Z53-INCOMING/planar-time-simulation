class_name TimeCell extends Node2D

var vertical_past: TimeCell = null
var horizontal_past: TimeCell = null

var time_coord := Vector2i.ZERO

@onready var t1_vel_label := $T1VelocityLabel
@onready var t2_vel_label := $T2VelocityLabel
@onready var pos_label := $PositionLabel

var particle_horizontal_velocity := 0.0
var particle_vertical_velocity := 0.0
var particle_location := 0.0

var particle_horizontal_acceleration := 0.0
var particle_vertical_acceleration := 0.0

func _process(delta):
	calculate()

func _pressed():
	if Input.is_action_pressed("right"):
		particle_horizontal_acceleration += 1.0
	if Input.is_action_pressed("down"):
		particle_vertical_acceleration += 1.0
	if Input.is_action_pressed("left"):
		particle_horizontal_acceleration -= 1.0
	if Input.is_action_pressed("up"):
		particle_vertical_acceleration -= 1.0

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

func calculate():
	if time_coord == Vector2i.ZERO:
		particle_horizontal_velocity = particle_horizontal_acceleration
		particle_vertical_velocity = particle_vertical_acceleration
	elif time_coord.x == 0:
		particle_vertical_velocity = vertical_past.particle_vertical_velocity
		particle_horizontal_velocity = vertical_past.particle_horizontal_velocity
		
		particle_horizontal_velocity += particle_horizontal_acceleration
		particle_vertical_velocity += particle_vertical_acceleration
		
		particle_location = vertical_past.particle_location
		particle_location += particle_vertical_velocity
	elif time_coord.y == 0:
		particle_vertical_velocity = horizontal_past.particle_vertical_velocity
		particle_horizontal_velocity = horizontal_past.particle_horizontal_velocity
		
		particle_horizontal_velocity += particle_horizontal_acceleration
		particle_vertical_velocity += particle_vertical_acceleration
		
		particle_location = horizontal_past.particle_location
		particle_location += particle_horizontal_velocity
	else:
		#particle_horizontal_velocity = (vertical_past.particle_horizontal_velocity + horizontal_past.particle_horizontal_velocity) / 2.0
		#particle_vertical_velocity = (vertical_past.particle_vertical_velocity + horizontal_past.particle_vertical_velocity) / 2.0
		#
		#particle_horizontal_velocity += particle_horizontal_acceleration
		#particle_vertical_velocity += particle_vertical_acceleration
		#
		#particle_location = (vertical_past.particle_location + horizontal_past.particle_location) / 2.0
		#particle_location += (particle_horizontal_velocity + particle_vertical_velocity) / 2.0
		particle_horizontal_velocity = horizontal_past.particle_horizontal_velocity
		particle_vertical_velocity = vertical_past.particle_vertical_velocity
		
		particle_horizontal_velocity += particle_horizontal_acceleration
		particle_vertical_velocity += particle_vertical_acceleration
		
		particle_location = (vertical_past.particle_location + horizontal_past.particle_location) / 2.0
		particle_location += (particle_horizontal_velocity + particle_vertical_velocity) / 2.0
	
	if particle_location >= 8.0:
		particle_location = (8.0 - particle_location) + 8.0
		particle_horizontal_velocity *= -0.5
		particle_vertical_velocity *= -0.5
	
	pos_label.text = float_to_base(particle_location, 16, "012345678ABCDEFG")
	t1_vel_label.text = float_to_base(particle_horizontal_velocity, 16, "012345678ABCDEFG")
	t2_vel_label.text = float_to_base(particle_vertical_velocity, 16, "012345678ABCDEFG")
	modulate = Color((particle_horizontal_velocity + 4.0) / 8.0, (particle_vertical_velocity + 4.0) / 8.0, (particle_location + 4.0) / 8.0)
