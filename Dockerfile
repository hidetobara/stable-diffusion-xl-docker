FROM pytorch/pytorch:2.7.1-cuda12.8-cudnn9-runtime
#FROM pytorch/pytorch:2.4.1-cuda12.4-cudnn9-runtime
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update -y && \
	apt-get install -y curl python3-pip git vim less wget libgl1-mesa-dev libglib2.0-0 && \
	apt-get clean && \
	rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN pip3 install \
    comfyui-frontend-package==1.48.6 \
    comfyui-workflow-templates==0.11.31 \
    comfyui-embedded-docs==0.5.9 \
    torchsde \
    numpy>=1.25.0 \
    einops \
    transformers>=4.50.3 \
    tokenizers>=0.13.3 \
    sentencepiece \
    safetensors>=0.4.2 \
    aiohttp>=3.11.8 \
    yarl>=1.18.0 \
    pyyaml \
    Pillow \
    scipy \
    tqdm \
    psutil \
    alembic \
    SQLAlchemy>=2.0.0 \
    filelock \
    av>=16.0.0 \
    comfy-kitchen==0.2.26 \
    comfy-aimdo==0.4.13 \
    requests \
    simpleeval>=1.0.0 \
    blake3 \
    kornia>=0.7.1 \
    spandrel \
    pydantic~=2.0 \
    pydantic-settings~=2.0 \
    PyOpenGL>=3.1.8 \
    comfy-angle
    
COPY ComfyUI /app/ComfyUI
