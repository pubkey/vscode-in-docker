#!/usr/bin/env bash
set -euo pipefail

# Lists the vscode versions available in Microsoft's apt repository, so you
# can pick one for VSCODE_VERSION in docker/Dockerfile.

curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
  | gpg --dearmor \
  | sudo tee /etc/apt/trusted.gpg.d/microsoft.gpg >/dev/null
echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" \
  | sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null

sudo apt-get update

# show available vscode versions
apt-cache policy code
