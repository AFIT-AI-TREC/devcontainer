# Purpose
This repository builds PyTorch development images for machine learning research on Windows or Linux.

Most users should `docker pull` the image rather than build. Images available at:

[Docker Hub afitaitrec/afitaitrec](https://hub.docker.com/r/afitaitrec/afitaitrec)

# Usage
The host machine should have Docker installed with 100GB+ free disk space. Optionally, VSCode should be installed to use as a 'devcontainer'. 

In order to use this Docker setup, several options are presented. The simplest option would be to use VSCode. (pending release approval) with internet access, the .devcontainer folder can be placed in any folder that is open in VSCode as so:

1. Move the `.devcontainer` into the root of a directory or repo and open that folder as the workspace in VSCode (F1 - File: Open Folder in command palette). 
2. When the prompt pops up, choose "Reopen in Container" on the bottom right. If the popup is missed, click the blue `"><"` button on the bottom left of VSCode and choose "Reopen in Container". VS Code will mount and open the workspace at its default container location.

GPU access requires a compatible NVIDIA GPU and Docker configured for NVIDIA GPU support. To run without GPU support, remove `"--gpus", "all"` from the dev container's `runArgs`. Linux X11 forwarding is optional; the configuration contains an example that can be enabled when a host X server is available.

The container configures Ruff for Python linting and format-on-save, with an 88-character line length. Project Ruff configuration can override these editor defaults. It also installs Better Todo Tree, an independent fork of Todo Tree. After rebuilding an existing dev container, disable or uninstall its old Black Formatter, Flake8, and Todo Tree extensions to avoid duplicate diagnostics or views. Container Tools requires VS Code 1.109 or newer.

## Build and publish

The scripts build the following Linux images from official PyTorch runtime images:

| Image tag | PyTorch | CUDA |
| --- | --- | --- |
| `latest-torch` | 2.16.0 | 13.2 |
| `latest-torch-cuda12.8` | 2.11.0 | 12.8 |
| `latest-torch-cuda12.6` | 2.14.1 | 12.6 |

CUDA 12.6 uses the newest PyTorch image published for that CUDA version. It still requires a compatible NVIDIA driver and GPU architecture; the CUDA version alone does not guarantee support for every older GPU.
The current CUDA 12.6 build reports compiled support for `sm_50`, `sm_60`, `sm_70`, `sm_75`, `sm_80`, `sm_86`, and `sm_90`; check your GPU's compute capability before choosing it.

On Linux, build and then publish with:

```sh
bash build-all.sh
docker login
bash push-all.sh 1.4
```

On Windows, run `./build-all.ps1` and `./push-all.ps1 1.4` in PowerShell instead. Publishing requires Docker Hub write access and updates both the `latest-*` tags and corresponding versioned tags, such as `1.4-torch-cuda12.6`. Use a new version for each release. Scripts stop on Docker errors; a failed push can still leave some tags published.

The build preserves the PyTorch and torchvision versions from each base image while installing [requirements.txt](requirements.txt). The additional packages are not pinned, so rebuilding later can produce different dependencies.

To check GPU access after building, replace the tag as needed and run:

```sh
docker run --rm --gpus all --entrypoint python afitaitrec/afitaitrec:latest-torch \
  -c 'import torch; assert torch.cuda.is_available(); print(torch.cuda.get_device_name(0)); print(torch.ones(1, device="cuda"))'
```
If the image fails to run or load the devcontainer due to a GPU issue, ensure NVIDIA Container Toolkit is installed

### NVIDIA Container Toolkit Installation
1. Follow the installation steps here https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
2. Configure Docker and restart it with the following commands:
```sh
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```
3. Test that GPUs are reachable in the container:
```sh
docker run --rm --gpus all --entrypoint nvidia-smi afitaitrec/afitaitrec:latest-torch
```