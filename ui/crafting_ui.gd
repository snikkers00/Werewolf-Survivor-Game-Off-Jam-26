extends CanvasLayer

@onready var panel: PanelContainer = %CraftingPanel

func _ready() -> void:
	panel.visible = false
	add_to_group("CraftingUI")


func open() -> void:
	panel.visible = true
	get_tree().paused = true


func close() -> void:
	panel.visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func _on_close_button_pressed() -> void:
	AudioManager.play_sound("click")
	close()
