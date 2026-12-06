# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A thin Docker wrapper for running [ComfyUI](https://github.com/comfyanonymous/ComfyUI) (SDXL / Flux, etc.) on an NVIDIA GPU. The repo itself only holds `Dockerfile`, `compose.yml`, `setup/download.sh`, and placeholder directories. There is no application code, test suite, or linter of its own.

`ComfyUI/` is a separate upstream git clone. It is gitignored here and copied into the image at build time (`COPY ComfyUI /app/ComfyUI`). Changes inside `ComfyUI/` belong to that upstream repo, not this one. It has its own `AGENTS.md`/`README.md` if you need to work on ComfyUI internals.

## Commands

```bash
# One-time: fetch ComfyUI next to the Dockerfile
git clone https://github.com/comfyanonymous/ComfyUI.git

# Build the image (re-run after updating ComfyUI/, since the code is baked in)
docker compose build sdxl

# Interactive shell in the container (port 8188 published)
docker compose run --rm --service-ports sdxl /bin/bash

# Run ComfyUI on the "ryzen27" host (serves http://<host>:8188)
docker compose --profile ryzen27 up
```

## Architecture / things to know

- **Compose profiles are per host machine.** `sdxl` (profile `ryzen37`) mounts the repo's local `./models` and `./output`. `sdxl_ryzen27` (profile `ryzen27`) inherits from it through a YAML anchor but mounts `/data/share/models` and `/data/share/output` from the host. Both mount `./custom_nodes`. Without `--profile`, `docker compose up` starts nothing.
- **Only ComfyUI's code is in the image.** Models, outputs, and custom nodes come from bind mounts at `/app/ComfyUI/{models,output,custom_nodes}`. The `models/*/put_*_here` files are just placeholders that keep the directory layout ComfyUI expects.
- **Python deps are pinned by hand in the `Dockerfile`, which mirrors `ComfyUI/requirements.txt`** (minus `torch`/`torchvision`, which come from the `pytorch/pytorch` CUDA base image). After pulling a newer ComfyUI, diff `ComfyUI/requirements.txt` against the `pip3 install` list and update the pins (e.g. `comfyui-frontend-package`, `comfyui-workflow-templates`, `comfy-kitchen`, `comfy-aimdo`, `av`). Otherwise ComfyUI may fail at startup or warn about an outdated frontend.
- **`setup/download.sh`** fetches the SDXL base/VAE and ControlNet weights with `wget -nc` and clones ComfyUI-Manager into `custom_nodes/`. Its `wget` targets are `/app/models/...`, but the compose mounts are at `/app/ComfyUI/models/`, so check the paths before relying on it.
- `.gitignore` excludes weight files (`*.safetensors`, `*.ckpt`, `*.pt`, `*.pth`), `*.yaml`, and `*.png`. Never commit models or generated images.
