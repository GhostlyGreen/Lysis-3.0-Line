# --- Defines attributes specific to the R Projectile --- #
extends Projectile
@onready var projectile_sprite = $Sprite2D
@onready var collision = $Impact_Detector/Colision
@onready var explosion = $Hitbox/Colision
@onready var SFX = $AudioStreamPlayer2D
@onready var ExplosionVFX1 = $ExplosionVFX1
@onready var ExplosionVFX2 = $ExplosionVFX2
@onready var hitbox        = $Hitbox
var target : Vector2 = Vector2(5, 5)
var exploding = false

var tween        : Tween
var visual_tween : Tween

const TIME_UNTIL_EXPLOSION = 1.5

func explode():
	if exploding:
		return
	exploding = true # prevents multiple calls
	explosion.disabled = false # enables explosion hitbox
	ExplosionVFX1.emitting = true
	ExplosionVFX2.emitting = true
	
	hitbox.scale = Vector2.ZERO
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(hitbox, "scale", Vector2.ONE, 0.05)
	
	projectile_sprite.visible = false
	play_impact_sound()
	
	await get_tree().process_frame
	await get_tree().create_timer(1.5, true, false, true).timeout
	queue_free() # removes child

func _ready():
	super._ready()
	projectile_sprite.scale = Vector2(3.5,3.5)
	target = get_global_mouse_position()
	look_at(target) # rotation and alignment
	
	
	collision.disabled = true
	await get_tree().create_timer(0.05, true, false, true).timeout
	collision.disabled = false
	# makes sure projectile doesnt colide with player
	
	
	visual_tween = create_tween()
	visual_tween.set_trans(Tween.TRANS_SPRING)
	visual_tween.set_ease(Tween.EASE_OUT)
	visual_tween.tween_property(projectile_sprite, "scale", Vector2(4,4), TIME_UNTIL_EXPLOSION)
	
	tween = create_tween()
	tween.finished.connect(_on_tween_finished)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target, TIME_UNTIL_EXPLOSION)

func play_impact_sound():
	var audio := AudioStreamPlayer2D.new()
	audio.stream = preload("res://Assets/Sounds/Player SFX/Rexplode.mp3")
	audio.global_position = global_position
	audio.volume_db = 0

	get_tree().current_scene.add_child(audio)
	audio.play()

	audio.finished.connect(audio.queue_free)

func _physics_process(_delta: float) -> void:
	# Variables
	var multiplier = 0.95
	var Rotation = (PI/16)
	
	# Rotation
	Rotation *= multiplier 
	projectile_sprite.rotate(Rotation)
	
	## Movement
	#speed *= multiplier
	#global_position = global_position.move_toward(target, delta * speed)
	#
	## Logic
	#if global_position.distance_to(target) <= 5:
		#global_position = target
		#speed = 0
	#if speed < 75:
		#multiplier = 0.5
	#if speed < 40:
		#rotation = 0
		#speed = 0
	#if speed == 0 and not exploding:
		#explode()

func _on_tween_finished():
	explode()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		var enemy_effects = area.effects if "effects" in area else null
		if enemy_effects != null:
			enemy_effects.apply_poison(8.0)
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)


func _on_impact_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		var enemy_stats = area.stats if "stats" in area else null
		if enemy_stats != null:
			enemy_stats.take_damage(damage)
