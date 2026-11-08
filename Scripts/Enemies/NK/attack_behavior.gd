extends Node2D

@onready var stats = %Stats
@onready var movement = %Movement_Rotation
@onready var controllers = %Controllers
@onready var animation = %Animation
@onready var audioplayer = %Audio

@onready var shootingPoint = %ShootingPoint


func M1(offset):
	const MOUSE1 = preload("res://Scenes/Enemies/NK/NKM1.tscn")
	var new_bullet = MOUSE1.instantiate()
	var M1_offset = Vector2(40, 0).rotated(shootingPoint.global_rotation) # shooting point slightly outside player
	
	new_bullet.set("NK", self) # set owner as NK
	new_bullet.dir = shootingPoint.global_rotation + offset
	new_bullet.spawnPos = shootingPoint.global_position + M1_offset
	new_bullet.spawnRot = global_rotation
	
	get_tree().current_scene.add_child(new_bullet) # make the new bullet a child of the player
	animation.play_animation("Firing")

func attack():
	stats.firing = true
	M1(0) 
	audioplayer.play_sound(audioplayer.NKfire1)
	animation.play_particles()
	movement.recoil(800)
	await get_tree().create_timer(stats.attack_cooldown).timeout # M1 cooldown
	M1(0)
	audioplayer.play_sound(audioplayer.NKfire1)
	animation.play_particles()
	movement.recoil(800)
	await get_tree().create_timer(stats.attack_cooldown).timeout # M1 cooldown
	M1(0)
	M1(PI/16)
	M1(-PI/16)
	audioplayer.play_sound(audioplayer.NKfire2)
	animation.play_particles2()
	movement.recoil(2400)
	stats.firing = false
	animation.play_animation("Idle")
	await get_tree().create_timer(stats.attack_cooldown).timeout # M1 cooldown
	stats.can_attack = true

func _physics_process(_delta: float) -> void:
	if controllers.distance_to_target <= 1200 and stats.Rstamina >= 3 and stats.can_attack:
		stats.can_attack = false
		await attack()
		stats.Rstamina -= 3
