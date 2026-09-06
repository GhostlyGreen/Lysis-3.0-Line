# --- Defines properties of allied hitboxes, including recieving damage --- #
class_name AHitbox
extends Area2D

@onready var stats = owner.get_node("Stats")
@onready var effects = owner.get_node("StatusEffects")

@export var damage = 0
@export var contact_damage = 0

var damage_type = Enums.enemy_damage_type.contact





func _ready() -> void:
	area_entered.connect(on_area_entered)
	add_to_group("Enemy")
	monitoring = true
	monitorable = true

func on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemy"):
		var enemy = area.owner.get_node_or_null("Stats")
		if enemy != null:
			enemy.take_damage(contact_damage)

		stats.take_damage(area.damage)
		if area.is_in_group("Poisoning"):
			effects.is_poisoned = true
			effects.apply_poison()

	if area.is_in_group("Marking"):
		GameManager.apply_mark(area.owner)
