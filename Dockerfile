# Devcontainer base: PyTorch with CUDA runtime
# See build-all.sh or build-all.ps1 for the supported PyTorch/CUDA pairs.
ARG PYTORCH_VERSION=2.16.0
ARG CUDA_VERSION=13.2
FROM pytorch/pytorch:${PYTORCH_VERSION}-cuda${CUDA_VERSION}-cudnn9-runtime

ARG PYTORCH_VERSION
ARG CUDA_VERSION

# Configure a non-root user that VS Code expects
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=${USER_UID}

# Install sudo, create the user, and grant passwordless sudo
RUN apt-get update \
    && apt-get install -y --no-install-recommends sudo \
    git \
    curl \
    wget \
    ca-certificates \
    cmake \
    build-essential \
    neovim \
    btop \
    tmux \
    unzip \
    openssh-client \
    ffmpeg \
    libsm6 \
    libxext6 \
    libsdl2-dev \
    libsdl2-image-dev \
    libsdl2-mixer-dev \
    libsdl2-ttf-dev \
    # libgl1-mesa-glx \
    && (groupadd --gid ${USER_GID} ${USERNAME} 2>/dev/null || true) \
    && (useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} 2>/dev/null || useradd --gid ${USER_GID} -m -s /bin/bash ${USERNAME} 2>/dev/null || true) \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME} \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python packages
COPY requirements.txt /tmp/requirements.txt
RUN python -c 'from importlib.metadata import version; print("\n".join(f"{name}=={version(name)}" for name in ("torch", "torchvision")))' > /tmp/torch-constraints.txt \
    && python -m pip install --no-cache-dir --break-system-packages -c /tmp/torch-constraints.txt -r /tmp/requirements.txt \
    && python -m pip check \
    && python -c 'import os, torch, torchvision; assert torch.__version__.split("+")[0] == os.environ["PYTORCH_VERSION"], torch.__version__; assert torch.version.cuda == os.environ["CUDA_VERSION"], torch.version.cuda; print(f"PyTorch {torch.__version__}, CUDA {torch.version.cuda}, torchvision {torchvision.__version__}")' \
    && rm /tmp/torch-constraints.txt

# Set a sensible working directory (bind mount will replace it at runtime)
WORKDIR /workspace
