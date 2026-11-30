extends Node

@onready var item_detector  = %ItemDetection
@onready var item_inventory = %ItemInventory
var global_position : Vector2

var grabbable_items                      = []

func _physics_process(_delta: float) -> void:

	if grabbable_items.is_empty():
		return

	var item = get_nearest_item()

	if item == null:
		return

	# Display Item UI Info

	if Input.is_action_just_pressed("Collect"):
		item_inventory.add_item(item.resource)
		grabbable_items.erase(item)
		item.remove()

func get_nearest_item() -> Base_item:
	
	var nearest_item     : Base_item = null
	var nearest_distance : float     = INF

	for item in grabbable_items:

		if not is_instance_valid(item):
			continue

		var distance                 = item_detector.global_position.distance_to(item.global_position)

		if distance                  < nearest_distance:
			nearest_distance         = distance
			nearest_item             = item

	return nearest_item

func _on_item_detection_area_entered(area: Area2D) -> void:
	var item = area.get_parent()
	
	if not item is Base_item:
		return
	
	grabbable_items.append(item)
func _on_item_detection_area_exited(area: Area2D) -> void:
	var item = area.get_parent()
	
	if not item is Base_item:
		return
	
	grabbable_items.erase(item)
