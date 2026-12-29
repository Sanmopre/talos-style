"""Makes a PDF in the TALOS style from a Typst document (pip install typst).

    python submodules/talos-style/pdf/make.py docs/manual.typ docs/manual.pdf [--root .]

--root is the folder that paths starting with / begin at; the style and the document have to be in it.
"""
import argparse
from pathlib import Path

import typst

parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("source", type=Path)
parser.add_argument("output", type=Path)
parser.add_argument("--root", type=Path, default=Path("."))
args = parser.parse_args()
# only the fonts of the style and those in Typst, so that every computer makes the same pages
typst.compile(str(args.source.resolve()), output=str(args.output.resolve()), root=str(args.root.resolve()),
              font_paths=[str(Path(__file__).resolve().parent / "fonts")], ignore_system_fonts=True)
print(args.output)
