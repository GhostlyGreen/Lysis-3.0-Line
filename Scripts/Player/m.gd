extends Node2D

@onready var stats   = %Stats
@onready var cam = %Camera2D
@onready var control = %Controllers
@onready var movement = %MovementRotation
@onready var hitbox = $"../../Hitboxes/Hitbox/Colision"

func Mitosis():
	var new_mob              = preload("res://Scenes/Player.tscn").instantiate()
	stats.decay              = true
	get_tree()               .current_scene.add_child(new_mob)
	
	new_mob.global_position  = global_position
	new_mob.miotic           = true
	new_mob.Mitosis_Charges  = 0
	control.control_mode     = control.ControlMode.FOLLOW
	
	

	new_mob                  .get_node("Visuals/Camera2D").queue_free()   
	cam                      .reparent(new_mob)
	cam                      .make_current()
	new_mob                  .Camera = cam             
	
	new_mob                  .movement.start_dash()   
	
	#stats                    .cleave(2)
	stats                    .clone = true
	#new_mob                  .cleave(2)
	
	if new_mob               .mioticDebuff.is_stopped():
		new_mob              .mioticDebuff.start()
	
	control                  .follow_target = new_mob
	new_mob                  .hitbox.disabled = true
	stats.speed             *= 1.35   
	stats.attack_cooldown   *= 0.9
	new_mob.mitosisCooldown  .start()
	
	call_deferred("emit_signal", "MOut")
	#badge.visible            = false
