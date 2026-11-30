extends Node2D
class_name Base_item

@export var resource: Item     = preload("res://Resources/Items/BaseItem.tres")

@onready var icon   : Sprite2D = $Icon

func _ready() -> void:
	icon.texture = resource.icon

func remove():
	queue_free()
