extends Area3D

@onready var parent_node: Node3D = get_parent()

@export var exp_value: int = 10
@export var pickup_wait_duration: float = 2.0

@onready var activation_visual: MeshInstance3D = %ActivationVisual
@onready var pickup_timer: Timer = %PickupTimer
@onready var sfx_player : AudioStreamPlayer3D = %SFXPlayer
@onready var anim_player : AnimationPlayer = %AnimationPlayer

var loaded_sfx_stream : AudioStreamRandomizer
var player_picking_up : Node3D
var progress: float 

func _ready() -> void:
	EventsBus.phase_changed.connect(become_invalid)
	pickup_timer.wait_time = pickup_wait_duration
	_apply_open_progress(0.0)

func _process(_delta: float) -> void:
	if pickup_timer.is_stopped():
		return
	var t: float = 1.0 - (pickup_timer.time_left / pickup_timer.wait_time)
	_apply_open_progress(t)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		player_picking_up = body
		if pickup_timer.is_stopped():
			pickup_timer.start()
		pickup_timer.paused = false


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		pickup_timer.paused = true
		player_picking_up = null

func become_invalid(_is_night: bool = false) -> void:
	parent_node.remove_from_group("Point_to")
	pickup_timer.stop()
	monitoring = false
	activation_visual.visible = false
	var fade = create_tween()
	fade.tween_property(parent_node, "scale", Vector3.ZERO, 1.0)
	fade.tween_callback(parent_node.queue_free)

func _on_pickup_timer_timeout() -> void:
	if player_picking_up != null:
		AudioManager.play_sound("chest_collect")
		_apply_open_progress(1.0)
		player_picking_up.gain_exp(exp_value)
		become_invalid()

func _apply_open_progress(t: float) -> void:
	if anim_player == null:
		return
	var anim: Animation = anim_player.get_animation("open")
	anim_player.assigned_animation = "open"
	anim_player.seek(t * anim.length, true)
