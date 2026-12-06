FROM pytorch/pytorch:2.15.0-cuda13.2-cudnn9-runtime
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update -y && \
	apt-get install -y curl git vim less wget libgl1-mesa-dev libglib2.0-0 && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/
ENV UV_SYSTEM_PYTHON=1 \
    UV_BREAK_SYSTEM_PACKAGES=1 \
    UV_LINK_MODE=copy

WORKDIR /app
# Copy only requirements.txt first so the deps layer stays cached when only ComfyUI's code changes
COPY ComfyUI/requirements.txt /app/requirements.txt
# Pin the base image's CUDA builds of torch/torchvision so uv cannot replace them with builds from PyPI
RUN uv pip freeze | grep -E '^(torch|torchvision)==' > /app/constraints.txt && \
    cat /app/constraints.txt && \
    uv pip install --no-cache -r /app/requirements.txt -c /app/constraints.txt

COPY ComfyUI /app/ComfyUI
