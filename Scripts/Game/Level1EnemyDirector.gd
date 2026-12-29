extends enemy_director

const WBC = preload("res://Scripts/Game/DirectorCards/WBC.tres")
const NK = preload("res://Scripts/Game/DirectorCards/NK.tres")
const MAST = preload("res://Scripts/Game/DirectorCards/Mast.tres")



func _ready() -> void:
	super()
	#Enemies.append(WBC)
	#Enemies.append(NK)
	#Enemies.append(MAST)
	await get_tree().create_timer(0.5).timeout
	call_deferred("spawn_enemies")

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("Debug"):
		credits += 20
		spawn_enemies()
