# Usage: ./push-all.ps1 <version>
param(
    [Parameter(Mandatory=$true)]
    [string]$Version
)

if ($Version -cnotmatch '^[A-Za-z0-9_][A-Za-z0-9_.-]{0,112}$') {
    throw "Version must be a valid Docker tag prefix of at most 113 characters."
}

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed with exit code $LASTEXITCODE"
    }
}

$Image = "afitaitrec/afitaitrec"
$Suffixes = @("", "-cuda12.8", "-cuda12.6")

foreach ($Suffix in $Suffixes) {
    Invoke-Docker image inspect "${Image}:latest-torch${Suffix}" | Out-Null
}

foreach ($Suffix in $Suffixes) {
    Invoke-Docker tag "${Image}:latest-torch${Suffix}" "${Image}:${Version}-torch${Suffix}"
}

foreach ($Suffix in $Suffixes) {
    Invoke-Docker push "${Image}:${Version}-torch${Suffix}"
    Invoke-Docker push "${Image}:latest-torch${Suffix}"
}

Write-Host "All images pushed successfully!"
