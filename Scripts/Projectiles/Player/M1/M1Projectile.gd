# --- Defines Mouse1 specific projectile properties, excluding hit detection --- #

extends Projectile

@onready var collision = $Hitbox/Colision
@onready var impact_detector = $Impact_Detector
@onready var ImpactFx = $GPUParticles2D2
@onready var sfx = $AudioStreamPlayer2D
@onready var sprite = $Sprite2D
var areas_entered = []

var tween: Tween
func _ready():
	super._ready()
	look_at(get_global_mouse_position()) # look at mouse
	collision.disabled = true # disable collision - to aid in preventing collision with player
	await get_tree().create_timer(0.05).timeout 
	collision.disabled = false # enable collision
	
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
		$GPUParticles2D.emitting = false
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


func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy") and not areas_entered.has(area):
		spawn_impact_fx()
		areas_entered.append(area)
		pierce_count += 1
		sfx.pitch_scale = randf_range(0.95, 1.05)
		sfx.play()
