"""Moves this repository, where it is a submodule of a project, to its newest release (tag v1.2.3) that fits the project.

    python submodules/talos-style/tools/update.py [--major] [--check]

--major  also a release with a higher first number, in which names were removed or renamed: read CHANGELOG.md first
--check  only says what it would do

A release with the same first number breaks nothing, so by itself it goes no further. It never goes back, and a submodule with
changes of its own stays as it is. Afterwards commit the submodule in the project. Exit code 1 when something went wrong.
Needs git and nothing else.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
Version = tuple[int, int, int]


class Failed(Exception):
    pass


def git(*args: str, root: Path = ROOT) -> str:
    try:
        r = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True, timeout=120,
                           env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})
    except (OSError, subprocess.TimeoutExpired) as e:
        raise Failed(f"git {args[0]}: {e}") from e
    if r.returncode:
        raise Failed(f"git {args[0]}: {r.stderr.strip()}")
    return r.stdout


def parse(text: str) -> Version | None:
    m = re.fullmatch(r"v?(\d+)\.(\d+)\.(\d+)", text.strip())
    return (int(m[1]), int(m[2]), int(m[3])) if m else None


def name(v: Version) -> str:
    return ".".join(map(str, v))


def current(root: Path = ROOT) -> Version:
    v = parse(json.loads((root / "package.json").read_text(encoding="utf-8"))["version"])
    if v is None:
        raise Failed("package.json has no version like 1.2.3")
    return v


def releases(root: Path = ROOT) -> list[Version]:
    """all the releases there are, oldest first"""
    tags = (line.rpartition("refs/tags/")[2] for line in git("ls-remote", "--tags", "--refs", "origin", root=root).splitlines())
    return sorted(v for v in map(parse, tags) if v)


def choose(now: Version, there: list[Version], major: bool) -> Version | None:
    """the release to go to, None to stay"""
    return max((v for v in there if v > now and (major or v[0] == now[0])), default=None)


def update(major: bool = False, check: bool = False, root: Path = ROOT) -> str:
    """What was done, in one line. Raises Failed."""
    now, there = current(root), releases(root)
    to = choose(now, there, major)
    beyond = f" ({name(there[-1])} exists too: it removed names, see CHANGELOG.md, then --major)" if there and there[-1][0] > (to or now)[0] else ""
    if to is None:
        return f"talos-style {name(now)} stays{beyond}"
    if check:
        return f"talos-style {name(now)} would become {name(to)}{beyond}"
    if git("status", "--porcelain", "--untracked-files=no", root=root).strip():
        raise Failed("talos-style has changes of its own, it stays as it is")
    git("fetch", "--quiet", "--depth", "1", "origin", f"+refs/tags/v{name(to)}:refs/tags/v{name(to)}", root=root)
    git("checkout", "--quiet", "--detach", f"v{name(to)}", root=root)
    return f"talos-style {name(now)} -> {name(to)}{beyond}"


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--major", action="store_true")
    p.add_argument("--check", action="store_true")
    a = p.parse_args()
    try:
        print(update(a.major, a.check))
    except (Failed, OSError, ValueError, KeyError) as e:
        print(f"talos-style: {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
