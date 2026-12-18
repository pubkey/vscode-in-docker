#!/usr/bin/env bash
set -euo pipefail

echo "##################################"
echo "####### ENTRYPOINT.bash ##########"
echo "##################################"

# FIX https://stackoverflow.com/questions/50142049/enospc-no-space-left-on-device-nodejs
# Only possible in a --privileged container; don't fail without it.
echo "# fix: no space left on device"
if echo 524288 > /proc/sys/fs/inotify/max_user_watches 2>/dev/null; then
    echo "# Max user watches: $(cat /proc/sys/fs/inotify/max_user_watches)"
else
    echo "# could not raise inotify max_user_watches (container not privileged?)"
fi

# Fail early with a clear message instead of vscode silently exiting.
for dir in /userdata /workspace "${CLAUDE_CONFIG_DIR}"; do
    if ! setpriv --reuid="${USER}" --regid=developers --init-groups test -w "${dir}"; then
        echo "# ERROR: user ${USER} (uid $(id -u "${USER}")) cannot write to ${dir}." >&2
        echo "# Owner of ${dir}: uid $(stat -c %u "${dir}"). Rebuild the image with run.bash so the uids match." >&2
        exit 1
    fi
done

echo "# start vscode as ${USER}"
# exec: vscode becomes the main process and receives docker's stop signals.
# --verbose keeps it in the foreground and prints its log to `docker logs vscode`.
exec setpriv --reuid="${USER}" --regid=developers --init-groups \
    env HOME="/home/${USER}" \
    /usr/bin/code --verbose --user-data-dir /userdata
