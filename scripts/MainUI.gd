

extends Control

@export var gameplay_scene: PackedScene

var level_container: VBoxContainer
var status_label: Label
var loading_label: Label


func _ready() -> void:
	create_interface()

	LevelManager.level_load_failed.connect(_on_level_load_failed)

	await load_available_levels()


func create_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#151a2e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var main_container := VBoxContainer.new()
	main_container.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	main_container.add_theme_constant_override("separation", 15)
	main_container.offset_left = 30
	main_container.offset_right = -30
	main_container.offset_top = 30
	main_container.offset_bottom = -30
	add_child(main_container)

	var title := Label.new()
	title.text = "BUBBLE SHOOTER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	main_container.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "SELECT YOUR LEVEL"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	main_container.add_child(subtitle)

	status_label = Label.new()
	status_label.text = "Connecting to server..."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_container.add_child(status_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_container.add_child(scroll)

	level_container = VBoxContainer.new()
	level_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_container.add_theme_constant_override("separation", 10)
	scroll.add_child(level_container)


func load_available_levels() -> void:
	status_label.text = "Loading levels..."

	var success: bool = await LevelManager.fetch_levels()

	if not success:
		status_label.text = "Unable to load levels. Please try again."
		return

	display_levels()


func display_levels() -> void:
	for child in level_container.get_children():
		child.queue_free()

	if LevelManager.levels.is_empty():
		status_label.text = "No levels available."
		return

	status_label.text = "Choose a level"

	for level in LevelManager.levels:
		if not level is Dictionary:
			continue

		var level_id := int(level.get("id", 0))
		var level_title := str(
			level.get("title", "Level " + str(level_id))
		)

		var unlocked := LevelManager.is_level_unlocked(level)

		var level_button := Button.new()

		if unlocked:
			level_button.text = level_title
			level_button.disabled = false
		else:
			level_button.text = level_title + " - LOCKED"
			level_button.disabled = true

		level_button.custom_minimum_size = Vector2(0, 55)
		level_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		level_button.pressed.connect(
			_on_level_selected.bind(level_id)
		)

		level_container.add_child(level_button)


func _on_level_selected(level_id: int) -> void:
	status_label.text = "Loading level " + str(level_id) + "..."

	var success: bool = await LevelManager.fetch_level(level_id)

	if not success:
		return

	open_gameplay()


func open_gameplay() -> void:
	if gameplay_scene == null:
		status_label.text = "Gameplay scene is not assigned."
		return

	var gameplay = gameplay_scene.instantiate()

	get_tree().root.add_child(gameplay)

	if gameplay.has_method("load_level_data"):
		gameplay.call(
			"load_level_data",
			LevelManager.get_level_configuration()
		)

	queue_free()


func _on_level_load_failed(message: String) -> void:
	status_label.text = message
