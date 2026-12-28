"""The TALOS style for a site made with MkDocs and Material for MkDocs. In mkdocs.yml:

    theme: { name: material }
    hooks: [submodules/talos-style/mkdocs/talos_style.py]

It takes the CSS and the font from this repository each time the site is built, so nothing is copied into the project. CSS of
the project itself (extra_css) comes after it and can use every variable of web/tokens.css.
"""
from pathlib import Path

from mkdocs.structure.files import File

ROOT = Path(__file__).resolve().parents[1]
FILES = {"tokens.css": ROOT / "web" / "tokens.css", "manrope.woff2": ROOT / "web" / "manrope.woff2",
         "material.css": ROOT / "mkdocs" / "material.css"}


def on_config(config):
    # dark only, as the style is, and with its own font
    config.theme["palette"] = {"scheme": "slate", "primary": "custom", "accent": "custom"}
    config.theme["font"] = False
    config.extra_css = ["talos-style/tokens.css", "talos-style/material.css", *config.extra_css]
    return config


def on_files(files, config):
    for name, path in FILES.items():
        files.append(File.generated(config, f"talos-style/{name}", abs_src_path=str(path)))
    return files
