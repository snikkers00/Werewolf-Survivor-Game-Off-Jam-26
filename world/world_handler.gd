extends Node3D

@onready var day_light: DirectionalLight3D = %DayLight
@onready var night_light: DirectionalLight3D = %NightLight
@onready var day_night_timer: Timer = %Day_NightTimer
@onready var animator: AnimationPlayer = %NightCycleAnimationPlayer
var is_night: bool = false

@onready var intro_arrow_tree: Sprite3D = %introarrowtree
@onready var intro_arrow_rock: Sprite3D = %introarrowrock
@onready var intro_label: Label3D = %IntroLabel


@export var day_length: float = 30.0
@export var night_length: float = 30.0

var normalized_timer: float
var debug_day_selected: bool = false

func _ready() -> void:
	EventsBus.reset_to_day.connect(reset_to_day)
	EventsBus.request_debug_menu.connect(debug_set_day)
	day_night_timer.start(day_length)
	print("timer set to " + str(day_night_timer.wait_time))
	animator.play("sunandmoonrotation")
	animator.speed_scale = 0.0

	intro_arrow_tree.visible = true
	intro_arrow_rock.visible = true
	create_tween().tween_property(intro_arrow_tree, "visible", false, 10)
	create_tween().tween_property(intro_arrow_rock, "visible", false, 10)
	intro_label.visible = true
	create_tween().tween_property(intro_label, "modulate", Color.TRANSPARENT, 10)
	create_tween().tween_property(intro_label, "outline_modulate", Color.TRANSPARENT, 10)
	get_tree().create_timer(10).timeout.connect(intro_label.hide)

	if is_night:
		set_night_lights()
	else:
		set_day_lights()

func _process(delta: float) -> void:
	normalized_timer = clampf((day_night_timer.get_time_left() / day_night_timer.wait_time), 0.0, 1.0)
	animator.seek((1.0 - normalized_timer) * animator.current_animation_length, true)
	EventsBus.world_time_changed.emit(normalized_timer)
	

func _on_timer_timeout():
	if is_night:
		RunStats.days_lasted += 1
		if RunStats.days_lasted > 6 and not debug_day_selected:
			EventsBus.game_fail.emit()
			return
	_set_phase(not is_night)

func _set_phase(night: bool) -> void:
	is_night = night
	day_night_timer.start(night_length if is_night else day_length)
	if is_night:
		set_night_lights()
	else:
		set_day_lights()
	EventsBus.phase_changed.emit(is_night)
	print("timer set to " + str(day_night_timer.wait_time))

func reset_to_day(_player_died: bool) -> void:
	_set_phase(false)

func debug_set_day(day: int) -> void:
	if not OS.is_debug_build() or day < 1 or day > 10:
		push_error("Invalid debug day or debug mode unavailable: %d" % day)
		return
	var player := get_tree().get_first_node_in_group("Player")
	if player == null or not player.has_method("teleport_to_spawn"):
		push_error("Cannot set debug day: player spawn is unavailable.")
		return
	debug_day_selected = true
	RunStats.days_lasted = day - 1
	player.call("teleport_to_spawn")
	_set_phase(false)


func set_day_lights() -> void:
	create_tween().tween_property(day_light, "light_energy", 0.2, 1.5)
	create_tween().tween_property(night_light, "light_energy", 0, 1.5)

func set_night_lights() -> void:
	create_tween().tween_property(day_light, "light_energy", 0, 1.5)
	create_tween().tween_property(night_light, "light_energy", 0.1, 1.5)
