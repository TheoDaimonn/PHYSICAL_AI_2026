#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$root"
mode="${1:-all}"
case "$mode" in
    all|--train-only|--eval-only) ;;
    *) echo "Usage: bash run_kaggle.sh [--train-only|--eval-only]" >&2; exit 2 ;;
esac
bash "$root/bootstrap.sh"
source "$root/activate_panda.sh"
export PYTHONPATH="$root/course${PYTHONPATH:+:$PYTHONPATH}"
export PYTHONUNBUFFERED=1
if [[ "$mode" != --eval-only ]]; then
    if [[ -f logs/my_first_run/model_1000.pt ]]; then
        echo "Используется готовый чекпоинт итерации 1000."
    elif [[ -f logs/my_first_run/model_400.pt ]]; then
        "$PANDA_PYTHON" resume_ppo.py 2>&1 | tee -a practice1-train-resumed.log
    elif [[ ! -d logs/my_first_run ]]; then
        "$PANDA_PYTHON" course/train.py --exp_name my_first_run --max_iters 1001 --num_envs 4096 --seed 1 \
            2>&1 | tee practice1-train.log
    else
        echo "Обнаружен незавершённый прогон без model_400.pt. Сохраните его перед новым обучением." >&2
        exit 1
    fi
fi
if [[ "$mode" != --train-only ]]; then
    run=logs/my_first_run
    for iteration in 500 1000; do
        "$PANDA_PYTHON" course/inference.py --checkpoint "$run/model_$iteration.pt" \
            --device cuda:0 --episodes 3 --seed 42 --record "$run/video_iter$iteration.mp4" \
            2>&1 | tee "practice1-iter$iteration.log"
    done
    "$PANDA_PYTHON" assess_robustness.py "$run/model_1000.pt" \
        2>&1 | tee practice1-robustness.log
fi
