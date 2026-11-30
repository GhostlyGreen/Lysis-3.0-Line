# --- Defines properties of enemy hitboxes, including recieving damage --- #
class_name EHitbox
extends Area2D

@onready var stats = owner.get_node("Stats")
@onready var effects = owner.get_node("StatusEffects")

@export var damage = 20
@export var contact_damage = 15

var damage_type = Enums.enemy_damage_type.contact


func _ready() -> void:
	#area_entered.connect(on_area_entered)
	add_to_group("Enemy")
	monitoring = true
	monitorable = true
