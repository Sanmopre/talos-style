# The style in Godot

Made and tested with Godot 4.7.2.

## Get it into a project

Copy `godot/addons/talos_style` into `addons/`, or keep this repository as a submodule and link the folder:

```sh
git submodule add https://github.com/Sanmopre/talos-style.git submodules/talos-style
ln -s ../../submodules/talos-style/godot/addons/talos_style project/addons/talos_style
```

On Windows: `mklink /J project\addons\talos_style submodules\talos-style\godot\addons\talos_style`. The path in the project has to be
`res://addons/talos_style`. It is not a plugin, so there is nothing to enable.

Open the project once before you set the theme, so that Godot imports the font and the icons. Then, for the whole project, set **Project Settings > GUI > Theme > Custom** to `res://addons/talos_style/theme.tres`. For one part of it,
set `theme` on the topmost Control.

## Glass

A theme cannot blur what is behind a panel, so that is a node: **TalosGlass**, a PanelContainer.

| Property | What it does |
|---|---|
| `radius` | Corners. 20, a dialog has 26, a bar along the top 25 |
| `plain` | No blur, for computers without a graphics card |
| `over_panels` | Also blurs the panels behind it. For a dialog. It costs one more copy of the screen, so leave it off elsewhere |

```gdscript
var panel := TalosGlass.new()
add_child(panel)
panel.add_child(VBoxContainer.new())
```

An ordinary PanelContainer has the plain look, nearly solid. So do menus, tooltips and windows, which the engine draws itself.

## Types

Set **Theme Type Variation** (`theme_type_variation`) of a node:

| For | Types |
|---|---|
| Button | `TalosPrimary` the main one, `TalosSend` sends one of several forms, `TalosQuiet` cancel, `TalosRow` an entry of a list, `TalosSegment` one of a few |
| PanelContainer | `TalosSegments` around the segments, `TalosWell` a group inside a panel |
| TalosGlass | `TalosBar` narrower margins, for the bar along the top |
| Label | `TalosTitle`, `TalosHeading`, `TalosValue` for numbers, `TalosReading` in cyan, `TalosSoft`, `TalosNote`, `TalosProblem`, `TalosTrouble` a red tag, `TalosEvent`, `TalosEventNotice`, `TalosEventAlarm` messages over the view |

- A Button with `toggle_mode` turns amber while it is on.
- Segments: toggle Buttons `TalosSegment` with the same ButtonGroup, in an HBoxContainer with a separation of 2, in a PanelContainer `TalosSegments`.
- CheckButton is the switch of TALOS. CheckBox is the small box, and round in a ButtonGroup.
- For a title with the soft glow of the web, set `label_settings` to `res://addons/talos_style/title.tres`. A theme can only do a faint ring.

`godot/demo/demo.gd` and `godot/demo/parts.gd` use all of these.

## Colours in code

```gdscript
draw_line(from, to, TalosTokens.CYAN, 1.5, true)
label.add_theme_color_override("font_color", TalosTokens.BLUE)
```

`TalosTokens` also has the sizes, such as `GAP` and `ROUND`, the colours of a map (`MAP_AIRPORT`) and of a head-up display (`HUD_GREEN`).

## What differs from the web

- Glass needs what is behind it in the same viewport. A SubViewport with a transparent background has nothing to blur.
- The messages over the view have an even background, on the web it fades out to the right.
- `hdr_2d` of the viewport is not taken into account.
- The font has Latin letters only. Godot takes others from the fonts of the computer.
