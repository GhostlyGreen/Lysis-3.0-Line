extends Node

@onready var stats = %Stats

var items : Dictionary[String, int] = {}

signal item_added(item)
signal item_removed(item)

func _ready():
	item_added.connect(_on_item_added)
	item_removed.connect(_on_item_removed)

func add_item(item):
	items[item.item_name] = items.get_or_add(item.item_name, 0) + 1
	item_added.emit(item)


func _on_item_added(item: Item):
	var effector1 = stats.get(item.effector1)
	var effector2 = stats.get(item.effector2)
	var effector3 = stats.get(item.effector3)
	var effector4 = stats.get(item.effector4)
	var effector5 = stats.get(item.effector5)

	if not item.effector1.is_empty():
		stats.set(item.effector1, effector1 * item.float_value1)

	if not item.effector2.is_empty():
		stats.set(item.effector2, effector2 * item.float_value2)

	if not item.effector3.is_empty():
		stats.set(item.effector3, effector3 * item.float_value3)

	if not item.effector4.is_empty():
		stats.set(item.effector4, effector4 + item.int_value)

	if not item.effector5.is_empty():
		stats.set(item.effector5, item.bool_value)

func _on_item_removed(item):
	pass
