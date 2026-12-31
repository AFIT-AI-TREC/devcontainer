function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "Building PyTorch 2.16.0 / CUDA 13.2 image (latest-torch)..."
Invoke-Docker build -t afitaitrec/afitaitrec:latest-torch --build-arg PYTORCH_VERSION=2.16.0 --build-arg CUDA_VERSION=13.2 $PSScriptRoot

Write-Host "Building PyTorch 2.11.0 / CUDA 12.8 image..."
Invoke-Docker build -t afitaitrec/afitaitrec:latest-torch-cuda12.8 --build-arg PYTORCH_VERSION=2.11.0 --build-arg CUDA_VERSION=12.8 $PSScriptRoot

Write-Host "Building PyTorch 2.14.1 / CUDA 12.6 image..."
Invoke-Docker build -t afitaitrec/afitaitrec:latest-torch-cuda12.6 --build-arg PYTORCH_VERSION=2.14.1 --build-arg CUDA_VERSION=12.6 $PSScriptRoot

Write-Host "All images built successfully!"
