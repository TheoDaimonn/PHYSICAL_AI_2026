# Практика 3. Управление по изображению

Среда, тесты, сцена и стартовый эксперт взяты из [шаблона Практикума](https://git.sourcecraft.dev/practicum/ap-physiclaai-3.git) на коммите ac5cd20a16693c60f4f2a32442ea7b2aba625b3d. Реализация обучения и сбора демонстраций использует код из репозитория L0ckR, указанного в корневом README.

Из этой папки в окружении с зависимостями requirements.txt:

```bash
python -m pytest -q
python inference.py --checkpoint checkpoints/rl_expert.pt --model rl --episodes 50 --seed 999
python collect_data.py --checkpoint checkpoints/rl_expert.pt --num_episodes 1000 --only_success --seed 42 --format lerobot --save_dir dataset/train
python collect_data.py --checkpoint checkpoints/rl_expert.pt --num_episodes 200 --only_success --seed 100 --format lerobot --save_dir dataset/val
python train_bc.py --train_dir dataset/train --eval_dir dataset/val --exp_name rgb --epochs 100 --batch_size 64
python inference.py --checkpoint logs/rgb/checkpoints/best.pt --model bc --episodes 50 --seed 999
```

Локальная проверка среды, записи датасета, шага обучения и инференса прошла 10 тестов.

В локальной оценке выданный RL-эксперт доставил куб в 48 из 50 эпизодов (seed 999, 96%). Журнал — в evidence/rl-seed999.txt.
