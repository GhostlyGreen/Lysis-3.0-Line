extends Projectile

@onready var collision       = $Hitbox/Colision
@onready var impact_detector = $Impact_Detector
@onready var ImpactFx        = $GPUParticles2D2
@onready var sfx             = $AudioStreamPlayer2D
@onready var sprite          = $Sprite2D 

var player
var player_items
var item_handler 

@onready var retarget_timer  = $Retarget

#@onready var dust   = $GPUParticles2D3
var areas_entered = []

var tween      : Tween
var spawn_tween: Tween

var target     #: CharacterBody2D

const TIME_BETWEEN_RETARGET : float = 0.05
var HOME_ANGLE              : float = deg_to_rad(180)

func get_nearest_enemy():
	var enemies : Array[CharacterBody2D] = []
	
	for node in get_tree().get_nodes_in_group("Enemy"):
		if node is CharacterBody2D:
			enemies.append(node)
	
	var nearest = null
	var nearest_dist = INF
	
	for a in enemies:
		if not is_instance_valid(a):
			continue
		
		var d = global_position.distance_to(a.global_position)
		
		if d < nearest_dist:
			nearest_dist = d
			nearest = a
	
	return nearest

func _ready():
	super._ready()
	
	player_items = player.items
	item_handler = player.item_handler
	
	retarget_timer.start(TIME_BETWEEN_RETARGET)
	
	look_at(get_global_mouse_position()) # look at mouse
	collision.disabled = true # disable collision - to aid in preventing collision with player
	await get_tree().create_timer(0.05).timeout 
	collision.disabled = false # enable collision
	#dust.emitting = true
	

	
	spawn_tween = create_tween()
	spawn_tween.set_ease(Tween.EASE_OUT)
	spawn_tween.set_trans(Tween.TRANS_SINE)
	spawn_tween.set_parallel(true)

	modulate.a = 0.15
	spawn_tween.tween_property(self, "modulate:a", 1, 0.1)

	sprite.scale = Vector2(0.1, 0.1)
	spawn_tween.tween_property(sprite, "scale", Vector2(2,5),0.1)

	tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	
	tween.tween_property(self, "speed", max_speed,0.25)
	await get_tree().process_frame
	target = get_nearest_enemy()


func _physics_process(delta: float) -> void:
	rotation += rotation_calculator(delta)
	
	var direction = Vector2.RIGHT.rotated(rotation) # Define inital direction
	var movement = direction * speed * delta # calculates per-frame movement
	
	position += movement # Applies movement
	travelled_distance += movement.length() # measures travel distance
	
	
	
	
	if travelled_distance > max_range or (pierce_count) >= pierce_cap:
		sprite.visible = false
		collision.disabled = true
		$GPUParticles2D.emitting = false
		queue_free()

func spawn_impact_fx() -> void:
	var fx := ImpactFx.duplicate() as GPUParticles2D
	fx.global_rotation = global_rotation
	get_tree().current_scene.add_child(fx)   
	fx.global_position = ImpactFx.global_position
	fx.global_rotation =  ImpactFx.global_rotation
	fx.emitting = true
	fx.finished.connect(fx.queue_free)      

func rotation_calculator(delta) -> float:

	if is_instance_valid(target):
		var target_angle = (target.global_position - global_position).angle()
		return clampf(
			angle_difference(global_rotation, target_angle),
			-HOME_ANGLE * delta,
			HOME_ANGLE  * delta)
	else:
		return 0.0

func proc_items():
	for item in player_items.items:
		for effect in item.effects:

			var roll = randf()
			if roll < effect.proc_chance:
				effect.activate(item_handler, player_items.items[item], damage)

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"): #and not areas_entered.has(area):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
			spawn_impact_fx()
			areas_entered.append(area)
			pierce_count += 1
			sfx.pitch_scale = randf_range(0.95, 1.05)
			sfx.play()
		
			HOME_ANGLE *= 2.25
			proc_items()
		
		var enemy_effects = area.effects if "effects" in area else null
		if enemy_effects != null:
			GameManager.apply_mark(enemy_effects)

func _on_hitbox_area_exited(area: Area2D) -> void:
	if area.is_in_group("Enemy") and areas_entered.has(area):
			areas_entered.erase(area)

func _on_retarget_timeout() -> void:
	target = get_nearest_enemy()
	retarget_timer.start(TIME_BETWEEN_RETARGET)
