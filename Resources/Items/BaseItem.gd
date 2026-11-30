extends Resource
class_name Item

@export_group("General Data")
@export var scene                 : PackedScene # Scene
@export var icon                  : Texture2D
@export var item_name             : String
@export_multiline var description : String      # text description for item

@export_group("Values")
@export var float_value1          : float       # Multiplier value
@export var float_value2          : float       # Multiplier value
@export var float_value3          : float       # Multiplier value

@export var int_value             : int         # I dont expect this to see a lot of use

@export var bool_value            : bool

@export var effector1             : String      # What stat am I modifying?
@export var effector2             : String      # What stat am I modifying?
@export var effector3             : String      # What stat am I modifying?
@export var effector4             : String      # What stat am I modifying?
@export var effector5             : String      # What stat am I modifying?

@export_group("Category")
@export_enum("Additive", "Multiplicative", "Boolean")
var type                          : String = "Multiplicative"
@export_enum("Common", "Rare", "Legendary", "Symbiotic")
var rarity                        : String = "Common"
