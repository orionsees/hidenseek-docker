#!/bin/bash
set -e

export LANG=C.UTF-8
export LC_ALL=C.UTF-8

SENTINEL="/workspace/hidenseek-docker/.setup_done"

# ── Always resolve MuJoCo paths, regardless of whether setup has run before ──
if [ -d "/workspace/hidenseek-docker/mujoco/mjpro150" ]; then
    MUJOCO_BASE="/workspace/hidenseek-docker/mujoco"
elif [ -d "/root/.mujoco/mjpro150" ]; then
    MUJOCO_BASE="/root/.mujoco"
else
    echo "[entrypoint] MuJoCo binaries not found. Expected one of:"
    echo "[entrypoint]   /workspace/hidenseek-docker/mujoco/mjpro150"
    echo "[entrypoint]   /root/.mujoco/mjpro150"
    exit 1
fi

export MUJOCO_PY_MUJOCO_PATH="$MUJOCO_BASE/mjpro150"
export MUJOCO_PY_MJKEY_PATH="$MUJOCO_BASE/mjkey.txt"
export MUJOCO_PY_MJPRO_PATH="$MUJOCO_PY_MUJOCO_PATH"
export LD_LIBRARY_PATH="$MUJOCO_PY_MUJOCO_PATH/bin:${LD_LIBRARY_PATH:-}"

# Ensure /root/.mujoco symlink always exists
if [ "$MUJOCO_BASE" != "/root/.mujoco" ]; then
    mkdir -p /root
    ln -sfn "$MUJOCO_BASE" /root/.mujoco
fi

# ── First-time setup only ──────────────────────────────────────────────────
if [ ! -f "$SENTINEL" ]; then
    echo "[entrypoint] First-time setup — installing packages..."

    echo "[entrypoint] Installing mujoco-py==1.50.1.68..."
    python3.6 -m pip install --no-cache-dir "mujoco-py==1.50.1.68"

    echo "[entrypoint] Installing Baselines dependencies (joblib, zmq)..."
    python3.6 -m pip install --no-cache-dir "joblib==0.14.1" "pyzmq==22.3.0" "zmq==0.0.0"

    echo "[entrypoint] Installing mujoco-worldgen requirements..."
    python3.6 -m pip install -r /workspace/hidenseek-docker/mujoco-worldgen/requirements.txt

    echo "[entrypoint] Installing mujoco-worldgen..."
    python3.6 -m pip install -e /workspace/hidenseek-docker/mujoco-worldgen

    echo "[entrypoint] Installing multi-agent-emergence-environments..."
    python3.6 -m pip install -e /workspace/hidenseek-docker/multi-agent-emergence-environments

    touch "$SENTINEL"
    echo "[entrypoint] Setup complete."
else
    echo "[entrypoint] Already set up, skipping install."
fi

exec "$@"