extends UpgradableStructure

var crafting_unlocked: bool = false

func _ready() -> void:
	super._ready()
	activation_area.visible = false
	unavailable = true
	crafting_unlocked = false
	EventsBus.phase_changed.connect(_on_crafting_phase_changed)
	if RunStats.days_lasted >= 2:
		crafting_unlocked = true
		unavailable = false
		if structure_model:
			structure_model.visible = true
	update_structure_label()


func _on_crafting_phase_changed(is_night: bool) -> void:
	if (is_night and RunStats.days_lasted >= 2) or RunStats.days_lasted >= 3:
		crafting_unlocked = true
		unavailable = false
		if structure_model:
			structure_model.visible = true
		activation_area.visible = true
		update_structure_label()


func update_structure_label() -> void:
	if crafting_unlocked:
		structure_interact_label.text = structure_name + "\nPress Interact to Craft"
	else:
		structure_interact_label.text = structure_name + "\nLocked - Unlocked Night 3"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and structure_interact_label.visible:
		get_viewport().set_input_as_handled()
		if crafting_unlocked:
			open_crafting_ui()


func open_crafting_ui() -> void:
	var crafting_ui = get_tree().get_first_node_in_group("CraftingUI")
	if crafting_ui:
		crafting_ui.open()
