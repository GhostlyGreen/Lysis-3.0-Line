extends Node2D

@onready var stats = %Stats
@onready var control = %Controllers
@onready var shooting_point = %ShootingPoint

@onready var items = %ItemInventory
@onready var item_handler = %ItemHandler

@onready var sfx = %Audio
@onready var vfx = $"../../Hitboxes/ShootingPoint/GPUParticles2D4"

func M2():
	const MOUSE2                   = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
	var new_bullet                 = MOUSE2                             .instantiate()
	new_bullet.damage = stats.m2_damage
	new_bullet.player = self
	
	new_bullet                     .set                                 ("Player", self)
	get_tree()                     .current_scene                       .add_child(new_bullet)
	sfx.play_sound(sfx.M2, sfx.M2sfx)
	new_bullet.global_position     = shooting_point            .global_position
	new_bullet.global_rotation     = shooting_point            .global_rotation
	stats.can_attack               = false
	emit_particle()
	control.m2Out                  .emit()
	stats.attack_cooldown_timer    .start()
	stats                          .spend_M2_charges(1)

func emit_particle():
	var particle = vfx.duplicate() as GPUParticles2D

	particle.emitting = false
	particle.one_shot = true

	get_tree().current_scene.add_child(particle)

	particle.global_position = shooting_point.global_position + Vector2(25,0).rotated(shooting_point.global_rotation)
	particle.global_rotation = shooting_point.global_rotation

	particle.finished.connect(particle.queue_free)

	particle.emitting = true

func AutonM2():
	if stats.can_attack and stats.M2_charges > 0:
		shooting_point    .look_at                                      (GameManager.mark_target.owner.global_position)
		const MOUSE2               = preload                            ("res://Scenes/Projectiles/Player/M2/M2Projectile.tscn")
		var new_bullet             = MOUSE2                             .instantiate()
		new_bullet                 .set                                 ("Player", self)
		new_bullet                 .speed                              *= 1.25
		get_tree()                 .current_scene                       .add_child(new_bullet)
		sfx.play_sound(sfx.M2, sfx.M2sfx)
		new_bullet.global_position = shooting_point            .global_position
		new_bullet.global_rotation = shooting_point            .global_rotation
		emit_particle()
		stats.can_attack           = false
		control.m2Out              .emit()
		stats.attack_cooldown_timer    .start()
		stats                     .spend_M2_charges(1)
