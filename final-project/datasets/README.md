# Демонстрации UR5e для cup_plate

Собственный PPO-эксперт собрал 100 обучающих и 20 валидационных эпизодов на исходной сцене. Ещё 100 обучающих и 20 валидационных эпизодов собраны на изменённых сценах. Каждый архив содержит отдельный каталог LeRobot с видео, действиями и метаданными эпизодов.

Из каталога final-project выполните:

```bash
(cd datasets && sha256sum -c SHA256SUMS)
mkdir -p data/ur5e/cup_plate
for archive in datasets/*.zip; do
    unzip -o "$archive" -d data/ur5e/cup_plate
done
```
