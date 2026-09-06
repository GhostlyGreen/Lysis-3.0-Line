extends AllyLaser

@onready var nozzle = $NozzleParticles
@onready var impact = $ImpactParticles
@onready var beam = $BeamParticles
@onready var line = $Line2D

var laser_start_position : Vector2
var laser_end_position: Vector2

func _ready() -> void:
	super()
	nozzle.position = line_2d.points[0]
	impact.position = line_2d.points[1]
	nozzle.self_modulate = Color("c562d9") * 2
	impact.self_modulate = Color("c562d9") * 2
	beam.self_modulate = Color("c562d9") * 2
	laser_start_position = line_2d.points[0]

func _physics_process(delta: float) -> void:
	super(delta)
	
	if is_colliding():
		laser_end_position = line_2d.to_local(get_collision_point(0))
		if is_casting:
			impact.emitting = true
			impact.position = laser_end_position
	else:
		var direction = (line_2d.points[1] - line_2d.points[0]).normalized()
		laser_end_position = laser_start_position + (direction * max_length)
		impact.emitting = false

	if is_casting:
		beam.emitting = true
		beam.position = laser_start_position + (laser_end_position - laser_start_position) * 0.5
		beam.process_material.emission_box_extents.x = laser_end_position.distance_to(laser_start_position) * 0.5
		beam.rotation = (laser_end_position - laser_start_position).angle()

func appear() -> void:
	super()
	nozzle.emitting = true

func disappear() -> void:
	super()
	nozzle.emitting = false
	impact.emitting = false
	beam.emitting = false
