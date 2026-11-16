
extends PointLight2D

@onready var stats = %Stats

@onready var m1    = %M1
@onready var m2    = %M2
@onready var shift = %Shift
@onready var r     = %R
@onready var q     = %Q

var m1updating    : bool = false
var m2updating    : bool = false
var shiftupdating : bool = false
var rupdating     : bool = false
var qupdating     : bool = false


func _ready() -> void:
	stats.M2_charges_changed.connect(_on_M2_charges_changed)
	stats.stamina_changed.connect(_on_shift_charges_changed)
	stats.R_charges_changed.connect(_on_R_charges_changed)
	stats.M_charges_changed.connect(_on_Q_charges_changed)

	m2.max_value = stats.M2_charges_max * stats.M2_cooldown
	m2.value = stats.M2_charges * stats.M2_cooldown

	shift.max_value = stats.stamina_max * stats.shift_cooldown
	shift.value = stats.stamina * stats.shift_cooldown

	r.max_value = stats.r_charges_max * stats.R_cooldown
	r.value = stats.R_charges * stats.R_cooldown

	q.max_value = stats.M_charges_max * stats.M_cooldown
	q.value = stats.M_charges * stats.M_cooldown


# -------------------------------- M2 -------------------------------- #

func update_m2() -> void:
	var cooldown_duration = stats.M2_cooldown
	var charges_available = stats.M2_charges
	var cooldown_remaining = stats.M2_cooldown_timer.time_left

	var available_progress = charges_available * cooldown_duration
	var recharge_progress = cooldown_duration - cooldown_remaining

	var total_progress = available_progress + recharge_progress

	m2.value = clampf(total_progress, 0.0, m2.max_value)

	if m2.value >= m2.max_value:
		m2updating = false


func _on_M2_charges_changed(_amount: int, _total: int) -> void:
	m2updating = true


# -------------------------------- SHIFT -------------------------------- #

func update_shift() -> void:
	var cooldown_duration = stats.shift_cooldown
	var charges_available = stats.stamina
	var cooldown_remaining = stats.shift_cooldown_timer.time_left

	var available_progress = charges_available * cooldown_duration
	var recharge_progress = cooldown_duration - cooldown_remaining

	var total_progress = available_progress + recharge_progress

	shift.value = clampf(total_progress, 0.0, shift.max_value)

	if shift.value >= shift.max_value:
		shiftupdating = false


func _on_shift_charges_changed(_amount: int, _total: int) -> void:
	shiftupdating = true


# -------------------------------- R -------------------------------- #

func update_R() -> void:
	var cooldown_duration = stats.R_cooldown
	var charges_available = stats.R_charges
	var cooldown_remaining = stats.R_cooldown_timer.time_left

	var available_progress = charges_available * cooldown_duration
	var recharge_progress = cooldown_duration - cooldown_remaining

	var total_progress = available_progress + recharge_progress

	r.value = clampf(total_progress, 0.0, r.max_value)

	if r.value >= r.max_value:
		rupdating = false


func _on_R_charges_changed(_amount: int, _total: int) -> void:
	rupdating = true


# -------------------------------- Q -------------------------------- #

func update_Q() -> void:
	var cooldown_duration = stats.M_cooldown
	var charges_available = stats.M_charges
	var cooldown_remaining = stats.M_cooldown_timer.time_left

	var available_progress = charges_available * cooldown_duration
	var recharge_progress = cooldown_duration - cooldown_remaining

	var total_progress = available_progress + recharge_progress

	q.value = clampf(total_progress, 0.0, q.max_value)

	if q.value >= q.max_value:
		qupdating = false


func _on_Q_charges_changed(_amount: int, _total: int) -> void:
	qupdating = true


# -------------------------------- UPDATE  -------------------------------- #

func _physics_process(_delta: float) -> void:
	if m2updating:
		update_m2()

	if shiftupdating:
		update_shift()

	if rupdating:
		update_R()

	if qupdating:
		update_Q()
	
	if stats.decay == true:
		visible = false
