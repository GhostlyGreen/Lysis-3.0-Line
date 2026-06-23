extends PHitbox


@onready var colision_shape =  $Colision

func _ready() -> void:
	super()
	add_to_group("Marking")

func set_disabled(is_disabled: bool) -> void:
	colision_shape.set_deferred("disabled", is_disabled)
