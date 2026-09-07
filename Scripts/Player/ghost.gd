extends Sprite2D


func _ready():
	var tween3 = create_tween()
	tween3.set_trans(Tween.TRANS_QUART)
	tween3.set_ease(Tween.EASE_IN)
	tween3.tween_property(self, "modulate:a", 0.0, 0.5)
	
	await tween3.finished
	queue_free()
