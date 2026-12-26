extends Node3D

@onready var active_attacks : Array[Node] = get_children()

# Called when the node enters the scene tree for the first time.
func _ready():
	EventsBus.phase_changed.connect(toggle_attacks)
	call_deferred("_emit_attack_icons")

func _emit_attack_icons() -> void:
	var icons: Array[Texture2D] = []
	for attack in active_attacks:
		if attack is Attack:
			icons.append(attack.get_icon())
	EventsBus.player_attack_icons_changed.emit(icons)

func toggle_attacks(is_night):
	if is_night == true:
		var timers : Array[Node] = get_tree().get_nodes_in_group("Timer")
		for t in timers:
			t.start()
	elif is_night == false:
		var timers : Array[Node] = get_tree().get_nodes_in_group("Timer")
		for t in timers:
			t.stop()

func get_attacks() -> Array[Node]:
	return active_attacks