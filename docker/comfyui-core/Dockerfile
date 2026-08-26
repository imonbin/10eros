# Base image note:
# The originally requested tag
#   runpod/pytorch:2.4.0-py3.11-cuda12.8.0-devel-ubuntu22.04
# does not exist on Docker Hub (verified against the full runpod/pytorch tag
# list, which uses a different naming scheme, e.g. "1.1.0-cu1281-torch280-ubuntu2204").
# Substituted with the closest real match (CUDA 12.8.1 / torch 2.8.0 / Ubuntu 22.04).
# Re-verify against the base image actually running on the target RunPod pod
# before building, and adjust the tag below if needed:
#   docker manifest inspect runpod/pytorch:<tag>
FROM runpod/pytorch:1.1.0-cu1281-torch280-ubuntu2204

WORKDIR /workspace/runpod-slim

COPY ComfyUI /workspace/runpod-slim/ComfyUI

RUN cd /workspace/runpod-slim/ComfyUI && \
    python3 -m venv .venv-cu128 && \
    /workspace/runpod-slim/ComfyUI/.venv-cu128/bin/pip install --upgrade pip && \
    /workspace/runpod-slim/ComfyUI/.venv-cu128/bin/pip install -r requirements.txt

RUN for dir in /workspace/runpod-slim/ComfyUI/custom_nodes/*/; do \
      if [ -f "$dir/requirements.txt" ]; then \
        /workspace/runpod-slim/ComfyUI/.venv-cu128/bin/pip install -r "$dir/requirements.txt"; \
      fi \
    done

RUN mkdir -p /workspace/runpod-slim/ComfyUI/models

COPY start_comfyui.sh /start_comfyui.sh
RUN chmod +x /start_comfyui.sh

EXPOSE 8188
CMD ["/start_comfyui.sh"]
