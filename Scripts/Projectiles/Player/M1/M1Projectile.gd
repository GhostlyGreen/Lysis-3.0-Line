# --- Defines Mouse1 specific projectile properties, excluding hit detection --- #

extends Projectile

@onready var collision = $Hitbox/Colision
@onready var impact_detector = $Impact_Detector


func _ready():
	super._ready()
	look_at(get_global_mouse_position()) # look at mouse
	collision.disabled = true # disable collision - to aid in preventing collision with player
	await get_tree().create_timer(0.05).timeout 
	collision.disabled = false # enable collision


func _physics_process(delta: float) -> void:
	var direction = Vector2.RIGHT.rotated(rotation) # Define inital direction
	var movement = direction * speed * delta # calculates per-frame movement
	position += movement # Applies movement
	travelled_distance += movement.length() # measures travel distance
	if travelled_distance > max_range or pierce_count > pierce_cap:
		queue_free()
