"""Replay EM148 with a user-supplied 2.1.25 headless engine in a new directory."""
import argparse
import csv
import gzip
import hashlib
import json
import shutil
import statistics
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
TOOLS = REPO / "tests"


def profile(args, variant, label, fixture, shuttles=None):
    target = args.output / label
    mods = target / "mods"
    mods.mkdir(parents=True)
    (target / "saves").mkdir()
    mod = getattr(args, variant)
    if mod.is_dir():
        (mods / "ElectrifiedMainline").symlink_to(mod, target_is_directory=True)
    else:
        (mods / mod.name).symlink_to(mod)
    info = json.loads((fixture / "info.json").read_text())
    qa = mods / (info["name"] + "_" + info["version"])
    shutil.copytree(fixture, qa)
    if shuttles is not None:
        settings = qa / "settings.lua"
        settings.write_text(settings.read_text().replace("default_value=1,", f"default_value={shuttles},"))
    enabled = {"base", "ElectrifiedMainline", info["name"]}
    names = sorted(enabled | {"quality", "space-age", "elevated-rails", "recycler"})
    (mods / "mod-list.json").write_text(json.dumps({"mods": [
        {"name": name, "enabled": name in enabled} for name in names
    ]}))
    config = target / "config.ini"
    config.write_text(f"[path]\nread-data={args.engine.parents[2]}/data\nwrite-data={target}\n")
    return target, [str(args.engine), "--config", str(config), "--mod-directory", str(mods), "--threads", "1"], info["name"]


def functional(args):
    groups = [(HERE / "fixture", [
        ("audit", None), ("visual", None), ("visual", "warm"), ("isolation", None),
        ("paid", None), ("paid", "observe"), ("paid", "dark"), ("robot", None),
        ("scale-current", None), ("train-current", "train"), ("parallel-stations", None),
        ("train-exchange", None), ("train-same-terminal", None), ("train-lifecycle", None),
        *(("onboard", mode) for mode in ("empty", "cap", "outage", "couple", "priority")),
    ]), (TOOLS / "em087k-fault-qa", [("native", mode) for mode in ("direct", "cross", "switch", "cross-switch")]),
        (TOOLS / "em088-train-energy/suite/em-mixed-outposts-qa_0.0.1",
         [("native", mode) for mode in ("limit", "empty", "buffer", "battery", "mixed", "ring", "solar", "reverse")])]
    for fixture, cases in groups:
        for scenario, argument in cases:
            label = "-".join(filter(None, (fixture.name, scenario, argument)))
            path, command, name = profile(args, "candidate", label, fixture)
            if scenario == "onboard":
                # Obtain the matching native property tree before changing one QA setting.
                subprocess.run(command + ["--create", str(path / "saves/initialize.zip")],
                               stdout=subprocess.DEVNULL, check=True)
                settings = path / "mods/mod-settings.dat"
                tree = settings.read_bytes()
                key = b"em128-charge-at-standstill" + bytes.fromhex("050001000000000576616c7565010000")
                if tree.count(key) != 1:
                    raise ValueError("Unexpected native setting structure")
                settings.write_bytes(tree.replace(key, key[:-1] + bytes([1])))
            command += ["--test-scenario", f"{name}/{scenario}", "--test-ticks", "4800"]
            if argument:
                command += ["--test-arg", argument]
            log = path / "stdout.log"
            with log.open("w") as stream:
                subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT, check=True)
            if "Test passed at tick" not in log.read_text():
                raise RuntimeError(f"No native PASS in {log}")
            print(label, "PASS", flush=True)


def benchmark(args):
    for n in (1, 10, 50, 100):
        for phase in ("idle", "moving"):
            save = args.saves / "benchmark" / str(n) / (phase + ".zip")
            digest = hashlib.sha256(save.read_bytes()).hexdigest()
            for index, variant in enumerate(("baseline", "candidate", "candidate", "baseline")):
                label = f"{n}-{phase}-{index}-{variant}"
                path, cmd, _ = profile(args, variant, label, HERE / "fixture", n)
                output = subprocess.check_output(cmd + ["--benchmark", str(save), "--benchmark-ticks", "1200",
                                                        "--benchmark-runs", "1", "--benchmark-verbose", "all"],
                                                 stderr=subprocess.STDOUT, text=True)
                with gzip.open(path / "stdout.log.gz", "wt") as stream:
                    stream.write(output)
                lines = output.splitlines()
                rows = list(csv.DictReader(line for line in lines if line.startswith("tick,timestamp,")
                                           or (line.startswith("t") and line[1:2].isdigit() and "," in line)))
                movement = [line for line in lines if "[EM148 shuttle]" in line]
                expected = f"moving={n if phase == 'moving' else 0} "
                correct = (any if phase == "moving" else all)(expected in line for line in movement)
                if len(rows) != 1200 or not movement or not correct:
                    raise RuntimeError(f"Invalid workload in {label}")
                result = {"save_sha256": digest, "case": label}
                for key in ("wholeUpdate", "scriptUpdate"):
                    times = sorted(int(row[key]) / 1e6 for row in rows)
                    result[key] = {"mean": statistics.mean(times), "p95": times[1139], "p99": times[1187],
                                   "max": times[-1], "over_budget": sum(t > 1000 / 60 for t in times)}
                with (args.output / "results.jsonl").open("a") as stream:
                    print(json.dumps(result), file=stream)
                print(label, flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suite", choices=["functional", "benchmark"])
    for name in ("engine", "candidate", "output", "baseline", "saves"):
        parser.add_argument("--" + name, type=lambda s: Path(s).resolve(), required=name in ("engine", "candidate", "output"))
    args = parser.parse_args()
    version = subprocess.check_output([str(args.engine), "--version"], text=True)
    if "2.1.25 (build 88022" not in version:
        parser.error("Expected Factorio 2.1.25 build 88022")
    if args.suite == "benchmark" and not (args.saves and args.baseline):
        parser.error("benchmark requires --saves and --baseline")
    args.output.mkdir(parents=True, exist_ok=False)
    (functional if args.suite == "functional" else benchmark)(args)
