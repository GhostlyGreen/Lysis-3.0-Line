extends Stats


var laser_warmup := 3.0


### Dash
var is_dashing = false
var dash_speed = 6000 
var dash_velocity = 6000
var dash_time_elapsed = 0.0
var dash_duration = 0.15 
var DASH_DECAY = 0.9
var preparing_dash := false
var dash_count = 0.0

var open := false
var warming_up := false
var locked := false
var stop := false


var direction = Vector2.ZERO
var dash_start_position = Vector2.ZERO
var dash_target = Vector2.ZERO

enum FireState {}
