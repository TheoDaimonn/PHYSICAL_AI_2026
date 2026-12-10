#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(cd ../../../work && pwd)"
nvidia-smi -L
cpu="$work/venv/bin/python"
gpu="$work/cuda-venv"
[[ -x "$gpu/bin/python" ]] || "$cpu" -m venv "$gpu"
sitepkg() { "$1" -c 'import sysconfig; print(sysconfig.get_path("purelib"))'; }
sitepkg "$cpu" > "$(sitepkg "$gpu/bin/python")/course.pth"
if ! "$gpu/bin/python" -c 'import torch; assert torch.cuda.is_available()'; then
    "$gpu/bin/python" -m pip install --ignore-installed --index-url https://download.pytorch.org/whl/cu126 torch==2.7.1 torchvision==0.22.1
fi
export MUJOCO_GL=egl PYOPENGL_PLATFORM=egl
export LD_LIBRARY_PATH="$work/ffcodec:${LD_LIBRARY_PATH:-}"
"$gpu/bin/python" - <<'PY'
import torch
from OpenGL import GL
from physical_ai.env import ManipulationEnv
assert torch.ones(8, device='cuda').sum().item() == 8
print('CUDA:', torch.cuda.get_device_name())
with ManipulationEnv('ur5e','cup_plate') as env:
    env.reset(seed=60000)
    env.render()
    renderer=GL.glGetString(GL.GL_RENDERER)
    print('EGL:', renderer)
    assert renderer and b'nvidia' in renderer.lower()
PY
r=runs/ur5e/cup_plate
dest="$r/evaluation-cuda"
mkdir -p "$dest"
for spec in proprio:locked_test-0 robust:locked_test-1 proprio-25:base expert-ppo:base; do
    model="${spec%:*}"; scene="${spec#*:}"; name="$model-$scene-60000"
    kind=bc; ck="$r/$model/best.ts"; args=()
    if [[ "$model" == expert-ppo ]]; then kind=rl; ck="$r/ppo/experts/ur5e/cup_plate/last.zip"; name=expert-ppo-60000; fi
    if [[ "$scene" != base ]]; then args=(--parameters "$r/scenes/$scene.json"); fi
    if [[ -f "$dest/$name.json" || -f "$r/evaluation/$name.json" ]]; then continue; fi
    "$gpu/bin/python" -m physical_ai.evaluate --robot ur5e --task cup_plate --device cuda --kind "$kind" --checkpoint "$ck" --seed 60000 --episodes 50 --resume --out "$dest/$name.json" "${args[@]}"
done
