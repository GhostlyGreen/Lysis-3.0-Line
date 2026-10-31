extends CharecterBodyProjectile

### --------------------------- VARIABLES --------------------------- ###
# References
@onready var collision = $Hitboxes/Hitbox
#@onready var impact_detector = $Impact_Detector


# Variables

### --------------------------- FUNCTIONS --------------------------- ###


func _ready():
	super._ready()
	collision_layer = 2
	collision_mask = 8
	speed = 500
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "speed", 3500, 0.5)

func _physics_process(delta: float) -> void:
	var distance = Vector2.RIGHT.rotated(dir) * speed
	
	velocity = distance
	travelled_distance += (distance.length() * delta)
	
	move_and_slide()
	if travelled_distance > max_range:
		queue_free()
