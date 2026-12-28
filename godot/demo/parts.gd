extends Control
## Every control of Godot in the style, over a bright 3D view. `-- --shot=<file.png>` takes a picture and ends.


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_view()
	var row := HBoxContainer.new()
	add_child(row)
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 24)
	row.add_theme_constant_override("separation", TalosTokens.GAP)
	_buttons(_glass(row, "Buttons"))
	_fields(_glass(row, "Fields"))
	_lists(_glass(row, "Lists"))
	var menu := PopupMenu.new()
	for text in ["Look at it", "Follow it"]:
		menu.add_item(text)
	menu.add_check_item("Trail")
	menu.set_item_checked(2, true)
	menu.add_separator()
	menu.add_item("Remove")
	menu.set_item_disabled(4, true)
	add_child(menu)
	menu.popup(Rect2i(40, 580, 200, 0))
	var dialog := ConfirmationDialog.new()
	dialog.title = "Remove lince1?"
	dialog.dialog_text = "It cannot be brought back."
	add_child(dialog)
	dialog.popup(Rect2i(860, 590, 340, 130))
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shot="):
			for i in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(argument.trim_prefix("--shot="))
			get_tree().quit()


func _view() -> void:
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2, 9)
	add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	add_child(sun)
	for i in 14:
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color.from_hsv(i / 14.0, 0.7, 0.9)
		ball.material_override = paint
		ball.position = Vector3(i * 1.1 - 7.2, sin(i * 1.7) * 2.2 + 2, 0)
		add_child(ball)


func _glass(parent: Control, title: String) -> VBoxContainer:
	var glass := TalosGlass.new()
	glass.size_flags_horizontal = SIZE_EXPAND_FILL
	glass.size_flags_vertical = SIZE_SHRINK_BEGIN
	parent.add_child(glass)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	glass.add_child(box)
	var label := Label.new()
	label.text = title
	label.theme_type_variation = &"TalosTitle"
	box.add_child(label)
	return box


func _buttons(box: VBoxContainer) -> void:
	for each in [["Turn", ""], ["Save", "TalosPrimary"], ["Join up", "TalosSend"], ["Cancel", "TalosQuiet"]]:
		var row := HBoxContainer.new()
		box.add_child(row)
		for state in ["", "disabled"]:
			var button := Button.new()
			button.text = each[0]
			button.theme_type_variation = each[1]
			button.disabled = state == "disabled"
			row.add_child(button)
		var name := Label.new()
		name.text = each[1] if each[1] else "Button"
		name.theme_type_variation = &"TalosReading"
		name.size_flags_horizontal = SIZE_EXPAND_FILL
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(name)
	var focused := Button.new()
	focused.text = "In focus"
	box.add_child(focused)
	focused.grab_focus.call_deferred()
	var one := ButtonGroup.new()
	for i in 2:
		var choice := CheckBox.new()
		choice.text = ["Clockwise", "Anticlockwise"][i]
		choice.button_group = one
		choice.button_pressed = i == 0
		box.add_child(choice)
	var box_too := CheckBox.new()
	box_too.text = "Remember it"
	box_too.button_pressed = true
	box.add_child(box_too)
	var link := LinkButton.new()
	link.text = "A link"
	link.size_flags_horizontal = SIZE_SHRINK_BEGIN
	box.add_child(link)
	for each in [["There is no such folder.", "TalosProblem"], ["Engine fire", "TalosTrouble"], ["zorro1 is low on fuel", "TalosEventNotice"]]:
		var label := Label.new()
		label.text = each[0]
		label.theme_type_variation = each[1]
		label.size_flags_horizontal = SIZE_SHRINK_BEGIN
		box.add_child(label)


func _fields(box: VBoxContainer) -> void:
	var text := LineEdit.new()
	text.placeholder_text = "Such as: lince1"
	box.add_child(text)
	var choice := OptionButton.new()
	choice.add_item("Fingertip")
	box.add_child(choice)
	var number := SpinBox.new()
	number.value = 42
	number.suffix = "kt"
	box.add_child(number)
	var on := CheckButton.new()
	on.text = "Lights"
	on.button_pressed = true
	box.add_child(on)
	var slider := HSlider.new()
	slider.value = 60
	box.add_child(slider)
	var bar := ProgressBar.new()
	bar.value = 63
	box.add_child(bar)
	box.add_child(HSeparator.new())
	var lines := TextEdit.new()
	lines.text = "startCameras: true\nstartSensors: true"
	lines.custom_minimum_size.y = 90
	box.add_child(lines)


func _lists(box: VBoxContainer) -> void:
	var tabs := TabContainer.new()
	tabs.custom_minimum_size.y = 420
	box.add_child(tabs)
	var tree := Tree.new()
	tree.name = "Systems"
	tree.columns = 2
	tree.column_titles_visible = true
	tree.set_column_title(0, "System")
	tree.set_column_title(1, "State")
	tree.hide_root = true
	tabs.add_child(tree)
	var root := tree.create_item()
	for group in [["Engine", ["Pump", "Igniter"]], ["Fuel", ["Left tank", "Right tank"]]]:
		var item := tree.create_item(root)
		item.set_text(0, group[0])
		item.set_text(1, "Good")
		for part in group[1]:
			var child := tree.create_item(item)
			child.set_text(0, part)
			child.set_text(1, "63 %")
			if part == "Pump":
				child.select(0)
	for name in ["Aircraft", "Radio"]:
		var list := ItemList.new()
		list.name = name
		list.add_item("lince1")
		tabs.add_child(list)
