#!/bin/bash
set -euo pipefail

if [[ $# -ne 1 || ! $1 =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,112}$ ]]; then
  echo "Usage: $0 <version> (valid Docker tag prefix, up to 113 characters)" >&2
  exit 1
fi

version=$1
image=afitaitrec/afitaitrec
suffixes=("" "-cuda12.8" "-cuda12.6")

for suffix in "${suffixes[@]}"; do
  docker image inspect "$image:latest-torch$suffix" >/dev/null
done

for suffix in "${suffixes[@]}"; do
  docker tag "$image:latest-torch$suffix" "$image:$version-torch$suffix"
done

for suffix in "${suffixes[@]}"; do
  docker push "$image:$version-torch$suffix"
  docker push "$image:latest-torch$suffix"
done

echo "All images pushed successfully!"
