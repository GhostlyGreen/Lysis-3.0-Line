extends PlayerStraightProjectie



func _physics_process(delta: float) -> void:
	super(delta)
	var Rotation = (PI/72)
	Rotation *= ((sqrt(speed))/6)
	sprite.rotate(Rotation)
