@tool
class_name TalosGlass
extends PanelContainer
## A panel of glass, as in TALOS: it blurs and darkens what is behind it. A theme alone cannot do that, so use this node in
## place of a PanelContainer for the panels that lie over a 3D view or a map.

## Without the blur, for computers without a graphics card, or for panels with nothing to see behind them.
@export var plain := false:
	set(value):
		plain = value
		_refresh()

## Radius of the corners, in pixels.
@export var radius: float = TalosTokens.ROUND:
	set(value):
		radius = value
		_refresh()

## Also blurs the panels behind this one. Costs one more copy of the screen: switch it on for what opens over other panels.
@export var over_panels := false:
	set(value):
		over_panels = value
		_refresh()

const SHADER := preload("glass.gdshader")

var _material := ShaderMaterial.new()
## What is drawn, behind this node: an item of its own, so that the material of this node stays free.
var _item: RID


func _init() -> void:
	theme_type_variation = &"TalosGlass" # only the margins: the shader draws the panel
	_material.shader = SHADER
	_item = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(_item, get_canvas_item())
	RenderingServer.canvas_item_set_draw_behind_parent(_item, true)
	RenderingServer.canvas_item_set_material(_item, _material.get_rid())


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			_refresh()
		NOTIFICATION_PREDELETE:
			RenderingServer.free_rid(_item)


func _refresh() -> void:
	if not _item.is_valid():
		return
	_material.set_shader_parameter(&"size", size)
	_material.set_shader_parameter(&"radius", minf(radius, minf(size.x, size.y) / 2.0))
	_material.set_shader_parameter(&"plain", plain)
	RenderingServer.canvas_item_clear(_item)
	RenderingServer.canvas_item_set_copy_to_backbuffer(_item, over_panels and not plain, Rect2())
	RenderingServer.canvas_item_add_rect(_item, Rect2(Vector2.ZERO, size).grow(TalosTokens.SHADE_SIZE + TalosTokens.SHADE_DOWN), Color.WHITE)
