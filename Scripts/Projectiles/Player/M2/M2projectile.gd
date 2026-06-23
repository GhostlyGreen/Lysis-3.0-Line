# --- Defines Mouse2 specific projectile properties, excluding hit detection --- #
# Refer to M1Projectile.gd for more in depth documentation

extends Projectile

@onready var collision = $Hitbox/Colision
@onready var impact_detector = $Impact_Detector/Colision

func _ready():
	super._ready()
	look_at(get_global_mouse_position()) # looks at mouse
	collision.disabled = true # disables collision 
	await get_tree().create_timer(0.05).timeout
	collision.disabled = false # enables collision
	

func _physics_process(delta: float) -> void:
	var direction = Vector2.RIGHT.rotated(rotation) # define initial direction
	var movement = direction * speed * delta # calculates per-frame movement
	position += movement
	travelled_distance += movement.length()
	if travelled_distance > max_range:
		queue_free()
