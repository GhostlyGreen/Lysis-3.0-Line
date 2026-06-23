extends Healthbar

@onready var text = $Label
@onready var player = $"../../../../../../.."
@onready var miotic_timer = player.get_node("Logic/MioticDebuff")

func _ready() -> void:
	player.cleaved.connect(_on_player_cleaved)
	miotic_timer.connect("timeout", _on_miotic_debuff_timeout)

func _set_health(new_health):
	super(new_health)
	text.text = str(health) + " / " + str(max_value)
