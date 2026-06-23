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
