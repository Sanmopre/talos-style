# Versions

The version is in `package.json`. Three numbers: the first goes up when a name that projects use is removed or renamed, the second
when something is new, the third when something only looks or works better. A version here that is not released yet becomes the
release `v<version>` when it reaches `main` (`.github/workflows/release.yml`).

## 1.0.0

The first release. Everything until now came without a version, and projects followed `main`.

- `tools/update.py` moves a submodule to the newest release that fits the project.
- The version can be read: `version` in `web/tokens.js`, `TalosTokens.VERSION` in Godot, and the first line of the CSS files.
- A change that removes a name without a new first number, or changes something without a new version, fails the checks.
