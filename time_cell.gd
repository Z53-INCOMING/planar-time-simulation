class_name TimeCell extends Node2D

var vertical_past: TimeCell = null
var horizontal_past: TimeCell = null

var time_coord := Vector2i.ZERO

@onready var label := $Label

var velocity := 0.0
var location := 0.0
var acceleration := 0.0

func _process(delta):
	calculate()

func _pressed():
	if Input.is_action_pressed("right"):
		acceleration += 1.0
	if Input.is_action_pressed("left"):
		acceleration -= 1.0

func calculate():
	var past_particle_location := Vector2.ZERO
	var past_particle_velocity := Vector2.ZERO
	
	if time_coord == Vector2i.ZERO:
		past_particle_velocity = Vector2.ZERO
	elif time_coord.x == 0:
		past_particle_velocity = Vector2(0.0, vertical_past.velocity)
		past_particle_location = Vector2(0.0, vertical_past.location)
	elif time_coord.y == 0:
		past_particle_velocity = Vector2(horizontal_past.velocity, 0.0)
		past_particle_location = Vector2(horizontal_past.location, 0.0)
	else:
		past_particle_velocity = Vector2(horizontal_past.velocity, vertical_past.velocity)
		past_particle_location = Vector2(horizontal_past.location, vertical_past.location)
	
	# Controls the position of the particle given its two pasts
	location = (past_particle_location.x + past_particle_location.y) / 2.0
	# Controls the velocity of the particle given its two pasts
	velocity = (past_particle_velocity.x + past_particle_velocity.y) / 2.0
	
	velocity += acceleration
	location += velocity
	
	label.text = str(location).substr(0, 4) + "\n" + str(velocity).substr(0, 4) + "\n" + str(acceleration).substr(0, 4)
	modulate = Color((velocity + 2.0) / 4.0, 0.5, (location + 2.0) / 4.0)
