extends Node2D

@onready var stats = %Stats
@onready var shooting_point = %ShootingPoint
@onready var sfx = %Audio
@onready var vfx = $"../../Hitboxes/ShootingPoint/GPUParticles2D3"

@onready var items = %ItemInventory
@onready var item_handler = %ItemHandler

func M1():
	var MOUSE1
	var homing_offset: float
	var offset_per_clone: Vector2
	
	if stats.m1_homing == true:
		MOUSE1                   = preload("res://Scenes/Item/Rare/weapon_of_membrane_destruction.tscn")#preload("res://Scenes/Projectiles/Player/M1/M1ProjectileHoming.tscn")  # File location of M1 scene
		homing_offset            = randf_range(-5,5)
	else:
		MOUSE1                   = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn")
		homing_offset            = 0


	for i in stats.number_of_m1_projectiles:
		var new_bullet                 = MOUSE1.instantiate()                                             # Start new instance
		new_bullet.damage = stats.m1_damage
		new_bullet.player = self

		new_bullet.set("Player", self)                                                           # set owner as player
		get_tree().current_scene.add_child(new_bullet)                                           # make the new bullet a child of the player
		
		if stats.number_of_m1_projectiles > 1:
			offset_per_clone  = Vector2(randf_range(-100, 100),randf_range(-25,25)).rotated(shooting_point.global_rotation)
		else:
			offset_per_clone = Vector2.ZERO
		var M1_offset                  = Vector2(90, 0).rotated(shooting_point.global_rotation)  # shooting point slightly outside player

		new_bullet.global_position     = shooting_point.global_position + M1_offset + offset_per_clone              # Spawn bullet at shooting point
		new_bullet.global_rotation     = (shooting_point.global_rotation + deg_to_rad(homing_offset))                         # set rotation to rotation of setting point
		emit_particle()
		

	sfx.play_sound(sfx.M1, sfx.M1sfx)
	stats.can_attack               = false 
	stats.attack_cooldown_timer.start()                                                               # M1 cooldown

func emit_particle():
	var particle = vfx.duplicate() as GPUParticles2D

	particle.emitting = false
	particle.one_shot = true

	get_tree().current_scene.add_child(particle)

	particle.global_position = shooting_point.global_position + Vector2(25,0).rotated(shooting_point.global_rotation)
	particle.global_rotation = shooting_point.global_rotation

	particle.finished.connect(particle.queue_free)

	particle.emitting = true

func AutonM1():
	if stats.can_attack: 
		const MOUSE1               = preload("res://Scenes/Projectiles/Player/M1/M1Projectile.tscn") 
		var new_bullet             = MOUSE1.instantiate() 
		new_bullet                 .set("Player", self) 
		new_bullet.speed          *= 1.65
		get_tree()                 .current_scene.add_child(new_bullet) 
		sfx.play_sound(sfx.M1, sfx.M1sfx)
		emit_particle()
		var M1_offset              = Vector2(40, 0).rotated(shooting_point.global_rotation) 
		new_bullet.global_position = shooting_point.global_position + M1_offset 
		new_bullet.global_rotation = shooting_point.global_rotation 
		stats.can_attack           = false 
		stats.attack_cooldown_timer.start()     
