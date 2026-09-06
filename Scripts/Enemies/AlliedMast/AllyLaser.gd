@tool
class_name AllyLaser
extends ShapeCast2D

var hit = false

@export var damage = 45.0
## Speed at which the laser extends when first fired, in pixels per second.
@export var cast_speed := 7000.0
## Maximum length of the laser in pixels.
@export var max_length := 4000
## Distance in pixels from the origin to start drawing and firing the laser.
@export var start_distance := 0
## Base duration of the tween animation in seconds.
@export var growth_time := 0.05
@export var color := Color.WHITE: set = set_color
@export var thickness = 10

## If `true`, the laser is firing.
@export var is_casting := false: set = set_is_casting

var tween: Tween = null
@export var ignore_I_frames = false
var emission_box = 0
var position1 = Vector2.ZERO
var mid_point := Vector2.ZERO
@onready var line_2d: Line2D = $Line2D
@onready var line_width := line_2d.width

func _ready() -> void:
	hit = false
	set_color(color)
	set_is_casting(is_casting)
	line_2d.points[0] = Vector2.RIGHT * start_distance
	line_2d.points[1] = Vector2.ZERO
	line_2d.visible = false
	collision_mask = 1
	target_position.y = thickness


func _physics_process(delta: float) -> void:
	target_position.x = move_toward(
		target_position.x,
		max_length,
		cast_speed * delta
	)

	var laser_end_position := target_position
	force_shapecast_update()

	if is_colliding():
		laser_end_position = to_local(get_collision_point(0))
		var target = get_collider(0)
		var stats_node = target.owner.get_node_or_null("Stats")
		if stats_node != null and is_casting and not hit:
			stats_node.take_damage(damage)
			hit = true

	line_2d.points[1] = laser_end_position
	var laser_start_position := line_2d.points[0]
	mid_point = (laser_start_position + laser_end_position) / 2.0
	position1 = laser_start_position + (laser_end_position - laser_start_position) * 0.5
	emission_box = laser_end_position.distance_to(laser_start_position) * 0.5



func set_is_casting(new_value: bool) -> void:
	if is_casting == new_value:
		return
	is_casting = new_value

	set_physics_process(is_casting)

	if not line_2d:
		return

	if is_casting:
		var laser_start := Vector2.RIGHT * start_distance
		line_2d.points[0] = laser_start
		line_2d.points[1] = laser_start
		appear()
		
	else:
		target_position = Vector2.ZERO
		disappear()


func appear() -> void:
	hit = false
	line_2d.visible = true
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(line_2d, "width", line_width, growth_time * 2.0).from(0.0)


func disappear() -> void:
	hit = false
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(line_2d, "width", 0.0, growth_time/2).from_current()
	tween.tween_callback(line_2d.hide)


func set_color(new_color: Color) -> void:
	color = new_color
	if line_2d == null:
		return
	line_2d.modulate = new_color
