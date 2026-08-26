#!/bin/bash
set -e

if [ -d "/workspace/models_volume" ]; then
  rm -rf /workspace/runpod-slim/ComfyUI/models
  ln -s /workspace/models_volume /workspace/runpod-slim/ComfyUI/models
fi

cd /workspace/runpod-slim/ComfyUI
exec /workspace/runpod-slim/ComfyUI/.venv-cu128/bin/python main.py --listen 0.0.0.0
