# Практика 2. Параметры PPO

Из этой папки в окружении практики 1 выполните:

```bash
python run_experiment.py baseline --source ../practice-1/course
python run_experiment.py half_iterations --source ../practice-1/course
python run_experiment.py baseline_151 --baseline-iters 151 --source ../practice-1/course
python run_experiment.py no_target_reward --baseline-iters 151 --terminal-guard --source ../practice-1/course
```

Первая пара меняет бюджет обучения, вторая проверяет влияние награды за попадание в цель при равном бюджете. Оценка использует десять эпизодов с начальным seed 42. Результаты каждого прогона записываются в experiments.
