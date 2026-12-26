extends Node2D
class_name enemy_director

@onready var level = get_tree().current_scene
@onready var player = get_parent().get_node("Player")
@onready var credit_timer = $CreditTimer
var credit_timer_duration = 3
var credit_regen_amount = 1
var credit_scale_factor := 1.0

var credits := 2

@onready var adaptive_timer = $AdaptiveTimer


@onready var spawn_timer = $SpawnTimer
@onready var label = $CanvasLayer/RichTextLabel

var current_enemies         : Dictionary = {}

var spawn_timer_duration
const SPAWNTIMER_MIN = 9.0
const SPAWNTIMER_MAX = 20.0

const DRAW_MIN_BASE = 2
const DRAW_MAX_BASE = 5

var DRAW_MIN = DRAW_MIN_BASE
var DRAW_MAX = DRAW_MAX_BASE

const MIN_RADIUS = 600
const MAX_RADIUS = 1200

const PERCENT_REQUIRED     = 0.85
const CREDIT_REFUND_FACTOR = 0.5
var ADAPTIVE_TIME_SCALAR = 6

var credits_spent_last_spawn : int

var Enemies = [
	]

func _ready() -> void:
	credit_timer.wait_time = credit_timer_duration
func choose_cards(pool):
	var total_weight := 0.0
	for card in pool:
		total_weight += card.weight
	var roll = randf() * total_weight
	for card in pool:
		if roll < card.weight:
			return card
		roll -= card.weight
	
	return pool[-1]  # If something goes wrong
func draw_cards():
	var credits_spent = 0
	var chosen_cards: Array = []
	
	var draw_number = randi_range(DRAW_MIN,DRAW_MAX)
	
	for i in range(draw_number):
		var in_budget = Enemies.filter(func(card): return card.cost <= credits - credits_spent)
		
		# DOCUMENTATION
		# Array.filter returns an array which fits some sort of criteria, defined by its argument
		# func(card) is defined here, its returning cost of card compared to our remaining spawn budget
		# Here, resultant array in_budget is the enemies array filtered by which ones are in budget
		
		if in_budget.is_empty():
			break
		
		var card = choose_cards(in_budget)
		chosen_cards.append(card)
		credits_spent += card.cost
	credits -= credits_spent  
	credits_spent_last_spawn = credits_spent
	return chosen_cards

func spawn_enemies():
	current_enemies.clear() # Last batch only!
	var enemies = draw_cards()
	var location = get_spawn_position()
	
	for enemy in enemies:
		
		var enemy_instance = enemy.scene.instantiate()
		enemy_instance.name = enemy_instance.scene_file_path.get_file().get_basename()
		
		level.add_child(enemy_instance)
		enemy_instance.global_position = location
	
		current_enemies[enemy_instance] = enemy # With this, the spawning card is would be current_enemies.get(enemy_instance)
	
	#label.text = str(credits) 
	
	await get_tree().process_frame
	adaptive_timer.start()

func update_enemy_dictionaries():
	
	var credit_refund_amount : int = 0
	
	for enemy_instance in current_enemies.keys():
		if not is_instance_valid(enemy_instance):

			var enemy_card = current_enemies[enemy_instance]
			credit_refund_amount += (enemy_card.cost / CREDIT_REFUND_FACTOR)
			current_enemies.erase(enemy_instance)
	
	return credit_refund_amount

func get_spawn_position() -> Vector2:
	var angle = randf() * TAU
	var radius = randf_range(MIN_RADIUS, MAX_RADIUS)
	return player.global_position + Vector2(cos(angle), sin(angle)) * radius

func _on_credit_timer_timeout() -> void:
	credits += int(1 * credit_scale_factor)
	credit_scale_factor += 0.05
	#label.text = str(credits) 

func _on_spawn_timer_timeout() -> void:
	spawn_enemies()
	spawn_timer_duration = randf_range(SPAWNTIMER_MIN, SPAWNTIMER_MAX)
	spawn_timer.start(spawn_timer_duration)


func _on_adaptive_timer_timeout() -> void:
	var credit_refund = update_enemy_dictionaries()
	var adaptive
	
	credits += credit_refund
	print("Credit Refund: ",credit_refund)
	
	
	
	#var time_mod = credit_refund
	if credit_refund >= (credits_spent_last_spawn * PERCENT_REQUIRED)/CREDIT_REFUND_FACTOR:
		adaptive = true
		spawn_timer.stop()
		spawn_timer_duration = (randf_range(SPAWNTIMER_MIN, SPAWNTIMER_MAX)/ADAPTIVE_TIME_SCALAR)
		spawn_timer.start(spawn_timer_duration)
		ADAPTIVE_TIME_SCALAR += 1
		DRAW_MAX += 1
		DRAW_MIN += 1
	else:
		adaptive = false
		ADAPTIVE_TIME_SCALAR = 3
		DRAW_MAX = DRAW_MAX_BASE
		DRAW_MIN = DRAW_MIN_BASE
	
	label.text = "Credits: %s\nCredits Spent Last Spawn: %s\nCredit Refund: %s\nAdaptive Threshold: %s\nAdaptive Timer: %s\nTime Scalar: %s\nDraw Min: %s\nDraw Max: %s" % [credits, credits_spent_last_spawn, credit_refund,(credits_spent_last_spawn * PERCENT_REQUIRED)/CREDIT_REFUND_FACTOR, adaptive, ADAPTIVE_TIME_SCALAR, DRAW_MIN, DRAW_MAX]
