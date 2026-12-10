# Практика 2. Параметры PPO

Из этой папки в окружении практики 1 выполните:

```bash
python run_experiment.py baseline --source ../practice-1/course
python run_experiment.py half_iterations --source ../practice-1/course
python run_experiment.py baseline_151 --baseline-iters 151 --source ../practice-1/course
python run_experiment.py no_target_reward --baseline-iters 151 --terminal-guard --source ../practice-1/course
```

Первая пара меняет бюджет обучения, вторая проверяет влияние награды за попадание в цель при равном бюджете. Оценка использует десять эпизодов с начальным seed 42. Результаты каждого прогона записываются в experiments.

В evidence/reference-rollouts.csv — исходные эпизоды из L0ckR/PHYSICAL_AI_2026; в evidence/paired-comparison.csv — независимый пересчёт разностей по одинаковым seed скриптом practice-1/compare_rollouts.py. Столбцы gained и lost показывают, в скольких парных эпизодах изменилась успешность относительно baseline.
