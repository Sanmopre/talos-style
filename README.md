# talos-style

The look of [TALOS](https://github.com/Sanmopre/Talos) for other applications: dark glass over a map or a 3D view, one amber for what
is on, and the font Manrope. It is for **web pages** (also in Electron) and for **Godot 4**, and both are made from the same values
in [`tokens.json`](tokens.json).

![A web page in the style: glass panels over a dark chart, with a list, messages and controls](docs/images/web.jpg)

*A web page. The same layout in Godot, with the theme and the glass panel of this repository:*

![The same layout in Godot](docs/images/godot.jpg)

## Use it in a web page

```html
<link rel="stylesheet" href="talos-style/web/talos.css">

<aside class="glass">
  <div class="head"><h2>Aircraft</h2><button class="quiet">All</button></div>
  <button class="primary">Add</button>
</aside>
```

Get it with npm, as a git submodule, or by copying the folder `web/`. There is nothing to build.

```sh
npm install "git+https://github.com/Sanmopre/talos-style.git"
git submodule add https://github.com/Sanmopre/talos-style.git submodules/talos-style
```

All classes and values: [docs/web.md](docs/web.md).

![Every colour and control of the web style](docs/images/colours-and-controls.jpg)

## Use it in Godot

1. Copy or link `godot/addons/talos_style` into the `addons` folder of your project.
2. Set **Project Settings > GUI > Theme > Custom** to `res://addons/talos_style/theme.tres`. Every control now has the style.
3. For panels over a 3D view or a map, use the node **TalosGlass** in place of a PanelContainer. It blurs what is behind it.

Made and tested with Godot 4.7.2, in Forward+ and Compatibility. All types and options: [docs/godot.md](docs/godot.md).

![Controls of Godot in the style, over a 3D view, with a menu and a dialog](docs/images/godot-controls.jpg)

## Use it in a documentation site

For [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/), with this repository as a submodule:

```yaml
hooks: [submodules/talos-style/mkdocs/talos_style.py]
```

More: [docs/mkdocs.md](docs/mkdocs.md).

## Use it in a PDF

For documents made with [Typst](https://typst.app), with this repository as a submodule:

```typst
#import "/submodules/talos-style/pdf/talos.typ": *
#show: talos.with(title: "The manual")
```

Scripts in Python can take the colours and the fonts. More: [docs/pdf.md](docs/pdf.md).

![A cover and a page of a PDF in the style](docs/images/pdf.jpg)

## Dialogs

| Web | Godot |
|---|---|
| ![A dialog on the web](docs/images/web-dialog.jpg) | ![A dialog in Godot](docs/images/godot-dialog.jpg) |

## Where it comes from

This is TALOS, which the style was made for:

![TALOS: an F-16 over the Alps with its instruments and orders](docs/images/talos.jpg)

What each colour means and how to lay out a page like this: [docs/look.md](docs/look.md).

## Change the style

Change a value in `tokens.json`, or a control in `src/controls.css` or `godot/tools/make_theme.gd`, and write the files again:

```sh
node build.js                             # web, and the values for Godot. Needs Node 22, no packages
GODOT=/path/to/godot godot/build.sh       # the same, and the theme for Godot
```

Commit what comes out. npm and submodules both keep the exact commit that an application was given, so no application
changes by surprise. `npm update talos-style`, or a pull in the submodule, takes the newest.

These projects take it by themselves, from the `main` branch here:

| Project | When |
|---|---|
| [Iris](https://github.com/Sanmopre/Iris), its documentation and its PDFs | Every hour (`.github/workflows/style.yml` there), then it is built again |
| [spain_tileset_generator](https://github.com/Sanmopre/spain_tileset_generator): atlas | Each time atlas starts |
| spain_tileset_generator: its plan (PDF) | Once a day (`.github/workflows/style.yml` there) |
| blender_procedural_generation: its website | Once a day (`.github/workflows/style.yml` there) |

So a class, a type or a variable that is renamed here has to be renamed there. To have it at once, run the workflow by hand on the page
Actions of the project.

| Path | What |
|---|---|
| `tokens.json` | The values: colours, glass, sizes |
| `src/controls.css` | The controls of the web |
| `web/` | What web pages use. Written by `build.js` |
| `godot/addons/talos_style/` | What Godot projects use. `theme.tres`, `title.tres`, `tokens.gd` and `icons/` are written by the build |
| `mkdocs/` | What documentation sites use |
| `pdf/` | What PDFs use, with the fonts |
| `demo/`, `godot/demo/` | The examples in the pictures. Open `demo/index.html`, or the project `godot/` in Godot |

## License

[Apache License 2.0](LICENSE). The font [Manrope](https://github.com/googlefonts/manrope) is under the
[SIL Open Font License 1.1](web/manrope.LICENSE.txt), and DejaVu Sans Mono, for code in PDFs, under [its own](pdf/fonts/DejaVuSansMono.LICENSE.txt). The chart behind the examples shows
[open height data](https://registry.opendata.aws/terrain-tiles/), named in [demo/chart-credits.txt](demo/chart-credits.txt).
The logo of TALOS is not part of the style.
