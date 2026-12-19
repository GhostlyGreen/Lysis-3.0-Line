extends Projectile
class_name PlayerDropProjectile

var player
var player_items
var item_handler 

@export_category("collision")
@export var impact            : CollisionShape2D
@export var impact_hitbox     : Area2D
@export var explosion         : CollisionShape2D
@export var explosion_hitbox  : Area2D                     # Tied to explosion

@export_category("Visuals")
@export var projectile_sprite : Sprite2D
@export var ExplosionVFX1     : GPUParticles2D
@export var ExplosionVFX2     : GPUParticles2D
@export var light             : PointLight2D


@export_category("Audio")
@export var start_sfx         : AudioStreamPlayer2D
@export var flight_sfx        : AudioStreamPlayer2D
@export var end_sfx           : AudioStreamPlayer2D

var target                    : Vector2             = Vector2(5, 5)
var exploding                                       = false

var tween                     : Tween
var visual_tween              : Tween

@export_category("General")
@export var scale_mod         : Vector2                   = Vector2(1.0,1.0)
@export var distance_reduction: float                     = 1.0
@export var TIME_UNTIL_EXPLOSION                          = 1.5
@export var poison_inflict    : bool                      = true
@export var time_before_despawn : float                   = 1.5

func explode():
	if exploding:
		return
	exploding                 = true                # prevents multiple calls
	explosion.disabled        = false               # enables explosion hitbox
	ExplosionVFX1.emitting    = true
	
	if is_instance_valid(ExplosionVFX2):
		ExplosionVFX2.emitting    = true

	explosion_hitbox.scale              = Vector2.ZERO

	tween                     = create_tween()

	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(explosion_hitbox, "scale", Vector2.ONE * scale_mod, 0.05)

	projectile_sprite.visible = false
	play_impact_sound()
	light.visible = false

	await get_tree().process_frame
	await get_tree().create_timer(time_before_despawn, true, false, true).timeout
	
	queue_free() # removes child

func _ready():
	super._ready()
	projectile_sprite.scale  = (Vector2(1.5,1.5) * scale_mod)
	target                   = get_global_mouse_position()
	look_at(target) 
	
	if is_instance_valid(start_sfx):
		start_sfx.pitch_scale = randf_range(0.95,1.05)
		start_sfx.play()
	
	if is_instance_valid(flight_sfx):
		flight_sfx.pitch_scale = randf_range(0.95,1.05)
		flight_sfx.play()
	
	impact.disabled = true
	await get_tree().create_timer(0.05, true, false, true).timeout
	impact.disabled = false
	# makes sure projectile doesnt colide with player
	
	
	visual_tween             = create_tween()
	visual_tween.set_trans(Tween.TRANS_SPRING)
	visual_tween.set_ease(Tween.EASE_OUT)
	visual_tween.tween_property(projectile_sprite, "scale", Vector2(3.5,3.5) * scale_mod , TIME_UNTIL_EXPLOSION)
	
	tween                    = create_tween()
	tween.finished.connect(_on_tween_finished)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target * distance_reduction, TIME_UNTIL_EXPLOSION)

func play_impact_sound():
	var Audio             = end_sfx.duplicate()
	#Audio.stream          = preload("res://Assets/Sounds/Player SFX/Rexplode.mp3")
	Audio.global_position = global_position
	Audio.volume_db       = 0

	get_tree().current_scene.add_child(Audio)
	Audio.play()

	Audio.finished.connect(Audio.queue_free)

func _on_tween_finished():
	explode()

func _on_explosion_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		var enemy_effects = area.effects if "effects" in area else null
		if enemy_effects != null and poison_inflict == true:
			enemy_effects.apply_poison(8.0)
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)

func _on_impact_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
