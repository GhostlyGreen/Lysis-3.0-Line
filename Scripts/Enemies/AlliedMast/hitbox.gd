extends AHitbox

func _ready() -> void:

	area_entered.connect(on_area_entered)
	add_to_group("Ally")
	monitoring = true
	monitorable = true
