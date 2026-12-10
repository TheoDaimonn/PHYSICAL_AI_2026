# Практика 1. PPO для Franka Panda

Исходный симулятор и обучение находятся в course. В окружении с CUDA, где установлены зависимости из bootstrap.sh, запустите в этой папке:

```bash
python course/train.py --exp_name my_first_run --max_iters 1001 --num_envs 4096 --seed 1
PYTHONPATH=course python assess_robustness.py logs/my_first_run/model_1000.pt --device cuda:0
```

Скрипт оценки меняет начальное положение куба и шум наблюдений. Для каждого условия сохраняет результаты десяти эпизодов.

В evidence/reference-rollouts.csv — исходные эпизоды из L0ckR/PHYSICAL_AI_2026; в evidence/paired-comparison.csv — независимый пересчёт разностей по одинаковым seed скриптом practice-1/compare_rollouts.py. Столбцы gained и lost показывают, в скольких парных эпизодах изменилась успешность относительно in_domain.
