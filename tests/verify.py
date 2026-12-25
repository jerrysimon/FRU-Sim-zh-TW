"""Run the Windows release against a temporary save and an instrumented copy of the game."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
TESTS = ROOT / "tests"
OLD = """[settings]
p2_lr_strat=0
p3_ur_strat=0
p3_sa_strat=1
p4_dd_strat=2
p4_ct_strat=0
p4_ct_am_strat=1
[waymarks]
active="preset_2"
"""
OLD_CONTROLS = """[settings]
mouse_sens=1.2
[keybinds]
ab1_sprint=81
"""
P5_OLD = """[settings]
selected_seq=5
tw_pf_defaults=1
p2_lr_strat=0
p3_sa_strat=1
p4_ct_strat=2
[waymarks]
active="preset_2"
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("upstream_zip", type=Path)
    suites = parser.add_mutually_exclusive_group()
    suites.add_argument("--lifecycle", action="store_true", help="Check early exits and crystal hit messages")
    suites.add_argument("--darklit", action="store_true", help="Test P4-1 Darklit Dragonsong")
    suites.add_argument("--pandora", action="store_true", help="Test P5 strategies, routes and assignments")
    suites.add_argument("--movement", action="store_true", help="Test keyboard rebinding and legacy controls")
    parser.add_argument("--full", action="store_true", help="Exercise every target or route in the suite")
    parser.add_argument("--fps", type=int, choices=[30, 60, 120], default=60)
    args = parser.parse_args()
    suite = "darklit" if args.darklit else "crystallize"
    if args.lifecycle:
        suite = "lifecycle"
    elif args.pandora:
        suite = "pandora"
    elif args.movement:
        suite = "movement"
    with tempfile.TemporaryDirectory(prefix=f"fru-{suite}-") as tmp:
        stage = Path(tmp)
        for filename in ("manifest.json", "override.cfg", "場標12.json", "使用說明.md",
                         "GLOSSARY.md", "build.py"):
            shutil.copyfile(ROOT / filename, stage / filename)
        shutil.copytree(ROOT / "patch", stage / "patch")
        hook = stage / "patch/scripts/autoload/global.gd"
        with hook.open("a", encoding="utf8", newline="\n") as script:
            script.write("\nfunc _ready():\n\tqa_run.call_deferred()\n\n")
            script.write((TESTS / "headless.gd").read_text(encoding="utf8") + "\n")
            script.write((TESTS / f"{suite}.gd").read_text(encoding="utf8"))
        game = stage / "game"
        subprocess.run([sys.executable, "-X", "utf8", str(stage / "build.py"),
                        str(args.upstream_zip.resolve()), "--out", str(game)], check=True)
        modes = ("manual", "resist", "matrix") if suite == "crystallize" else (suite,)
        if args.movement:
            modes = ("movement", "movement_reload")
        for mode in modes:
            profile = stage / ("movement" if args.movement else mode)
            folder = profile / "Waju Sims TC"
            folder.mkdir(parents=True, exist_ok=mode == "movement_reload")
            if mode == "manual":
                (folder / "fru_config.cfg").write_text(OLD, encoding="ascii")
            elif mode == "movement":
                (folder / "config.cfg").write_text(OLD_CONTROLS, encoding="ascii")
            elif mode == "pandora":
                (folder / "fru_config.cfg").write_text(P5_OLD, encoding="ascii")
            env = dict(os.environ, APPDATA=str(profile), LOCALAPPDATA=str(profile),
                       CT_MODE=mode, CT_N="64" if args.full else "8",
                       CT_OFFSET="0", CT_FPS=str(args.fps))
            if args.darklit:
                env["DD_FULL"] = "1" if args.full else "0"
            if args.pandora:
                env["P5_FULL"] = "1" if args.full else "0"
            fps = args.fps if mode in ("matrix", "darklit", "pandora", "movement", "movement_reload") else 60
            frame_limit = 600 if args.lifecycle else fps * 70 * 65
            if args.movement:
                frame_limit = 3000
            if args.pandora:
                frame_limit = fps * (8000 if args.full else 600)
            proc = subprocess.run([str(game / "fru-sim.exe"), "--headless", "--fixed-fps",
                                   str(fps), "--quit-after", str(frame_limit)],
                                  cwd=game, env=env, timeout=1800, capture_output=True,
                                  encoding="utf8", errors="replace",
                                  creationflags=subprocess.CREATE_NO_WINDOW)
            output = proc.stdout + proc.stderr
            problems = ("ERROR:", "leaked at exit", "still in use at exit")
            if args.pandora:
                problems += ("CastBar Error",)
            if (proc.returncode or "QA DONE []" not in proc.stdout
                    or any(problem in output for problem in problems)):
                print(proc.stdout, proc.stderr, sep="\n")
                raise SystemExit(f"{mode} failed")
            if args.darklit:
                for line in proc.stdout.splitlines():
                    if line.startswith("P4-1 "):
                        print(line)
            print(f"{mode} passed ({fps} FPS)", flush=True)


if __name__ == "__main__":
    main()
