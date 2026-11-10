extends Area2D

@onready var Colision = $Colision
@onready var stats    = %Stats

var can_take_damage = true

var contact_damage_dictionary = {}

func _init() -> void:
	monitoring = true
	monitorable = true
	collision_layer = 8

func _ready() -> void:
	area_entered.connect(on_area_entered)
	area_exited.connect(on_area_exited)


func _physics_process(_delta: float) -> void:
	for enemy in contact_damage_dictionary:
		if can_take_damage == true:
			stats.take_damage(contact_damage_dictionary[enemy])

func on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"): # Are you an enemy?
		
		match area.damage_type: # What is trying to deal damage?
			Enums.enemy_damage_type.hitscan: # Hitscan?
				pass # This is done by the raycast
			Enums.enemy_damage_type.projectile: # Projectile?
				stats.take_damage(area.damage)
			Enums.enemy_damage_type.contact: # Contact?
				if not contact_damage_dictionary.has(area):
					contact_damage_dictionary[area] = area.contact_damage

func on_area_exited(area: Area2D) -> void:
	if area.is_in_group("Enemy") and Enums.enemy_damage_type.contact:
		contact_damage_dictionary.erase(area)
