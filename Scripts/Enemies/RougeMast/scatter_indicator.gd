extends Polygon2D

var spread = 0.0


func _on_visibility_changed() -> void:
	if visible:
		spread = 0.0

func _physics_process(delta: float) -> void:
	if spread <= 88:
		spread += 88 * delta * .5
	
	var points = polygon
	points[0] = Vector2(0, 0)
	points[1] = Vector2(1998, spread)
	points[2] = Vector2(1998, -spread)
	polygon = points
