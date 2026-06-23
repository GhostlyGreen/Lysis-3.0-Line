extends Camera2D

@onready var Player = $"../Player"

func _process(delta: float) -> void:
	position = position.lerp(Player.position, delta * 3)
