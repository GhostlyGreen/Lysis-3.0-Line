extends movement_and_rotation

@onready var controllers = %Controllers
@onready var boss = $"../.."
@onready var sustain = $"../AttackControl/SustainLaser"
@onready var sweep = $"../AttackControl/SweepLaser"






var sweep_rotation = 0
var sustain_rotation = 0
var navigation_rotation = 0


func _physics_process(delta: float) -> void:
	super(delta)
	
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * stats.speed
	if controllers.target != null:
		nav2d.target_position = controllers.target.global_position
	nav2d.set_velocity(intended_velocity)

func movement_calculator(_delta) -> Vector2:
	var final = Vector2.ZERO
	
	if movement_locked:
		return Vector2.ZERO
	
	final += recoil_velocity
	final += dash_velocity
	final += (navigation_velocity * base_speed_multiplier)
	
	final *= debuff_speed_multiplier
	
	recoil_velocity = recoil_velocity.lerp(Vector2.ZERO, 0.1)
	dash_velocity = dash_velocity.lerp(Vector2.ZERO, 0.2)
	return final

func rotation_calculator(delta) -> float:
	has_rotation_output = false
	var rotation = 0.0
	
	
	if rotation_locked:
		return rotation_amount
	
	if rotation_set:
		return rotation_amount
	
	if sweep.firing == true:
		rotation += sweep_rotation * delta
		has_rotation_output = true
	if sustain.firing == true:
		rotation += sustain_rotation * delta
		has_rotation_output = true
	
	return rotation
