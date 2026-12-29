# The style in a PDF

For documents made with [Typst](https://typst.app), and for scripts that draw a PDF with Python.

![A cover and a page of a PDF in the style](images/pdf.jpg)

## With Typst

```typst
#import "/submodules/talos-style/pdf/talos.typ": *
#show: talos.with(title: "The manual", subtitle: "Version 2")

#cover("The manual", subtitle: "Version 2", picture: image("view.jpg", width: 100%))

= First chapter
```

```sh
pip install typst
python submodules/talos-style/pdf/make.py docs/manual.typ docs/manual.pdf
```

Headings, tables, lists, links and code have the style by themselves. All of it in one document:
[`demo/document.typ`](../demo/document.typ).

| Name | What |
|---|---|
| `talos(title, subtitle, paper, size)` | The whole document, with `#show:`. Title and subtitle are at the top of each page after the first |
| `cover(title, subtitle, facts, note, picture)` | The first page |
| `panel[...]` | A panel, for what belongs together |
| `colour.amber`, `colour.cyan`, ... | The colours of [`tokens.json`](../tokens.json), with the same names |
| `sans`, `mono-font`, `round` | The fonts, and the corners of a panel |

Manrope has no italics, so `_this_` is cyan.

## With Python

[`pdf/talos_pdf.py`](../pdf/talos_pdf.py) gives the colours and, for ReportLab, the fonts:

```python
sys.path.insert(0, "submodules/talos-style/pdf")
import talos_pdf

talos_pdf.register_fonts()                                  # Talos, Talos-Bold, TalosMono
line = colors.HexColor(talos_pdf.colour("line"))            # as it looks on the page
well = colors.HexColor(talos_pdf.colour("well", "list"))    # and on a panel
```

## Updates

A PDF is a finished file: it takes a new version of the style only when it is made again. Let the workflow that moves the submodule
make it too.

The pages are dark, as the style is. That is for the screen: on paper they take a lot of ink.
