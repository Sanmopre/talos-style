extends SceneTree
## Writes addons/talos_style/theme.tres and title.tres from tokens.gd. Run by godot/build.sh.

const T := preload("res://addons/talos_style/tokens.gd")
const HOME := "res://addons/talos_style/"

var theme := Theme.new()
var ids := 0


func _init() -> void:
	var text := font(T.WEIGHT_TEXT)
	var strong := font(T.WEIGHT_CONTROL)
	var bold := font(T.WEIGHT_TITLE)
	theme.default_font = text
	theme.default_font_size = T.TEXT
	var tall := (T.CONTROL - text.get_height(T.TEXT)) / 2.0 # what is left above and below the text of a control
	var none := empty(0, 0)

	# ---- Buttons ----
	var normal := pill(T.WELL, 14, tall)
	var over := pill(T.OVER, 14, tall)
	var on := glowing(pill(T.AMBER, 14, tall), T.AMBER, 0.28)
	var off := pill(faded(T.WELL), 14, tall)
	var focus := focus_ring(99)
	buttons("Button", normal, over, on, off, focus, T.INK, T.ON_AMBER)
	theme.set_font("font", "Button", strong)
	theme.set_constant("h_separation", "Button", 6)

	variation("TalosPrimary", "Button")
	buttons("TalosPrimary", glowing(pill(T.AMBER, 14, tall), T.AMBER, 0.2), glowing(pill(T.AMBER_OVER, 14, tall), T.AMBER, 0.2),
			glowing(pill(T.AMBER_OVER, 14, tall), T.AMBER, 0.28), pill(faded(T.AMBER), 14, tall), focus, T.ON_AMBER, T.ON_AMBER)
	variation("TalosSend", "Button")
	buttons("TalosSend", outlined(pill(Color(T.AMBER, 0.2), 14, tall), Color(T.AMBER, 0.7)), over, on, off, focus, T.INK, T.ON_AMBER)
	variation("TalosQuiet", "Button")
	buttons("TalosQuiet", empty(14, tall), over, over, empty(14, tall), focus, T.SOFT, T.INK)

	# One choice out of a few: toggle buttons in a ButtonGroup, in an HBoxContainer in a PanelContainer of the type TalosSegments.
	variation("TalosSegment", "Button")
	buttons("TalosSegment", empty(13, tall), empty(13, tall), pill(T.LIT, 13, tall), empty(13, tall), focus, T.SOFT, T.INK)
	variation("TalosSegments", "PanelContainer")
	theme.set_stylebox("panel", "TalosSegments", pill(Color(0, 0.031, 0.071, 0.24), 2, 2))

	# An entry of a list or a menu.
	variation("TalosRow", "Button")
	buttons("TalosRow", empty(12, tall), box(T.WELL, T.ROUND_ROW, 12, tall), box(Color(1, 1, 1, 0.18), T.ROUND_ROW, 12, tall), empty(12, tall),
			focus_ring(T.ROUND_ROW), T.INK, T.INK)
	theme.set_font("font", "TalosRow", strong)

	# The base type of these is Button, but the engine does not take over its styles.
	for type in ["OptionButton", "MenuButton"]:
		var r: int = T.ROUND_FIELD if type == "OptionButton" else 99
		buttons(type, box(T.WELL, r, 10, tall), box(T.OVER, r, 10, tall), box(T.OVER, r, 10, tall), box(faded(T.WELL), r, 10, tall),
				focus_ring(r), T.INK, T.INK)
		theme.set_font("font", type, strong if type == "MenuButton" else text)
	theme.set_icon("arrow", "OptionButton", icon("down"))
	theme.set_constant("arrow_margin", "OptionButton", 8)
	theme.set_constant("modulate_arrow", "OptionButton", 0)

	for type in ["CheckBox", "CheckButton"]:
		buttons(type, empty(4, tall), empty(4, tall), empty(4, tall), empty(4, tall), focus_ring(T.ROUND_FIELD), T.INK, T.INK)
		theme.set_font("font", type, text)
		theme.set_constant("h_separation", type, 8)
	for state in [["checked", "on"], ["unchecked", "off"]]:
		for side in ["", "_mirrored"]:
			theme.set_icon(state[0] + side, "CheckButton", icon("switch-" + state[1]))
			theme.set_icon(state[0] + "_disabled" + side, "CheckButton", icon("switch-%s-disabled" % state[1]))
		for ending in ["", "_disabled"]:
			theme.set_icon(state[0] + ending, "CheckBox", icon("box-" + state[1]))
			theme.set_icon("radio_" + state[0] + ending, "CheckBox", icon("radio-" + state[1]))
	theme.set_color("font_color", "LinkButton", T.BLUE)
	theme.set_color("font_hover_color", "LinkButton", T.INK)
	theme.set_color("font_pressed_color", "LinkButton", T.INK)
	theme.set_stylebox("focus", "LinkButton", focus_ring(4))

	# ---- Fields ----
	for type in ["LineEdit", "TextEdit", "CodeEdit"]:
		var above := tall if type == "LineEdit" else 8.0
		theme.set_stylebox("normal", type, box(T.WELL, T.ROUND_FIELD, 10, above))
		theme.set_stylebox("read_only", type, box(faded(T.WELL), T.ROUND_FIELD, 10, above))
		theme.set_stylebox("focus", type, focus_ring(T.ROUND_FIELD))
		theme.set_color("font_color", type, T.INK)
		theme.set_color("font_placeholder_color", type, Color(1, 1, 1, 0.6))
		theme.set_color("font_uneditable_color" if type == "LineEdit" else "font_readonly_color", type, faded(T.INK))
		theme.set_color("font_selected_color", type, T.ON_AMBER)
		theme.set_color("selection_color", type, T.AMBER)
		theme.set_color("caret_color", type, T.AMBER)
	theme.set_color("clear_button_color", "LineEdit", T.SOFT)
	theme.set_color("clear_button_color_pressed", "LineEdit", T.INK)
	theme.set_icon("clear", "LineEdit", icon("close"))
	theme.set_color("background_color", "CodeEdit", Color.TRANSPARENT)
	theme.set_color("current_line_color", "CodeEdit", Color(1, 1, 1, 0.05))
	theme.set_color("line_number_color", "CodeEdit", Color(1, 1, 1, 0.45))
	for state in ["normal", "hover", "pressed", "disabled"]:
		theme.set_stylebox("up_background" + ("" if state == "normal" else "_" + state), "SpinBox", none)
		theme.set_stylebox("down_background" + ("" if state == "normal" else "_" + state), "SpinBox", none)
		var tone: Color = {"normal": T.SOFT, "hover": T.INK, "pressed": T.AMBER, "disabled": faded(T.INK)}[state]
		theme.set_color("up" + ("" if state == "normal" else "_" + state) + "_icon_modulate", "SpinBox", tone)
		theme.set_color("down" + ("" if state == "normal" else "_" + state) + "_icon_modulate", "SpinBox", tone)

	# ---- Sliders and bars ----
	for type in ["HSlider", "VSlider"]:
		var flat: bool = type == "HSlider"
		theme.set_stylebox("slider", type, box(T.LIT, 2, 2 if not flat else 0, 2 if flat else 0))
		theme.set_stylebox("grabber_area", type, box(T.AMBER, 2, 2 if not flat else 0, 2 if flat else 0))
		theme.set_stylebox("grabber_area_highlight", type, box(T.AMBER_OVER, 2, 2 if not flat else 0, 2 if flat else 0))
		theme.set_icon("grabber", type, icon("grabber"))
		theme.set_icon("grabber_highlight", type, icon("grabber-over"))
		theme.set_icon("grabber_disabled", type, icon("grabber-disabled"))
	theme.set_stylebox("background", "ProgressBar", box(T.WELL, 4, 0, 0))
	theme.set_stylebox("fill", "ProgressBar", box(T.AMBER, 4, 0, 0))
	theme.set_color("font_color", "ProgressBar", T.INK)
	theme.set_font_size("font_size", "ProgressBar", T.TEXT_SMALL)
	for type in ["HScrollBar", "VScrollBar"]:
		theme.set_stylebox("scroll", type, empty(3, 3))
		theme.set_stylebox("scroll_focus", type, none)
		theme.set_stylebox("grabber", type, box(Color(1, 1, 1, 0.3), 3, 3, 3))
		theme.set_stylebox("grabber_highlight", type, box(Color(1, 1, 1, 0.45), 3, 3, 3))
		theme.set_stylebox("grabber_pressed", type, box(T.AMBER, 3, 3, 3))

	# ---- Panels ----
	var plain := panel(T.GLASS_PLAIN, T.ROUND, 16, 14)
	theme.set_stylebox("panel", "PanelContainer", plain)
	theme.set_stylebox("panel", "Panel", plain)
	variation("TalosGlass", "PanelContainer")
	theme.set_stylebox("panel", "TalosGlass", empty(16, 14))
	variation("TalosBar", "PanelContainer") # a TalosGlass along the top, with a radius of 25
	theme.set_stylebox("panel", "TalosBar", empty(16, 9))
	variation("TalosWell", "PanelContainer")
	theme.set_stylebox("panel", "TalosWell", box(T.WELL, T.ROUND_ROW, 12, 10))
	for type in ["PopupMenu", "PopupPanel"]:
		theme.set_stylebox("panel", type, panel(Color(T.GLASS_PLAIN, 0.96), T.ROUND_ROW, 8, 8, false))
	theme.set_stylebox("panel", "TooltipPanel", panel(Color(T.GLASS_PLAIN, 0.96), T.ROUND_FIELD, 10, 5, false))
	theme.set_color("font_color", "TooltipLabel", T.INK)
	theme.set_font_size("font_size", "TooltipLabel", T.TEXT_SMALL)
	theme.set_stylebox("hover", "PopupMenu", box(T.OVER, T.ROUND_FIELD, 0, 0))
	theme.set_stylebox("separator", "PopupMenu", rule())
	theme.set_color("font_color", "PopupMenu", T.INK)
	theme.set_color("font_hover_color", "PopupMenu", T.INK)
	theme.set_color("font_disabled_color", "PopupMenu", faded(T.INK))
	theme.set_color("font_accelerator_color", "PopupMenu", T.SOFT)
	theme.set_color("font_separator_color", "PopupMenu", T.SOFT)
	theme.set_constant("v_separation", "PopupMenu", 8)
	theme.set_constant("item_start_padding", "PopupMenu", 8)
	theme.set_constant("item_end_padding", "PopupMenu", 8)
	theme.set_icon("checked", "PopupMenu", icon("check"))
	theme.set_icon("radio_checked", "PopupMenu", icon("check"))
	theme.set_icon("unchecked", "PopupMenu", ImageTexture.create_from_image(Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)))
	theme.set_icon("radio_unchecked", "PopupMenu", theme.get_icon("unchecked", "PopupMenu"))
	theme.set_icon("submenu", "PopupMenu", icon("right"))
	theme.set_stylebox("panel", "AcceptDialog", box(Color(T.GLASS_PLAIN, 1), 0, 22, 18))
	for state in ["embedded_border", "embedded_unfocused_border"]:
		var frame := panel(Color(T.GLASS_PLAIN, 1), T.ROUND, 10, 10)
		frame.set_expand_margin_all(8) # the window itself has square corners
		frame.expand_margin_top = 38
		theme.set_stylebox(state, "Window", frame)
	theme.set_color("title_color", "Window", T.INK)
	theme.set_font("title_font", "Window", bold)
	theme.set_font_size("title_font_size", "Window", T.TEXT)
	theme.set_constant("title_height", "Window", 34)
	theme.set_icon("close", "Window", icon("close"))
	theme.set_icon("close_pressed", "Window", icon("close"))
	for type in ["HSeparator", "VSeparator"]:
		var line := rule()
		line.vertical = type == "VSeparator"
		theme.set_stylebox("separator", type, line)

	# ---- Tabs, lists and trees ----
	for type in ["TabBar", "TabContainer"]:
		theme.set_stylebox("tab_selected", type, pill(T.LIT, 13, tall))
		theme.set_stylebox("tab_unselected", type, empty(13, tall))
		theme.set_stylebox("tab_hovered", type, pill(T.WELL, 13, tall))
		theme.set_stylebox("tab_disabled", type, empty(13, tall))
		theme.set_stylebox("tab_focus", type, focus)
		theme.set_color("font_selected_color", type, T.INK)
		theme.set_color("font_unselected_color", type, T.SOFT)
		theme.set_color("font_hovered_color", type, T.INK)
		theme.set_color("font_disabled_color", type, faded(T.INK))
		theme.set_font("font", type, strong)
	theme.set_stylebox("panel", "TabContainer", empty(0, 10))
	theme.set_stylebox("tabbar_background", "TabContainer", none)
	for type in ["ItemList", "Tree"]:
		theme.set_stylebox("panel", type, box(Color(0, 0.031, 0.071, 0.24), T.ROUND_ROW, 6, 6))
		theme.set_stylebox("focus", type, focus_ring(T.ROUND_ROW))
		var chosen := box(Color(1, 1, 1, 0.18), T.ROUND_FIELD, 8, 4)
		var under := box(T.WELL, T.ROUND_FIELD, 8, 4)
		theme.set_stylebox("selected", type, chosen)
		theme.set_stylebox("selected_focus", type, chosen)
		theme.set_stylebox("hovered", type, under)
		theme.set_stylebox("hovered_selected", type, chosen)
		theme.set_stylebox("hovered_selected_focus", type, chosen)
		theme.set_color("font_color", type, T.INK)
		theme.set_color("font_hovered_color", type, T.INK)
		theme.set_color("font_selected_color", type, T.INK)
		theme.set_color("font_hovered_selected_color", type, T.INK)
		theme.set_color("guide_color", type, Color.TRANSPARENT)
	theme.set_stylebox("cursor", "ItemList", none)
	theme.set_stylebox("cursor_unfocused", "ItemList", none)
	theme.set_stylebox("cursor", "Tree", none)
	theme.set_stylebox("cursor_unfocused", "Tree", none)
	theme.set_stylebox("hovered_dimmed", "Tree", none)
	theme.set_stylebox("button_pressed", "Tree", box(T.LIT, 6, 0, 0))
	for state in ["normal", "hover", "pressed"]:
		theme.set_stylebox("title_button_" + state, "Tree", empty(8, 4))
	theme.set_color("title_button_color", "Tree", T.CYAN)
	theme.set_font("title_button_font", "Tree", bold)
	theme.set_color("relationship_line_color", "Tree", T.LINE)
	theme.set_icon("arrow", "Tree", icon("down"))
	theme.set_icon("arrow_collapsed", "Tree", icon("right"))
	theme.set_icon("checked", "Tree", icon("switch-on"))
	theme.set_icon("unchecked", "Tree", icon("switch-off"))

	# ---- Text ----
	theme.set_color("font_color", "Label", T.INK)
	theme.set_color("default_color", "RichTextLabel", T.INK)
	theme.set_font("normal_font", "RichTextLabel", text)
	theme.set_font("bold_font", "RichTextLabel", bold)
	theme.set_color("selection_color", "RichTextLabel", T.AMBER)
	theme.set_color("font_selected_color", "RichTextLabel", T.ON_AMBER)
	label("TalosTitle", bold, T.TEXT_TITLE, T.INK, true)
	label("TalosHeading", bold, T.TEXT, T.INK, true)
	label("TalosValue", font(T.WEIGHT_TITLE, true), T.TEXT, T.INK, true)
	label("TalosReading", font(T.WEIGHT_TEXT, true), T.TEXT, T.CYAN)
	label("TalosSoft", font(T.WEIGHT_TEXT, true), T.TEXT, T.SOFT)
	label("TalosNote", text, T.TEXT_SMALL, T.SOFT)
	label("TalosProblem", text, T.TEXT, T.ALARM)
	label("TalosTrouble", strong, T.TEXT_SMALL, T.INK)
	theme.set_stylebox("normal", "TalosTrouble", glowing(pill(T.TROUBLE, 10, 2), T.DANGER, 0.2))
	for level in [["TalosEvent", T.CYAN], ["TalosEventNotice", T.AMBER], ["TalosEventAlarm", T.DANGER]]:
		label(level[0], bold, 15, level[1])
		var strip := box(Color(0.36, 0.063, 0.039, 0.8) if level[1] == T.DANGER else Color(0.024, 0.055, 0.078, 0.8), 0, 12, 5)
		strip.border_width_left = 3
		strip.border_color = level[1]
		theme.set_stylebox("normal", level[0], strip)

	save(theme, "theme.tres")

	# The title with a real glow, for Label.label_settings: rings that grow and fade.
	var title := LabelSettings.new()
	title.font = bold
	title.font_size = T.TEXT_TITLE
	title.font_color = T.INK
	title.stacked_outline_count = 4
	for i in 4:
		title.set_stacked_outline_size(i, 4 + i * 4)
		title.set_stacked_outline_color(i, Color(1, 1, 1, 0.02))
	save(title, "title.tres")
	quit()


func save(what: Resource, name: String) -> void:
	name_parts(what)
	var problem := ResourceSaver.save(what, HOME + name)
	if problem != OK:
		push_error("%s was not saved: %s" % [name, error_string(problem)])
		quit(1)


## Names of its own for the parts, so that the file is the same each time.
func name_parts(what: Resource) -> void:
	for property in what.get_property_list():
		if not property.usage & PROPERTY_USAGE_STORAGE:
			continue
		var value: Variant = what.get(property.name)
		if value is Resource and value.resource_path.is_empty() and value.resource_scene_unique_id.is_empty():
			ids += 1
			value.resource_scene_unique_id = "%s_%d" % [value.get_class(), ids]
			name_parts(value)


func font(weight: int, even_figures := false) -> FontVariation:
	var made := FontVariation.new()
	made.base_font = load(HOME + "manrope.woff2")
	var tags := TextServerManager.get_primary_interface()
	made.variation_opentype = {tags.name_to_tag("wght"): weight}
	if even_figures:
		made.opentype_features = {tags.name_to_tag("tnum"): 1}
	return made


func icon(name: String) -> Texture2D:
	return load(HOME + "icons/%s.svg" % name)


func faded(colour: Color) -> Color:
	return Color(colour, colour.a * 0.45)


func empty(side: float, above: float) -> StyleBoxEmpty:
	return margins(StyleBoxEmpty.new(), side, above)


func margins(style: StyleBox, side: float, above: float) -> StyleBox:
	style.content_margin_left = side
	style.content_margin_right = side
	style.content_margin_top = above
	style.content_margin_bottom = above
	return style


func box(colour: Color, radius: int, side: float, above: float) -> StyleBoxFlat:
	var made := StyleBoxFlat.new()
	made.bg_color = colour
	made.set_corner_radius_all(radius)
	made.corner_detail = 12 if radius > 12 else 8
	return margins(made, side, above)


func pill(colour: Color, side: float, above: float) -> StyleBoxFlat:
	return box(colour, 99, side, above)


func outlined(style: StyleBoxFlat, colour: Color) -> StyleBoxFlat:
	style.set_border_width_all(1)
	style.border_color = colour
	return style


func glowing(style: StyleBoxFlat, colour: Color, strength: float) -> StyleBoxFlat:
	style.shadow_color = Color(colour, strength)
	style.shadow_size = 8
	return style


func panel(colour: Color, radius: int, side: float, above: float, shade := true) -> StyleBoxFlat:
	var made := outlined(box(colour, radius, side, above), T.LINE)
	if shade:
		made.shadow_color = Color(T.SHADE, T.SHADE.a * 0.8)
		made.shadow_size = T.SHADE_SIZE / 2
		made.shadow_offset = Vector2(0, T.SHADE_DOWN)
	return made


func focus_ring(radius: int) -> StyleBoxFlat:
	var made := box(Color.TRANSPARENT, radius, 0, 0)
	made.draw_center = false
	made.set_border_width_all(2)
	made.border_color = T.AMBER
	made.set_expand_margin_all(3)
	return made


func rule() -> StyleBoxLine:
	var made := StyleBoxLine.new()
	made.color = T.LINE
	return made


func variation(name: String, base: String) -> void:
	theme.set_type_variation(name, base)


func buttons(type: String, normal: StyleBox, over: StyleBox, pressed: StyleBox, disabled: StyleBox, focus: StyleBox, ink: Color, ink_on: Color) -> void:
	var styles := {"normal": normal, "hover": over, "pressed": pressed, "hover_pressed": pressed, "disabled": disabled, "focus": focus}
	for state in styles:
		theme.set_stylebox(state, type, styles[state])
	var over_ink := ink if ink == T.ON_AMBER else T.INK
	theme.set_color("font_color", type, ink)
	theme.set_color("font_focus_color", type, ink)
	theme.set_color("font_hover_color", type, over_ink)
	theme.set_color("font_pressed_color", type, ink_on)
	theme.set_color("font_hover_pressed_color", type, ink_on)
	theme.set_color("font_disabled_color", type, faded(ink))


func label(name: String, which: Font, size: int, colour: Color, glow := false) -> void:
	variation(name, "Label")
	theme.set_font("font", name, which)
	theme.set_font_size("font_size", name, size)
	theme.set_color("font_color", name, colour)
	if glow: # one faint ring: a theme has no more to offer, see title.tres
		theme.set_color("font_shadow_color", name, Color(1, 1, 1, 0.06))
		theme.set_constant("shadow_offset_x", name, 0)
		theme.set_constant("shadow_offset_y", name, 0)
		theme.set_constant("shadow_outline_size", name, 7)
