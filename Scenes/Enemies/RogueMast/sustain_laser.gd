extends Laser

@onready var nozzle = $NozzleParticles
@onready var impact = $ImpactParticles
@onready var beam = $BeamParticles
@onready var line = $Line2D
var Bmodulate = 1
var laser_start_position : Vector2
var laser_end_position: Vector2
var damage_adjust =false

const LASERTHICKNESS = 24

func _ready() -> void:
	super()
	nozzle.position = line_2d.points[0]
	impact.position = line_2d.points[1]
	nozzle.self_modulate = Color(0.686, 0.314, 0.875)
	impact.self_modulate = Color(1.164, 0.335, 0.198)
	laser_start_position = line_2d.points[0]
	thickness = LASERTHICKNESS

func _physics_process(delta: float) -> void:
	super(delta)
	target_position.y = thickness
	if is_casting:
		thickness += 15 * delta
	line.width = thickness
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
		var glow_intensity = 1
		glow_intensity += 40.0 * delta  
		line_2d.self_modulate = Color(1, 1, 1, 1.0) * (1.0 + glow_intensity)
		if beam.emitting != true:
			beam.emitting = true
		beam.visible = true
		beam.position = laser_start_position + (laser_end_position - laser_start_position) * 0.5
		beam.process_material.emission_box_extents.x = laser_end_position.distance_to(laser_start_position) * 0.5
		beam.process_material.emission_box_extents.y = thickness
		beam.rotation = (laser_end_position - laser_start_position).angle()

func appear() -> void:
	thickness = LASERTHICKNESS
	super()
	nozzle.emitting = true

func disappear() -> void:
	super()
	beam.visible = false
	nozzle.emitting = false
	impact.emitting = false
	beam.emitting = false
	damage_adjust = false
	
