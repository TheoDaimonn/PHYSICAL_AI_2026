from __future__ import annotations

import argparse
import csv
from collections import defaultdict
from pathlib import Path
from statistics import mean


def load_rollouts(path):
    groups = defaultdict(dict)
    with path.open(newline="") as stream:
        for row in csv.DictReader(stream):
            name = row.get("condition") or row["experiment"]
            seed = int(row["seed"])
            if seed in groups[name]:
                raise ValueError(f"Duplicate seed {seed} in {name}")
            success = int(row["success"])
            if success not in (0, 1):
                raise ValueError(f"Invalid success flag for seed {seed}")
            groups[name][seed] = success, float(row["reward"])
    return groups


def compare(groups, baseline):
    reference = groups[baseline]
    for name, outcomes in groups.items():
        if outcomes.keys() != reference.keys():
            raise ValueError(f"Initial conditions differ for {name} and {baseline}")
        wins = sum(outcomes[k][0] > reference[k][0] for k in reference)
        losses = sum(outcomes[k][0] < reference[k][0] for k in reference)
        yield {
            "condition": name,
            "episodes": len(reference),
            "successes": sum(value[0] for value in outcomes.values()),
            "gained": wins,
            "lost": losses,
            "delta_success_rate": (wins - losses) / len(reference),
            "mean_reward_difference": mean(outcomes[k][1] - reference[k][1] for k in reference),
        }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Compare PPO outcomes on matched reset seeds.")
    parser.add_argument("rollouts", type=Path)
    parser.add_argument("--baseline", required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    rows = list(compare(load_rollouts(args.rollouts), args.baseline))
    with args.output.open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)
