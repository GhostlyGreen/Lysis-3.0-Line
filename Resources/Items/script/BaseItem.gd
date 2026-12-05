extends Resource
class_name Item

@export_group("General Data")
#@export var scene: PackedScene
@export var icon: Texture2D
@export var item_name: String
@export_multiline var description: String

@export_group("Effects")
@export var effects: Array[ItemEffect] = []

@export_group("Category")
@export_enum("Common", "Rare", "Legendary", "Symbiotic")
var rarity: String = "Common"
