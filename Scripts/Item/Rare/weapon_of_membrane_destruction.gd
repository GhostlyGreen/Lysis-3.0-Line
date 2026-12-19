extends HomingProjectile
class_name missle

@export var explosion         : CollisionShape2D
@export var explosion_hitbox  : Area2D 
@export var ExplosionVFX      : GPUParticles2D

func explode():
	if exploding:
		return

	exploding                 = true                
	await get_tree().process_frame                  # DO NOT TOUCH THIS! The rest of this script breaks without this. Couldn't tell you why.

	speed                     = 0
	explosion.disabled        = false               # enables explosion hitbox
	impact.disabled           = true

	if is_instance_valid(fight_vfx):
		fight_vfx.emitting    = false
	if is_instance_valid(ExplosionVFX):
		ExplosionVFX.emitting    = true



	explosion.scale              = Vector2.ZERO
	sprite.visible               = false
	light.visible                = false
	tween                        = create_tween()
	explosion.scale = Vector2.ZERO

	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(explosion, "scale", Vector2.ONE, 0.05)


	await get_tree().create_timer(time_before_despawn, true, false, true).timeout
	queue_free() 

func _ready():
	super._ready()
	explosion_hitbox.collision_layer = 0
	explosion_hitbox.collision_mask  = 0
	explosion_hitbox.monitoring      = true
	explosion_hitbox.monitorable     = true
	explosion.disabled               = true

	explosion_hitbox.set_collision_layer_value(7, true)
	explosion_hitbox.set_collision_mask_value(1, true)


	if is_instance_valid(start_sfx):
		start_sfx.pitch_scale = randf_range(0.95,1.05)
		start_sfx.play()

	if is_instance_valid(flight_sfx):
		flight_sfx.pitch_scale = randf_range(0.95,1.05)
		flight_sfx.play()


	explosion.disabled = true

	impact.disabled = true
	await get_tree().create_timer(0.05, true, false, true).timeout
	impact.disabled = false
	rotation_degrees = randf_range(-180, 180)

func _physics_process(delta: float) -> void:
	if exploding:
		return

	rotation += rotation_calculator(delta)

	var direction = Vector2.RIGHT.rotated(rotation)
	var movement = direction * speed * delta

	position += movement
	travelled_distance += movement.length()

	if travelled_distance > max_range or pierce_count >= pierce_cap:
		sprite.visible = false
		impact.disabled = true

		if is_instance_valid(fight_vfx):
			fight_vfx.emitting = false


func _on_impact_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"): #and not areas_entered.has(area):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage/3)
			spawn_impact_fx()
			areas_entered.append(area)
			pierce_count += 1
			end_sfx.pitch_scale = randf_range(0.95, 1.05)
			end_sfx.play()

			HOME_ANGLE *= 2.25
			proc_items()
		explode()

func _on_explosion_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"): #and not areas_entered.has(area):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
			spawn_impact_fx()
			areas_entered.append(area)
		
			HOME_ANGLE *= 2.25
			proc_items()

func _on_explosion_area_exited(_area: Area2D) -> void:
	pass
