extends Node2D
class_name enemy_director

@onready var level = get_tree().current_scene
@onready var player = get_parent().get_node("Player")
@onready var credit_timer = $CreditTimer
var credit_timer_duration = 3
var credit_regen_amount = 1
var credit_scale_factor := 1.0

var credits := 2

@onready var spawn_timer = $SpawnTimer
@onready var label = $CanvasLayer/RichTextLabel

var spawn_timer_duration
const SPAWNTIMER_MIN = 9.0
const SPAWNTIMER_MAX = 20.0

const DRAW_MIN = 2
const DRAW_MAX = 5

const MIN_RADIUS = 600
const MAX_RADIUS = 1200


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
	var draw_number = randi_range(DRAW_MIN,DRAW_MAX)
	var credits_spent = 0
	var chosen_cards: Array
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
	return chosen_cards
func spawn_enemies():
	var enemies = draw_cards()
	var location = get_spawn_position()
	for enemy in enemies:
		var enemy_instance = enemy.scene.instantiate()
		level.add_child(enemy_instance)
		enemy_instance.global_position = location
	label.text = str(credits) 

func get_spawn_position() -> Vector2:
	var angle = randf() * TAU
	var radius = randf_range(MIN_RADIUS, MAX_RADIUS)
	return player.global_position + Vector2(cos(angle), sin(angle)) * radius

func _on_credit_timer_timeout() -> void:
	credits += int(1 * credit_scale_factor)
	credit_scale_factor += 0.05
	label.text = str(credits) 


func _on_spawn_timer_timeout() -> void:
	spawn_enemies()
	spawn_timer_duration = randf_range(SPAWNTIMER_MIN, SPAWNTIMER_MAX)
	spawn_timer.start(spawn_timer_duration)
