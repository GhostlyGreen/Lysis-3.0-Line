extends ProgressBar

@onready var player = get_parent()



func _ready() -> void:
	player.stamina_changed.connect(update)
	update()
	min_value = 0
	max_value = player.stamina_max

func update():
	value = player.stamina
	print(player.stamina)
