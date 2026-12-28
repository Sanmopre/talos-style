extends Control
## The style in Godot, laid out like demo/index.html. `-- --shot=<file.png>` takes a picture and ends, `--settings` opens the dialog,
## `--plain` leaves out the blur.


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var arguments := OS.get_cmdline_user_args()
	var chart := TextureRect.new()
	chart.texture = preload("chart.jpg")
	chart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	chart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(chart)
	chart.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bar()
	_list()
	_events()
	_panel()
	if "--plain" in arguments:
		for glass in find_children("*", "TalosGlass", true, false):
			glass.plain = true
	if "--settings" in arguments:
		_settings()
	for argument in arguments:
		if argument.begins_with("--shot="):
			for i in 5:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(argument.trim_prefix("--shot="))
			get_tree().quit()


func _bar() -> void:
	var bar := TalosGlass.new()
	bar.theme_type_variation = &"TalosBar"
	bar.radius = 25
	_place(bar, PRESET_TOP_WIDE, Vector4(14, 14, -14, 64))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)
	var title := Label.new()
	title.text = "EXAMPLE"
	title.label_settings = preload("res://addons/talos_style/title.tres")
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(title)
	var segments := PanelContainer.new()
	segments.theme_type_variation = &"TalosSegments"
	row.add_child(segments)
	var views := HBoxContainer.new()
	views.add_theme_constant_override("separation", 2)
	segments.add_child(views)
	var one := ButtonGroup.new()
	for text in ["Map", "Around", "Behind"]:
		var view := _button(views, text, &"TalosSegment")
		view.toggle_mode = true
		view.button_group = one
		view.button_pressed = text == "Map"
	var record := _button(row, "Record")
	record.toggle_mode = true
	record.button_pressed = true
	_button(row, "Settings").pressed.connect(_settings)


func _list() -> void:
	var box := _glass_box(PRESET_TOP_LEFT, Vector4(14, 78, 264, 0), "Aircraft", "All", &"TalosQuiet")
	box.add_theme_constant_override("separation", 2)
	for each in [["lince1", "12 400 ft", TalosTokens.BLUE], ["lince2", "12 380 ft", TalosTokens.BLUE], ["zorro1", "21 000 ft", TalosTokens.RED],
			["cargo", "8 200 ft", TalosTokens.NEUTRAL]]:
		var row := _button(box, each[0], &"TalosRow")
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.toggle_mode = true
		row.button_pressed = each[0] == "lince1"
		var team := ColorRect.new()
		team.color = each[2]
		row.add_child(team)
		team.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE)
		team.offset_left = 3
		team.offset_right = 6
		team.offset_top = 7
		team.offset_bottom = -7
		var height := _label(row, each[1], &"TalosSoft")
		height.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		height.offset_right = -10
		height.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		height.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _events() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	_place(box, PRESET_TOP_LEFT, Vector4(294, 92, 594, 0))
	_label(box, "lince2 joined up", &"TalosEvent")
	_label(box, "zorro1 is low on fuel", &"TalosEventNotice")
	_label(box, "Engine fire on cargo", &"TalosEventAlarm")


func _panel() -> void:
	var box := _glass_box(PRESET_TOP_RIGHT, Vector4(-354, 78, -14, 0), "lince1", "Orders", &"")
	box.add_theme_constant_override("separation", 10)
	var troubles := HFlowContainer.new()
	box.add_child(troubles)
	_label(troubles, "Fuel leak", &"TalosTrouble")
	_label(troubles, "Flaps stuck", &"TalosTrouble")
	var numbers := GridContainer.new()
	numbers.columns = 2
	numbers.add_theme_constant_override("v_separation", 1)
	box.add_child(numbers)
	for each in [["Speed", "420 kt"], ["Altitude", "12 400 ft"], ["Heading", "274°"], ["Fuel", "63 %"]]:
		_label(numbers, each[0], &"TalosSoft")
		var value := _label(numbers, each[1], &"TalosValue")
		value.size_flags_horizontal = SIZE_EXPAND_FILL
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var fuel := ProgressBar.new()
	fuel.value = 63
	fuel.show_percentage = false
	fuel.custom_minimum_size.y = 6
	box.add_child(fuel)
	var fields := HBoxContainer.new()
	box.add_child(fields)
	var shape := OptionButton.new()
	shape.add_item("Fingertip")
	shape.add_item("Echelon")
	shape.size_flags_horizontal = SIZE_EXPAND_FILL
	fields.add_child(shape)
	var altitude := SpinBox.new()
	altitude.max_value = 60000
	altitude.value = 12400
	altitude.size_flags_horizontal = SIZE_EXPAND_FILL
	fields.add_child(altitude)
	var distance := HSlider.new()
	distance.value = 40
	box.add_child(distance)
	for text in ["Lights", "Smoke"]:
		var on := CheckButton.new()
		on.text = text
		on.button_pressed = text == "Lights"
		box.add_child(on)
	var row := HBoxContainer.new()
	box.add_child(row)
	_button(row, "Join up", &"TalosSend")
	_button(row, "Turn")
	_button(row, "Clear", &"TalosQuiet")
	_button(row, "Fire").disabled = true
	_label(box, "Notes are small and softer than the text.", &"TalosNote")


func _settings() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.016, 0.039, 0.071, 0.3)
	add_child(veil)
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dialog := TalosGlass.new()
	dialog.radius = TalosTokens.ROUND_DIALOG
	dialog.over_panels = true
	dialog.custom_minimum_size.x = 340
	veil.add_child(dialog)
	dialog.set_anchors_and_offsets_preset(PRESET_CENTER)
	dialog.grow_horizontal = GROW_DIRECTION_BOTH
	dialog.grow_vertical = GROW_DIRECTION_BOTH
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	dialog.add_child(box)
	_label(box, "Settings", &"TalosTitle")
	var called := LineEdit.new()
	called.text = "lince1"
	box.add_child(called)
	var keep := CheckButton.new()
	keep.text = "Remember them"
	keep.button_pressed = true
	box.add_child(keep)
	_label(box, "A dialog has one amber button: what it is for.", &"TalosNote")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	_button(row, "Cancel", &"TalosQuiet").pressed.connect(veil.queue_free)
	_button(row, "Save", &"TalosPrimary").pressed.connect(veil.queue_free)


## A panel of glass with a title and a button, and the box for the rest.
func _glass_box(preset: LayoutPreset, edges: Vector4, title: String, button: String, kind: StringName) -> VBoxContainer:
	var glass := TalosGlass.new()
	_place(glass, preset, edges)
	var box := VBoxContainer.new()
	glass.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	_label(head, title, &"TalosHeading").size_flags_horizontal = SIZE_EXPAND_FILL
	_button(head, button, kind)
	return box


func _place(what: Control, preset: LayoutPreset, edges: Vector4) -> void:
	add_child(what)
	what.set_anchors_preset(preset)
	what.offset_left = edges.x
	what.offset_top = edges.y
	what.offset_right = edges.z
	what.offset_bottom = edges.w


func _button(parent: Control, text: String, kind := &"") -> Button:
	var made := Button.new()
	made.text = text
	made.theme_type_variation = kind
	parent.add_child(made)
	return made


func _label(parent: Control, text: String, kind: StringName) -> Label:
	var made := Label.new()
	made.text = text
	made.theme_type_variation = kind
	parent.add_child(made)
	return made
