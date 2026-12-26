extends Control

@onready var world_progress: ProgressBar = %WorldProgress
@onready var day_night_label : Label = %Day_NightLabel
@onready var death_flash : ColorRect = %DeathFlash


var debug_panel: PanelContainer
var debug_day_slider: HSlider
var debug_day_label: Label
var lives_tween: Tween
var death_flash_tween: Tween

func _ready():
	_on_phase_changed(false)
	Resources.resources_changed.connect(_on_resources_changed)
	_on_resources_changed(Resources.current_wood, Resources.current_stone)
	EventsBus.phase_changed.connect(_on_phase_changed)
	if OS.is_debug_build():
		_create_debug_menu()
	EventsBus.player_health_changed.connect(_on_player_health_changed)
	EventsBus.player_exp_changed.connect(_on_player_exp_changed)
	EventsBus.player_lives_changed.connect(_on_player_lives_changed)
	EventsBus.player_attack_icons_changed.connect(_on_player_attack_icons_changed)
	EventsBus.world_time_changed.connect(_on_world_time_changed)
	%DayResources.show()
	%NightSkills.hide()


func _on_phase_changed(is_night: bool) -> void:
	if is_night:
		day_night_label.text = "Night:" + str(RunStats.days_lasted + 1)
		%DayResources.hide()
		%NightSkills.show()
	else:
		day_night_label.text = "Day:" + str(RunStats.days_lasted + 1)
		%DayResources.show()
		%NightSkills.hide()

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
	apply.pressed.connect(func(): EventsBus.request_debug_menu.emit(int(debug_day_slider.value)))
	contents.add_child(apply)

func _on_debug_day_changed(value: float) -> void:
	debug_day_label.text = "Select day: %d" % int(value)

func _on_player_attack_icons_changed(icons: Array[Texture2D]) -> void:
	var boxes := $NightSkills/BoxContainer.get_children()
	for i in range(boxes.size()):
		var texture_box: TextureRect = boxes[i].get_node("TextureRect")
		texture_box.texture = icons[i] if i < icons.size() else null

func _on_resources_changed(wood: int, stone: int) -> void:
	%WoodLabel.text = ": " + str(wood)
	%StoneLabel.text = ": " + str(stone)

func _on_player_health_changed(current: int, maximum: int, lives: int) -> void:
	%PlayerHealthBar.max_value = maximum
	%PlayerHealthBar.value = current
	%HealthLabel.text = str(current) + "/" + str(maximum)
	%LivesLabel.text = "Lives Remaining: " + str(lives)

func _on_player_exp_changed(current: int, maximum: int, level: int) -> void:
	%ExpBar.max_value = maximum
	%ExpBar.value = current
	%LevelLabel.text = "Level: " + str(level)

func pulse_lives_ui() -> void:
	if lives_tween:
		lives_tween.kill()
	%LivesLabel.pivot_offset = %LivesLabel.size * 0.5
	%LivesLabel.scale = Vector2.ONE
	lives_tween = create_tween()
	lives_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	lives_tween.tween_property(%LivesLabel, "scale", Vector2(1.4, 1.4), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lives_tween.tween_property(%LivesLabel, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

func _on_player_lives_changed(lives: int, died: bool) -> void:
	%LivesLabel.text = "Lives Remaining: " + str(lives)
	if died:
		pulse_lives_ui()
		flash_death()

func flash_death() -> void:
	if death_flash_tween:
		death_flash_tween.kill()
	death_flash.modulate.a = 1.0
	death_flash_tween = create_tween()
	death_flash_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	death_flash_tween.tween_property(death_flash, "modulate:a", 0.0, 0.5)

func _on_world_time_changed(normalized_time: float) -> void:
	world_progress.value = normalized_time
