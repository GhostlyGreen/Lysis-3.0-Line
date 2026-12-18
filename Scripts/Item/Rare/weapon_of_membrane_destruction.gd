extends HomingProjectile


# BUG This Doesnt Work! You will probably need to completely overhaul this.

func explode():
	print("LOOK OVER HERE")
	if exploding:
		return
	print("ok stop looking")
	speed = 0
	exploding                 = true                # prevents multiple calls
	explosion.disabled        = false               # enables explosion hitbox
	#ExplosionVFX1.emitting    = true
	
	#if is_instance_valid(ExplosionVFX2):
	#	ExplosionVFX2.emitting    = true

	explosion.disabled        = false

	hitbox.scale              = Vector2.ZERO
	await get_tree().physics_frame

	tween                     = create_tween()
	
	hitbox.scale = Vector2.ZERO
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(hitbox, "scale", Vector2.ONE * scale_mod, 0.05)

	sprite.visible = false
	light.visible = false

	await get_tree().process_frame
	await get_tree().create_timer(time_before_despawn, true, false, true).timeout
	
	queue_free() # removes child

func _ready():
	super._ready()
	
	if is_instance_valid(start_sfx):
		start_sfx.pitch_scale = randf_range(0.95,1.05)
		start_sfx.play()
	
	if is_instance_valid(flight_sfx):
		flight_sfx.pitch_scale = randf_range(0.95,1.05)
		flight_sfx.play()
	
	explosion.disabled = true
	
	impact_detector.disabled = true
	await get_tree().create_timer(0.05, true, false, true).timeout
	impact_detector.disabled = false

func _physics_process(delta: float) -> void:
	rotation += rotation_calculator(delta)
	
	var direction = Vector2.RIGHT.rotated(rotation) # Define inital direction
	var movement = direction * speed * delta # calculates per-frame movement
	
	position += movement # Applies movement
	travelled_distance += movement.length() # measures travel distance
	
	
	
	
	if travelled_distance > max_range or (pierce_count) >= pierce_cap:
		sprite.visible = false
		impact_detector.disabled = true
		
		if is_instance_valid(fight_vfx):
			fight_vfx.emitting = false

func _on_impact_detector_area_entered(area: Area2D) -> void:
	
	if area.is_in_group("Enemy"): #and not areas_entered.has(area):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage/2)
			spawn_impact_fx()
			areas_entered.append(area)
			pierce_count += 1
			end_sfx.pitch_scale = randf_range(0.95, 1.05)
			end_sfx.play()
		
			HOME_ANGLE *= 2.25
			proc_items()
	explode()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"): #and not areas_entered.has(area):
		print("Look again lol")
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
			spawn_impact_fx()
			areas_entered.append(area)
		
			HOME_ANGLE *= 2.25
			proc_items()

func _on_hitbox_area_exited(_area: Area2D) -> void:
	pass
