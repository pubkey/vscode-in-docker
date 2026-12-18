#!/usr/bin/env bash
set -euo pipefail

echo "# Starting vs-code-in-docker.."

SCRIPTPATH="$(dirname "$(readlink -e "$0")")"
echo "# SCRIPTPATH: ${SCRIPTPATH}"

# shellcheck source=config.bash
source "${SCRIPTPATH}/config.bash"

# throw if workspace-folder not set
if [[ -z "${WORKSPACE:-}" || "${WORKSPACE}" == "/" ]]; then
    echo "# Please set your workspace-folder at the config.bash" >&2
    exit 1
fi
if [[ ! -d "${WORKSPACE}" ]]; then
    echo "# Workspace-folder does not exist: ${WORKSPACE}" >&2
    exit 1
fi
echo "# Workspace-folder: ${WORKSPACE}"

MODULENAME="vscode"
USERDATA="${SCRIPTPATH}/userdata"
# Claude Code login and settings (~/.claude in the container), kept across runs.
CLAUDEDATA="${SCRIPTPATH}/claude"

# vscode inside the container runs with the uid/gid of the workspace owner,
# so it can write to the workspace and the userdata folder.
USER_UID="$(stat -c %u "${WORKSPACE}")"
USER_GID="$(stat -c %g "${WORKSPACE}")"
if [[ "${USER_UID}" == "0" ]]; then
    echo "# The workspace-folder is owned by root. Use a folder owned by your normal user." >&2
    exit 1
fi
echo "# Running vscode with uid ${USER_UID} and gid ${USER_GID}"

mkdir -p "${USERDATA}" "${CLAUDEDATA}"
chmod 700 "${CLAUDEDATA}"
# clear logs
echo "# clear logs"
rm -rf "${USERDATA}/logs"
# make sure the container user can write its settings (e.g. after a run as root)
for dir in "${USERDATA}" "${CLAUDEDATA}"; do
    if [[ "$(stat -c %u "${dir}")" != "${USER_UID}" && "$(id -u)" == "0" ]]; then
        chown -R "${USER_UID}:${USER_GID}" "${dir}"
    fi
done

# install docker if not done before
echo "# try install docker if not exists"
if command -v docker >/dev/null; then
    echo "# docker exists: wont install"
else
    echo "# docker not exists: i will install"
    curl -fsSL https://get.docker.com/ | sh
fi

echo "# delete old container"
docker rm -f "${MODULENAME}" >/dev/null 2>&1 || true

# Build the image. BuildKit builds the independent stages in parallel and
# reuses its cache, so only the first run takes long.
echo "# building image"
# With the containerd image store, docker gzips every layer of the image,
# which takes minutes for an image of this size. zstd is about twice as fast.
OUTPUT_ARGS=(-t "${MODULENAME}")
if docker info --format '{{range .DriverStatus}}{{index . 1}} {{end}}' 2>/dev/null | grep -q 'io.containerd.snapshotter'; then
    OUTPUT_ARGS=(--output "type=image,name=docker.io/library/${MODULENAME}:latest,compression=zstd,force-compression=true")
fi
DOCKER_BUILDKIT=1 docker build \
    --build-arg "USER_UID=${USER_UID}" \
    --build-arg "USER_GID=${USER_GID}" \
    "${OUTPUT_ARGS[@]}" \
    "${SCRIPTPATH}/docker"

# Allow local (non-network) clients, like the container, to use the X server.
# It is revoked again when vscode is closed.
if command -v xhost >/dev/null; then
    echo "# allow local connections to the X server"
    xhost +local: >/dev/null
    trap 'echo "# disallow local connections to the X server"; xhost -local: >/dev/null' EXIT
else
    echo "# xhost not found, the X server must already allow local connections"
fi

DBUS_ARGS=()
if [[ -S /var/run/dbus/system_bus_socket ]]; then
    DBUS_ARGS=(-v /var/run/dbus/system_bus_socket:/var/run/dbus/system_bus_socket)
fi

echo "# start container"
echo "IMPORTANT: DONT close this terminal or vscode will close"

docker run --name "${MODULENAME}" \
    --rm \
    --init \
    --privileged \
    -v "${WORKSPACE}:/workspace" \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    "${DBUS_ARGS[@]}" \
    -v /dev/shm:/dev/shm \
    -e "DISPLAY=${DISPLAY}" \
    -v "${USERDATA}:/userdata:Z" \
    -v "${CLAUDEDATA}:/home/dev/.claude:Z" \
    "${MODULENAME}"
