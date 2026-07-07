#!/usr/bin/env python3
"""Compile Warband Module System with Python 3 via lib2to3 cache."""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MS_DIR = ROOT / "source" / "Module_system 1.171"
CACHE = MS_DIR / ".py3cache"

BUILD_ORDER = [
    "process_init.py",
    "process_global_variables.py",
    "process_strings.py",
    "process_skills.py",
    "process_music.py",
    "process_animations.py",
    "process_meshes.py",
    "process_sounds.py",
    "process_skins.py",
    "process_map_icons.py",
    "process_factions.py",
    "process_items.py",
    "process_scenes.py",
    "process_troops.py",
    "process_particle_sys.py",
    "process_scene_props.py",
    "process_tableau_materials.py",
    "process_presentations.py",
    "process_party_tmps.py",
    "process_parties.py",
    "process_quests.py",
    "process_info_pages.py",
    "process_scripts.py",
    "process_mission_tmps.py",
    "process_game_menus.py",
    "process_simple_triggers.py",
    "process_dialogs.py",
    "process_global_variables_unused.py",
    "process_postfx.py",
]


def _patch_py2_compat(text: str) -> str:
    """Apply Python 2→3 fixes before/after lib2to3."""
    text = text.replace("types.StringType", "str")
    text = text.replace("types.IntType", "int")
    text = text.replace("types.ListType", "list")
    text = text.replace("types.LongType", "int")
    text = text.replace("types.FloatType", "float")
    # lib2to3 wrongly maps old StringType checks to bytes
    text = re.sub(r"type\(([^)]+)\)\s*==\s*bytes\b", r"type(\1) == str", text)
    text = text.expandtabs(4)
    text = re.sub(
        r"string\.replace\(([^,]+),\s*([^,]+),\s*([^)]+)\)",
        r"\1.replace(\2,\3)",
        text,
    )
    text = re.sub(r"string\.find\(([^,]+),\s*([^)]+)\)", r"\1.find(\2)", text)
    text = re.sub(r"^(\s*)print\s+([^(\n]+)$", r"\1print(\2)", text, flags=re.MULTILINE)
    return text


def ensure_cache() -> None:
    if CACHE.exists():
        shutil.rmtree(CACHE)
    CACHE.mkdir()
    for src in MS_DIR.glob("*.py"):
        dst = CACHE / src.name
        text = src.read_text(encoding="utf-8", errors="replace")
        dst.write_text(_patch_py2_compat(text), encoding="utf-8")
    subprocess.run(
        [sys.executable, "-m", "lib2to3", "-w", "-n"] + [str(p) for p in sorted(CACHE.glob("*.py"))],
        check=False,
    )
    for dst in CACHE.glob("*.py"):
        text = dst.read_text(encoding="utf-8", errors="replace")
        dst.write_text(_patch_py2_compat(text), encoding="utf-8")


def patch_export(export_dir: Path) -> None:
    rel = export_dir.resolve().as_posix().rstrip("/") + "/"
    for target in (MS_DIR / "module_info.py", CACHE / "module_info.py"):
        if target.exists():
            text = target.read_text(encoding="utf-8")
            text = re.sub(r'^export_dir\s*=.*$', f'export_dir = "{rel}"', text, count=1, flags=re.MULTILINE)
            target.write_text(text, encoding="utf-8")


def run_build(export_dir: Path) -> None:
    export_dir.mkdir(parents=True, exist_ok=True)
    print("Preparing Python 3 cache...")
    ensure_cache()
    patch_export(export_dir)
    env = os.environ.copy()
    env["PYTHONPATH"] = f"{CACHE}{os.pathsep}{MS_DIR}"
    for name in BUILD_ORDER:
        script = CACHE / name
        if not script.exists():
            print(f"  skip: {name}")
            continue
        print(f"  {name}...")
        proc = subprocess.run([sys.executable, str(script)], cwd=str(CACHE), env=env)
        if proc.returncode != 0:
            raise SystemExit(f"Failed: {name}")
    print(f"OK -> {export_dir}")


def patch_module_ini(export_dir: Path, module_display_name: str) -> None:
    ini = export_dir / "module.ini"
    text = ini.read_text(encoding="utf-8", errors="replace") if ini.exists() else "compatible_with_warband_version = 1150\n"
    text = re.sub(
        r"^module_name\s*=.*$",
        f"module_name = {module_display_name}",
        text,
        flags=re.MULTILINE,
    )
    if "module_name" not in text:
        text = f"module_name = {module_display_name}\n" + text
    ini.write_text(text, encoding="utf-8")


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "build" / "sefevi 1.0.0"
    module_display_name = sys.argv[2] if len(sys.argv) > 2 else "Safavi Devleti"
    print(f"Building {module_display_name} -> {out}")
    run_build(out)
    patch_module_ini(out, module_display_name)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
