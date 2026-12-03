---
name: python-dependencies
description: "Manage Python project dependencies using modern tools (uv and pixi). Use this skill when creating new Python projects, adding dependencies, setting up development environments, configuring IDE and agent integration, or working with standalone scripts. Covers: project initialization, dependency installation, environment selection (uv vs pixi), inline script dependencies (PEP 723), and IDE/agent/LSP configuration for pixi projects."
---

# Python Dependency Management

Modern Python dependency management using uv and pixi.

## Critical Rules

1. **Use the CLI for dependencies.** Add, remove, and update dependencies with `pixi add`/`pixi remove` or `uv add`/`uv remove`, never by hand-editing dependency tables.
   Hand-editing is fine for configuration the CLI does not manage (e.g., pixi `[activation]`, tasks, tool settings like `[tool.ruff]`).
2. **Never install globally.** No `pip install`, `pip install --user`, or `sudo pip install`.
3. **No pip fallback.** If pixi/uv is unavailable, ask the user how to proceed.
4. **Pixi uses features, not `--dev`.** Use `pixi add --feature dev`; `pixi add --dev` does not exist.
5. **Detect the project type** before installing anything (see below).

## Choosing a Tool

```
User wants to add a dependency or start a project
│
├─ Standalone single-file script?
│  └─ uv inline script metadata (PEP 723)
│
├─ pixi.toml exists, or [tool.pixi] in pyproject.toml?
│  └─ pixi add [--feature NAME]
│
├─ pyproject.toml or uv.lock exists?
│  └─ uv add [--dev]
│
└─ New project?
   └─ ASK the user (see below)
```

For new projects, ask:

> "Would you like to use **pixi** or **uv** for this project?
> - **pixi**: Recommended for projects with complex system dependencies (GDAL, HDF5, NetCDF, scientific libraries, geospatial tools)
> - **uv**: Recommended for pure Python projects with PyPI-only dependencies"

## Pixi Projects

### Initialize

Use the pyproject.toml format unless the user explicitly asks for `pixi.toml`.

```bash
pixi init --format pyproject myproject   # or omit name for current directory
cd myproject
pixi add python=3.13
pixi add --feature dev pytest ruff basedpyright
pixi workspace environment add dev --feature dev
pixi install
```

`pixi init --format pyproject` creates:

- `pyproject.toml` with `[project]`, a hatchling `[build-system]`, `[tool.pixi.workspace]` (channels, platforms), and the package itself as an editable PyPI dependency
- `src/<name>/__init__.py` (src layout)
- `.gitignore` (excludes `.pixi/`) and `.gitattributes`

To add pixi to an existing project with a `pyproject.toml`, run `pixi init` in that directory; it adds the `[tool.pixi.*]` sections.

### Features and Environments

- **Features**: named groups of dependencies (e.g., `dev`, `test`, `docs`)
- **Environments**: combinations of features; `default` is built from the base dependencies

In `pyproject.toml`, all pixi tables are prefixed with `tool.pixi.` (in `pixi.toml`, drop the prefix).
The result of the commands above looks like:

```toml
[tool.pixi.workspace]
channels = ["conda-forge"]
platforms = ["osx-arm64"]

[tool.pixi.dependencies]
python = "3.13.*"

[tool.pixi.feature.dev.dependencies]
pytest = "*"
ruff = "*"
basedpyright = "*"

[tool.pixi.environments]
dev = ["dev"]
```

### Adding Dependencies

```bash
pixi add numpy                       # conda-forge (default channel)
pixi add --feature dev pytest ruff   # to a feature
pixi add --pypi polars               # from PyPI
pixi workspace channel add bioconda  # add another conda channel
pixi remove numpy
```

### Running

```bash
pixi run --environment dev pytest
pixi shell --environment dev
pixi list --environment dev   # installed packages
pixi tree                     # dependency tree
```

### Activation Scripts

To set environment variables or run setup when entering an environment, add an activation script stored in the repository (NOT in `.pixi/`, which is transient).
This is configuration, so edit the manifest directly:

```toml
[tool.pixi.activation]
scripts = ["scripts/activate.sh"]
```

```bash
#!/bin/bash
# scripts/activate.sh
export DATA_DIR="${PIXI_PROJECT_ROOT}/data"
export PATH="${PIXI_PROJECT_ROOT}/bin:${PATH}"
```

Activation scripts run on `pixi shell` and `pixi run`; use `$PIXI_PROJECT_ROOT` to reference the project root.

### OpenCode LSP Integration

So that type checking and linting see the pixi environment's packages, run LSP servers inside the `dev` environment.
Install the servers in the `dev` feature (above), then create `opencode.json` in the project root:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "lsp": {
    "basedpyright": {
      "command": ["pixi", "run", "--environment", "dev", "basedpyright-langserver", "--stdio"],
      "extensions": [".py", ".pyi"]
    },
    "ruff": {
      "command": ["pixi", "run", "--environment", "dev", "ruff", "server"],
      "extensions": [".py", ".pyi"]
    }
  }
}
```

To use pyright instead, install `pyright` and use `pyright-langserver --stdio`.
Ruff's language server is built in (`ruff server`); do not install the deprecated `ruff-lsp` package.

## UV Projects

### Initialize

```bash
uv init --bare myproject     # minimal: pyproject.toml only (no main.py, README, .python-version)
uv init myproject            # application: adds main.py, README.md, .python-version
uv init --lib mypackage      # library for PyPI: src/ layout + build system
uv init --package mycli      # installable app/CLI: src/ layout + console-script entry point
```

Prefer `--bare` unless the user wants the example files.
For an existing `pyproject.toml`, just run `uv sync`.

### Adding Dependencies

```bash
uv add numpy "polars>=1.0,<2.0"
uv add --dev pytest ruff               # dev dependency group
uv add --group docs sphinx             # other dependency groups
uv add --optional plot matplotlib      # optional extra (for published packages)
uv add -r requirements.txt             # import from requirements file
uv add --dev -r requirements-dev.txt
uv remove numpy
```

### Syncing and Running

```bash
uv sync                  # installs project + dev group (dev is included by default)
uv sync --group docs     # also install another group
uv run pytest
uv run --no-project python script.py
uv tree                  # dependency tree
uv pip list              # installed packages
```

## Standalone Scripts (PEP 723)

For one-off scripts and small utilities, use uv inline script metadata instead of a project.
Don't use this for multi-file projects or distributable libraries.

```python
#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.13"
# dependencies = ["httpx", "typer"]
# ///

import httpx
import typer

app = typer.Typer()

@app.command()
def fetch(url: str):
    """Fetch and display URL content."""
    print(httpx.get(url).text)

if __name__ == "__main__":
    app()
```

```bash
uv add --script script.py rich    # add dependencies to the script header
uv lock --script script.py        # optional: lock for reproducibility (script.py.lock)
uv run script.py                  # or: chmod +x script.py && ./script.py
```

## Error Handling

If pixi or uv is missing (`command -v pixi` / `command -v uv`), **do not fall back to pip**.
Ask the user how to proceed, offering:

1. Install pixi: `curl -fsSL https://pixi.sh/install.sh | bash`
2. Install uv: `curl -LsSf https://astral.sh/uv/install.sh | sh`
3. A different approach

If a pixi environment is missing, run `pixi install` (or `pixi install --environment dev`).

## When NOT to Use This Skill

- Installing system packages (apt, brew, etc.)
- Docker container setup
- Installing Python interpreters (`uv python install`)
- Global tool installation (`uv tool install`, `uvx`, or `pixi global`)
