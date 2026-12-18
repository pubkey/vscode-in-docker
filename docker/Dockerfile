# Multi-stage build: the independent downloads (node, flutter, python tools,
# vscode extensions) each run in their own stage. BuildKit builds them in
# parallel, and each one keeps its own cache, so changing one of them does
# not rebuild the others. Only the final results are copied into the
# runtime image, so no tarballs or build tooling end up in it.

ARG UBUNTU_VERSION=26.10
ARG NODE_VERSION=26.15.0
ARG NODE_SHA256=8cca2e7a67e8e7d21ba7929638b18c5ad1c77a3229c1105b687dd1522b7c3fc6
ARG FLUTTER_VERSION=3.50.3
ARG FLUTTER_SHA256=2e33e549e2dc61593bad95296ca55da2bae072c2d84e9c010d80a982037364ce
ARG FIREFOX_VERSION=162.0.1
ARG FIREFOX_SHA256=0bba1f8c3c0187f1a1fff7de07ff4eb25a6524eb8ed2de8d638a2eed1e310d1a
# Chromium build from Google's official build archive, at the branch point of
# Chromium 159. Google publishes no checksums for it, the sha256 is of the
# downloaded file. Pick a revision from
# https://commondatastorage.googleapis.com/chromium-browser-snapshots/index.html?prefix=Linux_x64/
ARG CHROMIUM_REVISION=1739897
ARG CHROMIUM_SHA256=1e91cc79f03fdc3ee88ec41d83916363486f54196cf7d5dffedad4b6574537fa
ARG VSCODE_VERSION=1.151.0-1797318014

# The container user. run.bash sets these to the owner of your workspace so
# that vscode can write to the mounted folders.
ARG USER_UID=1000
ARG USER_GID=1000

##
## base: shared by all stages
##
FROM ubuntu:${UBUNTU_VERSION} AS base
ARG DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
# keep downloaded .deb files in the BuildKit cache mount instead of deleting them
RUN rm -f /etc/apt/apt.conf.d/docker-clean \
 && echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl gpg libatomic1 xz-utils

##
## node + global npm tools
##
FROM base AS node
ARG NODE_VERSION
ARG NODE_SHA256
RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" -o /tmp/node.tar.xz \
 && echo "${NODE_SHA256}  /tmp/node.tar.xz" | sha256sum -c - \
 && tar -C /usr/local --strip-components 1 -xJf /tmp/node.tar.xz \
 && rm /tmp/node.tar.xz
RUN --mount=type=cache,target=/root/.npm \
    npm install -g npm@12.2.3 \
 && npm install -g n@12.0.0 eslint@10.17.0 typescript@7.0.2 deno@2.9.9 \
 && deno --version

##
## flutter (with its bundled dart sdk)
##
FROM base AS flutter
ARG FLUTTER_VERSION
ARG FLUTTER_SHA256
RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" -o /tmp/flutter.tar.xz \
 && echo "${FLUTTER_SHA256}  /tmp/flutter.tar.xz" | sha256sum -c - \
 && tar --no-same-owner -C /opt -xJf /tmp/flutter.tar.xz \
 && rm /tmp/flutter.tar.xz

##
## firefox (the ubuntu package is only a snap stub that cannot run in docker)
##
FROM base AS firefox
ARG FIREFOX_VERSION
ARG FIREFOX_SHA256
RUN curl -fsSL "https://ftp.mozilla.org/pub/firefox/releases/${FIREFOX_VERSION}/linux-x86_64/en-US/firefox-${FIREFOX_VERSION}.tar.xz" -o /tmp/firefox.tar.xz \
 && echo "${FIREFOX_SHA256}  /tmp/firefox.tar.xz" | sha256sum -c - \
 && tar -C /opt -xJf /tmp/firefox.tar.xz \
 && rm /tmp/firefox.tar.xz

##
## chromium (the ubuntu package is only a snap stub that cannot run in docker)
##
FROM base AS chromium
ARG DEBIAN_FRONTEND=noninteractive
ARG CHROMIUM_REVISION
ARG CHROMIUM_SHA256
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
 && apt-get install -y --no-install-recommends unzip
RUN curl -fsSL "https://commondatastorage.googleapis.com/chromium-browser-snapshots/Linux_x64/${CHROMIUM_REVISION}/chrome-linux.zip" -o /tmp/chromium.zip \
 && echo "${CHROMIUM_SHA256}  /tmp/chromium.zip" | sha256sum -c - \
 && unzip -q /tmp/chromium.zip -d /tmp \
 && mv /tmp/chrome-linux /opt/chromium \
 && rm /tmp/chromium.zip \
 && mv /opt/chromium/chrome_sandbox /opt/chromium/chrome-sandbox

##
## python tools (needed for some vscode plugins like the python formatter)
##
FROM base AS python
ARG DEBIAN_FRONTEND=noninteractive
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-venv
RUN --mount=type=cache,target=/root/.cache/pip \
    python3 -m venv /opt/python-tools \
 && /opt/python-tools/bin/pip install pylint==4.2.0 autopep8==2.3.2

##
## vscode: shared by the extensions stage and the final image
##
FROM base AS vscode
ARG DEBIAN_FRONTEND=noninteractive
ARG VSCODE_VERSION
ARG USER_UID
ARG USER_GID
RUN curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor -o /etc/apt/trusted.gpg.d/microsoft.gpg \
 && echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" > /etc/apt/sources.list.d/vscode.list
# libssl3t64 is needed for extension signature verification
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
 && apt-get install -y libssl3t64 "code=${VSCODE_VERSION}"
# The ubuntu image ships a user "ubuntu" with uid 1000. Remove it so that
# "dev" gets the uid of the host user, otherwise vscode cannot write to the
# mounted /userdata and /workspace folders and does not start.
RUN if id ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi \
 && if getent group "${USER_GID}" >/dev/null; then groupmod -n developers "$(getent group "${USER_GID}" | cut -d: -f1)"; else groupadd -g "${USER_GID}" developers; fi \
 && useradd -m -u "${USER_UID}" -g developers -s /bin/bash dev

##
## vscode extensions
##
FROM vscode AS extensions
USER dev
RUN /usr/bin/code \
    --install-extension dbaeumer.vscode-eslint \
    --install-extension naumovs.color-highlight \
    --install-extension mde.select-highlight-minimap \
    --install-extension eamodio.gitlens \
    --install-extension vscode-icons-team.vscode-icons \
    --install-extension ms-azuretools.vscode-docker \
    --install-extension donjayamanne.githistory \
    --install-extension naumovs.theme-oceanicnext \
    --install-extension pflannery.vscode-versionlens \
    --install-extension rokoroku.vscode-theme-darcula \
    --install-extension xabikos.JavaScriptSnippets \
    --install-extension zhuangtongfa.Material-theme \
    --install-extension octref.vetur \
    --install-extension oderwat.indent-rainbow \
    --install-extension tomoki1207.pdf \
    --install-extension mikebovenlander.formate \
    --install-extension redhat.vscode-yaml \
    --install-extension william-voyek.vscode-nginx \
    --install-extension ms-python.python \
    --install-extension redhat.vscode-xml \
    --install-extension angular.ng-template \
    --install-extension yzhang.markdown-all-in-one \
    --install-extension anthropic.claude-code \
 && /usr/bin/code --list-extensions
# more extensions you may want:
#   denoland.vscode-deno dart-code.dart-code dart-code.flutter

##
## final image
##
FROM vscode
ARG DEBIAN_FRONTEND=noninteractive

# Desktop runtime libraries, fonts (incl. color emoji), keyring, git, python.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
 && apt-get install -y \
    dbus dbus-x11 git gnome-keyring libsecret-1-0 xauth x11-apps xdg-utils \
    libasound2t64 libdbus-glib-1-2 libgtk-3-0 libnss3 libxss1 libxtst6 \
    fonts-liberation fonts-noto-core fonts-noto-color-emoji \
    lsb-release python3 python3-venv unzip zip \
 && mkdir -p /var/run/dbus

# Work around X11 shared memory problems inside docker
RUN cp /usr/lib/x86_64-linux-gnu/libxcb.so.1 /usr/lib/x86_64-linux-gnu/libxcb.so.1.1.0 /usr/share/code/ \
 && sed -i 's/BIG-REQUESTS/_IG-REQUESTS/' /usr/share/code/libxcb.so.1 /usr/share/code/libxcb.so.1.1.0

COPY --from=node /usr/local /usr/local
COPY --from=python /opt/python-tools /opt/python-tools
COPY --from=firefox /opt/firefox /opt/firefox
COPY --from=chromium /opt/chromium /opt/chromium
COPY --from=flutter --chown=dev:developers /opt/flutter /usr/local/flutter
COPY --from=extensions --chown=dev:developers /home/dev/.vscode /home/dev/.vscode

ENV PATH="/opt/python-tools/bin:/usr/local/flutter/bin:${PATH}" \
    BROWSER=/opt/firefox/firefox \
    CLAUDE_CONFIG_DIR=/home/dev/.claude \
    DISPLAY=10.0.75.1:0.0 \
    USER=dev

RUN ln -s /usr/local/bin/node /usr/bin/nodejs \
 && ln -s /opt/firefox/firefox /usr/local/bin/firefox \
 && chown root:root /opt/chromium/chrome-sandbox && chmod 4755 /opt/chromium/chrome-sandbox \
 && ln -s /opt/chromium/chrome /usr/local/bin/chromium \
 && ln -s /opt/chromium/chrome /usr/local/bin/chromium-browser \
 && npm completion >> /etc/bash.bashrc \
 && setpriv --reuid=dev --regid=developers --init-groups env HOME=/home/dev sh -c 'flutter --version && dart --version'

WORKDIR /workspace

COPY entrypoint.bash /usr/bin/entrypoint.bash
ENTRYPOINT ["/bin/bash", "/usr/bin/entrypoint.bash"]
