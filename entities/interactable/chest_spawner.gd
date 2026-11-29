extends Node3D

@export var chest_scene: PackedScene
@export var min_spawn_distance: float = 10.0
@export var max_spawn_distance: float = 20.0
@export var world_bound: float = 40.0


func _ready() -> void:
	EventsBus.phase_changed.connect(spawn_chest)


func spawn_chest(is_night : bool) -> void:
	if is_night == false:
		return
	if chest_scene == null:
		push_warning("ChestSpawner: chest_scene is not assigned.")
		return

	var player := get_tree().get_first_node_in_group("Player") as Node3D
	if player == null:
		push_warning("ChestSpawner: No node found in group 'Player'.")
		return

	var player_position: Vector3 = player.global_position
	var spawn_angle: float = randf_range(0.0, TAU)
	var min_dist: float = maxf(0.0, minf(min_spawn_distance, max_spawn_distance))
	var max_dist: float = maxf(0.0, maxf(min_spawn_distance, max_spawn_distance))
	var spawn_distance: float = randf_range(min_dist, max_dist)

	var x_offset: float = cos(spawn_angle) * spawn_distance
	var z_offset: float = sin(spawn_angle) * spawn_distance

	var spawn_pos := Vector3(
		clampf(player_position.x + x_offset, -world_bound, world_bound),
		0.0,
		clampf(player_position.z + z_offset, -world_bound, world_bound)
	)

	var chest_to_spawn := chest_scene.instantiate() as Node3D
	if chest_to_spawn == null:
		push_warning("ChestSpawner: chest_scene root must inherit Node3D.")
		return

	add_child(chest_to_spawn)
	chest_to_spawn.global_position = spawn_pos
