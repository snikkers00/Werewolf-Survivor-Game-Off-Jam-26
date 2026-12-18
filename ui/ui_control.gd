extends Control

@onready var world_handler : Node3D = %WorldHandler

@onready var world_timer : Timer = %Day_NightTimer
@onready var world_progress: ProgressBar = %WorldProgress
@onready var day_night_label : Label = %Day_NightLabel

var debug_panel: PanelContainer
var debug_day_slider: HSlider
var debug_day_label: Label

func _ready():
	world_progress.max_value = world_timer.wait_time
	_on_phase_changed(false)
	Resources.wood_label = %WoodLabel
	Resources.stone_label = %StoneLabel
	Resources.update_resource_ui()
	world_progress.max_value = int(world_timer.wait_time)
	EventsBus.phase_changed.connect(_on_phase_changed)
	if OS.is_debug_build():
		_create_debug_menu()
	

func _process(_delta):
	world_progress.max_value = int(world_timer.wait_time)
	world_progress.value = int(world_timer.time_left)

func _on_phase_changed(is_night: bool) -> void:
	if is_night:
		day_night_label.text = "Night:" + str(RunStats.days_lasted + 1)
	else:
		day_night_label.text = "Day:" + str(RunStats.days_lasted + 1)

func _unhandled_input(event: InputEvent) -> void:
	if debug_panel and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		_toggle_debug_menu()
		get_viewport().set_input_as_handled()

func _toggle_debug_menu() -> void:
	debug_panel.visible = not debug_panel.visible
	if debug_panel.visible:
		debug_day_slider.value = clampi(RunStats.days_lasted + 1, 1, 10)

func _create_debug_menu() -> void:
	var toggle := Button.new()
	toggle.text = "Debug (F3)"
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.position = Vector2(20, 90)
	toggle.pressed.connect(_toggle_debug_menu)
	add_child(toggle)

	debug_panel = PanelContainer.new()
	debug_panel.position = Vector2(20, 125)
	debug_panel.custom_minimum_size = Vector2(220, 0)
	debug_panel.hide()
	add_child(debug_panel)

	var contents := VBoxContainer.new()
	debug_panel.add_child(contents)
	debug_day_label = Label.new()
	contents.add_child(debug_day_label)
	debug_day_slider = HSlider.new()
	debug_day_slider.min_value = 1
	debug_day_slider.max_value = 10
	debug_day_slider.step = 1
	debug_day_slider.value = 1
	debug_day_slider.value_changed.connect(_on_debug_day_changed)
	contents.add_child(debug_day_slider)
	_on_debug_day_changed(debug_day_slider.value)

	var apply := Button.new()
	apply.text = "Set day and return to spawn"
	apply.pressed.connect(func(): world_handler.call("debug_set_day", int(debug_day_slider.value)))
	contents.add_child(apply)

func _on_debug_day_changed(value: float) -> void:
	debug_day_label.text = "Select day: %d" % int(value)
