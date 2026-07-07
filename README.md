# Safavi Devleti — Mount & Blade: Warband Mod

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Open-source total conversion patch for **Mount & Blade: Warband** featuring the **Safavid State** (Şəfəvi Dövləti), Shah Ismail I, Qizilbash troops, a neutral **Trade City**, **bank (14% weekly interest)**, and **workshop (daily income)**.

**Repository:** [github.com/AliMammadli-PB/mbmod](https://github.com/AliMammadli-PB/mbmod)

## Features

| Feature | Description |
|---------|-------------|
| Kingdom | **Safavid State** (replaces Sarranids, green banner) |
| Ruler | **Shah Ismail I** |
| Lords | Mirza Hussein, Durmish Khan, Hussein Beg, Mirza Tahmasp, etc. |
| Capital | **Tabriz** (formerly Shariz) |
| Troops | Qizilbash-themed unit tree |
| Trade City | Neutral settlement near Tabriz — no owner, 1000 neutral garrison |
| Bank | Deposit denars, **14% weekly interest** |
| Workshop | Buy for 50,000 denars, collect **daily income** |

## Requirements

1. A legal copy of **Mount & Blade: Warband** (Steam / GOG)
2. **Python 3.10+** for the build script
3. Optional: **Python 2.7** for full Module System compile (recommended for bank/workshop menus)

## Quick start

```powershell
git clone https://github.com/AliMammadli-PB/mbmod.git
cd mbmod
.\build.ps1 -NoBump
```

This copies Warband `Native` assets (if installed), compiles Safavi patches, and outputs:

```
build\sefevi 1.0.x\
```

Launcher display name: **Safavi Devleti**  
Modules folder name: **sefevi X.Y.Z** (version bumps on each build)

### Deploy to game

**Option A:** Run `deploy-admin.bat` as Administrator.

**Option B:** Copy manually:

```
build\sefevi 1.0.x\  →  C:\Program Files (x86)\Mount Blade Warband\Modules\sefevi 1.0.x\
```

## Versioning

| Field | Format | Example |
|-------|--------|---------|
| Modules folder | `sefevi X.Y.Z` | `sefevi 1.0.1` |
| Launcher name | `Safavi Devleti` | fixed |
| `VERSION` file | semver | `1.0.0` → `1.0.1` on build |

Each `.\build.ps1` run increments the patch version. Old `sefevi *` folders are removed after deploy.

## Trade City (in-game)

1. Go to **Trade City** near Tabriz on the map
2. Enter → **Trade City** hub menu
3. **Bank** — deposit 1000 / 5000 / 10000 denars, withdraw anytime
4. **Workshop** — buy for 50,000, collect daily income
5. **Trade** — market and craftsmen

## Full build (Python 2.7)

For complete script/menu export:

1. Download [Warband Module System 1.171](http://download.taleworlds.com/mb_warband_module_system_1171.zip)
2. Install Python 2.7
3. Set `export_dir` in `source/Module_system 1.171/module_info.py` to your `build/sefevi X.Y.Z/` folder
4. Run `build_module.bat` as Administrator
5. Copy Native assets (Texture, SceneObj, etc.) from your Warband install if needed

## Project structure

```
├── VERSION
├── README.md
├── LICENSE
├── CONTRIBUTING.md
├── build.ps1
├── deploy-admin.ps1 / .bat
├── source/
│   ├── Module_system 1.171/   ← Safavi patches (module_*.py)
│   └── scripts/
│       └── py3_build.py       ← Python 3 compiler wrapper
└── build/                     ← generated (gitignored)
```

## Known issues

- Python 3 build may fail on some processors; use Python 2.7 full build if you see RGL errors or truncated `scripts.txt` (< 100 KB).
- `build.ps1` and `deploy-admin.ps1` abort if `scripts.txt` looks incomplete.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and PRs welcome on GitHub Issues.

## Legal

Safavi mod source is [MIT licensed](LICENSE). Mount & Blade: Warband and the TaleWorlds Module System are © TaleWorlds Entertainment. You must own the game to build and play this mod. Do not redistribute Warband Native assets.

## Test checklist

- [ ] **Safavi Devleti** appears in launcher
- [ ] Kingdom name: Safavid State / Şəfəvi Dövləti
- [ ] Capital: Tabriz
- [ ] Ruler: Shah Ismail I
- [ ] Trade City near Tabriz, neutral, ~1000 garrison
- [ ] Bank and workshop menus work (full Python 2.7 build)
