extends CharacterBody2D
class_name CharecterBodyProjectile
### --- REWORK PROJECTILES TO USE THIS INSTEAD!!! --- ###

### --------------------------- VARIABLES --------------------------- ###

@onready var sprite = $Visuals/Sprite2D

# Export Variables
@export var player = false
@export var speed = 2000
@export var max_range = 1250

var damage_type = Enums.enemy_damage_type.projectile

# Regulatory Variables
var travelled_distance = 0

var dir: float
var spawnPos: Vector2
var spawnRot: float

### --------------------------- FUNCTIONS --------------------------- ###

# Initials
func _ready() -> void:
	global_position = spawnPos
	global_rotation = dir
	#add_to_group("Enemy")


# Life Cycleaaaaaaaaa
func _physics_process(delta: float) -> void:
	var distance = Vector2.RIGHT.rotated(dir) * speed
	
	velocity = distance
	travelled_distance += (distance.length() * delta)
	
	move_and_slide()
	if travelled_distance > max_range:
		queue_free()


# Signal Based
func _on_hitbox_remove_mother_projectile() -> void:
	queue_free()
	# When something triggers the remover mother projectile signal (I.E Pierce cap, delete projectile)
