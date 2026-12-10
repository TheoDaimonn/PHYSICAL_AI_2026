"""Continue the local PPO curriculum toward ordinary episode starts."""
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "runs/ur5e/cup_plate"
TARGET = ["--robot", "ur5e", "--task", "cup_plate"]

def run(module, *args):
    subprocess.run([sys.executable, "-m", "physical_ai." + module, *TARGET, *map(str, args)], cwd=ROOT, check=True)

def main():
    checkpoint = OUT / "ppo/experts/ur5e/cup_plate/last.zip"
    for phase in (25, 20, 15, 10, 5, 0):
        dest = OUT / "recovery" / f"phase-{phase:02d}"
        result = dest / "development.json"
        if not (dest / "last.zip").exists():
            run("rl", "--resume", checkpoint, "--out", dest, "--total-steps", 120000,
                "--n-envs", 6, "--n-steps", 512, "--learning-rate", 0.00015,
                "--ent-coef", 0.0001, "--bounded-policy", "--use-sde", "--max-steps", 400,
                "--curriculum-bank", "assets/reset_states/ur5e_cup_plate_source_df07fc965843",
                "--curriculum-phase", phase, "--normal-fraction", 0.15)
        checkpoint = dest / "last.zip"
        if not result.exists():
            run("evaluate", "--kind", "rl", "--checkpoint", checkpoint, "--out", result,
                "--episodes", 50, "--seed", 50000)
        score = json.loads(result.read_text())["successes"]
        print("Phase", phase, "normal reset successes", score, "/50", flush=True)
        if score >= 40:
            (OUT / "selected-expert.json").write_text(json.dumps({
                "path": str(checkpoint.relative_to(ROOT)), "development_successes": score,
                "selection_runtime": "local CPU, extended curriculum"
            }, indent=2))
            return
    raise RuntimeError("Extended curriculum exhausted without reaching 40/50")

if __name__ == "__main__":
    main()
