#!/usr/bin/env bash

set -euo pipefail

container=$(docker container ls -a --filter 'name=^/vscode$' --format '{{.Names}}')
if [[ -n "$container" ]]; then
    docker container rm -f vscode
else
    echo "Container vscode does not exist."
fi

image=$(docker image ls --filter 'reference=vscode:latest' --format '{{.ID}}')
if [[ -n "$image" ]]; then
    docker image rm vscode
else
    echo "Image vscode does not exist."
fi
