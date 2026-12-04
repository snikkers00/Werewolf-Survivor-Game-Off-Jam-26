extends Node3D

@onready var enemy_spawn_timer : Timer = %EnemySpawnTimer
@export var enemy_types : Array [PackedScene] 
@export var spawn_distance = 10
@export var boss_scene : PackedScene
@export var spawn_wait_decay : float = 0.85
@export var min_spawn_wait_time : float = 0.25
@export var hp_scale_per_night : float = 0.25
@export var boss_night_spawn_wait_multiplier : float = 2.0

var _last_scaled_night : int = 0
var _normal_spawn_wait_time : float

func _ready():
	_normal_spawn_wait_time = enemy_spawn_timer.wait_time
	EventsBus.phase_changed.connect(toggle_spawns)
	enemy_spawn_timer.timeout.connect(spawn_enemy)


func toggle_spawns(is_night):
	if is_night == false:
		enemy_spawn_timer.paused = true
		for c in get_tree().get_nodes_in_group("Enemy"):
			c.queue_free()
	elif is_night == true:
		if RunStats.days_lasted > _last_scaled_night:
			_normal_spawn_wait_time = max(_normal_spawn_wait_time * spawn_wait_decay, min_spawn_wait_time)
			_last_scaled_night = RunStats.days_lasted
		var is_boss_night : bool = RunStats.days_lasted == 5
		enemy_spawn_timer.wait_time = _normal_spawn_wait_time * boss_night_spawn_wait_multiplier if is_boss_night else _normal_spawn_wait_time
		enemy_spawn_timer.paused = false
		enemy_spawn_timer.start()
		if is_boss_night:
			spawn_boss(boss_scene)

func spawn_enemy():
	var player_postion : Vector3 = get_tree().get_first_node_in_group("Player").global_position
	var spawn_angle = randf_range(0, TAU)
	var x_offset = cos(spawn_angle) * spawn_distance
	var y_offset = sin(spawn_angle) * spawn_distance
	var spawn_pos : Vector3 = Vector3((player_postion.x + x_offset) , 0 , (player_postion.z + y_offset) )
	var enemy_picked = enemy_types.pick_random()
	var enemy_to_spawn = enemy_picked.instantiate()
	_scale_enemy_health(enemy_to_spawn)
	add_child(enemy_to_spawn)
	enemy_to_spawn.global_position = spawn_pos


func spawn_boss(passed_boss_scene : PackedScene):
	var boss_spawn_marker : Marker3D = %BossSpawnMarker
	var boss_to_spawn : Node3D = passed_boss_scene.instantiate()
	_scale_enemy_health(boss_to_spawn)
	add_child(boss_to_spawn)
	boss_to_spawn.global_position = boss_spawn_marker.global_position


func _scale_enemy_health(enemy : Node) -> void:
	var health_comp := enemy.get_node_or_null("EnemyBody/Health") as Health
	if health_comp == null:
		health_comp = enemy.get_node_or_null("Health") as Health
	if health_comp == null:
		return
	var base_hp : int = maxi(health_comp.max_health, health_comp.health)
	var scaled_hp : int = maxi(1, roundi(base_hp * (1.0 + RunStats.days_lasted * hp_scale_per_night)))
	health_comp.max_health = scaled_hp
	health_comp.health = scaled_hp
