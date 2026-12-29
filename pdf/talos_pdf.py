"""The TALOS style for a PDF made with Python, such as with ReportLab:

    sys.path.insert(0, "submodules/talos-style/pdf")
    import talos_pdf
    talos_pdf.register_fonts()          # Talos, Talos-Bold and TalosMono
    INK = colors.HexColor(talos_pdf.colour("ink"))

The colours are read from tokens.json. They come without transparency, as they look on the page or on what `on` names.
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
FONTS = HERE / "fonts"
TOKENS = json.loads((HERE.parent / "tokens.json").read_text(encoding="utf-8"))


def _parse(text):
    if text.startswith("#"):
        return [int(text[i:i + 2], 16) for i in (1, 3, 5)], 1.0
    *rgb, alpha = map(float, re.findall(r"[\d.]+", text))
    return rgb, alpha


def colour(name, on="back"):
    """A colour of tokens.json as '#rrggbb', from another group with its name in front: 'hud.green'.
    `on`: the name of the colour below it, or '#rrggbb'."""
    group, _, key = name.rpartition(".")
    rgb, alpha = _parse(TOKENS[group or "colour"][key])
    below, _ = _parse(on if on.startswith("#") else TOKENS["colour"][on])
    return "#" + "".join(f"{round(c * alpha + b * (1 - alpha)):02x}" for c, b in zip(rgb, below))


def register_fonts():
    """The fonts of the style in ReportLab. Manrope has no italics: <i> looks as the text around it."""
    from reportlab.pdfbase import pdfmetrics
    from reportlab.pdfbase.ttfonts import TTFont
    for name, file in (("Talos", "Manrope-Medium"), ("Talos-Bold", "Manrope-Bold"), ("TalosMono", "DejaVuSansMono")):
        pdfmetrics.registerFont(TTFont(name, str(FONTS / f"{file}.ttf")))
    pdfmetrics.registerFontFamily("Talos", normal="Talos", bold="Talos-Bold", italic="Talos", boldItalic="Talos-Bold")
    pdfmetrics.registerFontFamily("TalosMono", normal="TalosMono", bold="TalosMono", italic="TalosMono", boldItalic="TalosMono")
