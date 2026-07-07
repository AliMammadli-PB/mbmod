# Contributing

Thanks for helping improve **Safavi Devleti** (mbmod)!

## Setup

1. Clone the repo and install [Mount & Blade: Warband](https://store.steampowered.com/app/48700/Mount__Blade_Warband/).
2. Install **Python 3.10+** (build script) and optionally **Python 2.7** (full Module System compile).
3. Run `.\build.ps1 -NoBump` from the repo root.

## What to change

- Game logic: `source/Module_system 1.171/module_*.py`
- Build pipeline: `build.ps1`, `source/scripts/py3_build.py`
- Deploy: `deploy-admin.ps1`

Do not commit `build/` or `.py3cache/` — they are generated locally.

## Pull requests

1. Fork → branch from `main`
2. Describe what you changed and how you tested in-game
3. If you fix scripts/menus, confirm `scripts.txt` is complete (not ~50 bytes)

## Bug reports

Open a [GitHub Issue](https://github.com/AliMammadli-PB/mbmod/issues) with:

- Mod folder name (e.g. `sefevi 1.0.1`)
- Steps to reproduce
- RGL / crash message if any
- Whether you used Python 3 build or Python 2.7 full build
