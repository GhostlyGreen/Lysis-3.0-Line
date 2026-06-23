extends Ranged_Enemy

#region HITBOXES

#endregion

#region LOGIC

#endregion

#region VISUALS
#endregion

#region AUDIO
@onready var NkFire1 = $Audio/NkFire1
@onready var NkFire2 = $Audio/NkFire2
#endregion





### --- ATTACKS --- ###


func M1(offset):
	const MOUSE1 = preload("res://Scenes/Enemies/NK/NKM1.tscn")
	var new_bullet = MOUSE1.instantiate()
	var M1_offset = Vector2(40, 0).rotated(shootingPoint.global_rotation) # shooting point slightly outside player
	
	new_bullet.set("NK", self) # set owner as NK
	new_bullet.dir = shootingPoint.global_rotation + offset
	new_bullet.spawnPos = shootingPoint.global_position + M1_offset
	new_bullet.spawnRot = global_rotation
	
	get_tree().current_scene.add_child(new_bullet) # make the new bullet a child of the player
	sprite.play("Firing")

func attack():
	firing = true
	M1(0) 
	play_sound(NkFire1)
	recoil(800)
	await get_tree().create_timer(attack_cooldown).timeout # M1 cooldown
	M1(0)
	play_sound(NkFire1)
	recoil(800)
	await get_tree().create_timer(attack_cooldown).timeout # M1 cooldown
	M1(0)
	M1(PI/16)
	M1(-PI/16)
	play_sound(NkFire2)
	recoil(2400)
	firing = false
	sprite.play("Idle")
	await get_tree().create_timer(M1_cooldown).timeout # M1 cooldown
	can_fire = true


### --- LIFE CYCLE --- ###
func _physics_process(delta: float) -> void:
	super(delta)
	
	
	
	# Movement script
	var axis = (nav2d.get_next_path_position() - global_position).normalized()
	var intended_velocity = axis * speed
	target = get_nearest_ally()
	nav2d.target_position = target.global_position
	nav2d.set_velocity(intended_velocity)
	sprite.rotation = get_angle_to(target.global_position) # This doesnt target nearest ally for some reason - troubleshoot
	shootingPoint.look_at(target.global_position)
	
	if distance_to_target <= 1200 and stamina >= 3 and can_fire:
		can_fire = false
		await attack()
		stamina -= 3
	

func play_sound(sound):
	sound.pitch_scale = randf_range(0.95,1.05)
	sound.play()


func _ready() -> void:
	super()
