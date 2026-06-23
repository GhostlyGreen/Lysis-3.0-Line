extends Laser

@onready var nozzle = $NozzleParticles
@onready var impact = $ImpactParticles
@onready var beam = $BeamParticles
@onready var line = $Line2D
var laser_start_position : Vector2
var laser_end_position: Vector2
var damage_adjust =false
func _ready() -> void:
	super()
	nozzle.position = line_2d.points[0]
	impact.position = line_2d.points[1]
	nozzle.self_modulate = Color(0.686, 0.314, 0.875)
	impact.self_modulate = Color(1.164, 0.335, 0.198)
	laser_start_position = line_2d.points[0]

func _physics_process(delta: float) -> void:
	super(delta)
	target_position.y = thickness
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
		beam.emitting = true
		if damage_adjust == false:
			damage = 5.0
			await get_tree().create_timer(0.2).timeout
			damage_adjust = true
		if damage_adjust == true:
			damage = 20.0
	beam.position = mid_point
	beam.process_material.emission_box_extents.x = emission_box

func appear() -> void:
	super()
	nozzle.emitting = true

func disappear() -> void:
	super()
	nozzle.emitting = false
	impact.emitting = false
	beam.emitting = false
	damage_adjust = false
