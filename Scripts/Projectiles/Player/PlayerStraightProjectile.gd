extends Projectile
class_name PlayerStraightProjectie

var player
var player_items
var item_handler 

@export_category("Collision")
@export var collision  : CollisionShape2D

@export_category("Visuals")
@export var ImpactFx   : GPUParticles2D
@export var flightFx   : GPUParticles2D
@export var throwFX    : GPUParticles2D
@export var sprite     : Sprite2D
@export var light      : Light2D

@export_category("Audio")
@export var start_sfx  : AudioStreamPlayer2D
@export var flight_sfx : AudioStreamPlayer2D
@export var end_sfx    : AudioStreamPlayer2D
var areas_entered = []

var tween: Tween

var spawn_tween: Tween

func _ready():
	super._ready()
	
	player_items = player.items
	item_handler = player.item_handler
	
	look_at(get_global_mouse_position()) # look at mouse
	collision.disabled = true # disable collision - to aid in preventing collision with player
	await get_tree().create_timer(0.05).timeout 
	collision.disabled = false # enable collision
	
	if is_instance_valid(throwFX):
		throwFX.emitting = true

	if is_instance_valid(start_sfx):
		start_sfx.pitch_scale = randf_range(0.95,1.05)
		start_sfx.play()

	if is_instance_valid(flight_sfx):
		flight_sfx.pitch_scale = randf_range(0.95,1.05)
		flight_sfx.play()


	spawn_tween = create_tween()
	spawn_tween.set_ease(Tween.EASE_OUT)
	spawn_tween.set_trans(Tween.TRANS_SINE)
	spawn_tween.set_parallel(true)

	modulate.a = 0.15
	spawn_tween.tween_property(self, "modulate:a", 1, 0.1)

	sprite.scale = Vector2(0.1, 0.1)
	spawn_tween.tween_property(sprite, "scale", Vector2(3,3),0.1)

	tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	
	tween.tween_property(self, "speed", max_speed,0.25)

func _physics_process(delta: float) -> void:
	var direction = Vector2.RIGHT.rotated(rotation) # Define inital direction
	var movement = direction * speed * delta # calculates per-frame movement
	position += movement # Applies movement
	
	travelled_distance += movement.length() # measures travel distance
	if travelled_distance > max_range or (pierce_count) >= pierce_cap:
		
		sprite.visible = false
		collision.disabled = true
		
		if is_instance_valid(flightFx):
			flightFx.emitting = false
		
		if is_instance_valid(light):
			light.visible = false
		
		await get_tree().create_timer(1.0).timeout
		queue_free()

func spawn_impact_fx() -> void:
	var fx := ImpactFx.duplicate() as GPUParticles2D
	fx.global_rotation = global_rotation
	get_tree().current_scene.add_child(fx)   
	fx.global_position = ImpactFx.global_position
	fx.global_rotation =  ImpactFx.global_rotation
	fx.emitting = true
	fx.finished.connect(fx.queue_free)      

func proc_items():
	for item in player_items.items:
		for effect in item.effects:
			if effect is ProcItem:
				var roll = randf()
				if roll < effect.proc_chance:
					effect.activate(item_handler, player_items.items[item], damage)

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy") and not areas_entered.has(area):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
			
			if is_instance_valid(ImpactFx):
				spawn_impact_fx()
			
			
			areas_entered.append(area)
			pierce_count += 1
			
			if is_instance_valid(end_sfx):
				end_sfx.pitch_scale = randf_range(0.95, 1.05)
				end_sfx.play()
			
			proc_items()
		
		var enemy_effects = area.effects if "effects" in area else null
		if enemy_effects != null:
			GameManager.apply_mark(enemy_effects)
func _on_hitbox_area_exited(area: Area2D) -> void:
	if area.is_in_group("Enemy") and areas_entered.has(area):
			areas_entered.erase(area)
