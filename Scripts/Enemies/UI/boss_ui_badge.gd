extends Control

@onready var nameText = $Container/MarginContainer/NameHealthSCT/PanelContainer/MarginContainer/Name
@onready var healthBar = $Container/MarginContainer/NameHealthSCT/PanelContainer/MarginContainer2/Healthbar
#@onready var status = $Container/MarginContainer/NameHealthSCT/StatusCombo/Status
@onready var combo = $Container/MarginContainer/NameHealthSCT/StatusCombo/Combo
@onready var title = $Container/MarginContainer/NameHealthSCT/MarginContainer/PanelContainer2/Title


@export var UIname = "NAME"
@export var UItitle = "TITLE"

func _ready() -> void:
	nameText.text = UIname
	title.text = UItitle
	combo.visible = false
