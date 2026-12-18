# vscode in docker
This is a docker-container with the [vscode](https://code.visualstudio.com/)-editor.

## Why you should use this?

* You can commit your vs-code settings and plugins and share them on different devices
* You always have your dependencies installed inside the container
* You can be sure that vs-code cannot access any unwanted files on your device
* You can limit the internet-access to ensure no data will be send to microsoft

## Install
1. `git clone https://github.com/pubkey/vscode-in-docker.git`
2. `cd vscode-in-docker`
3. Edit the `config.bash` and include your workspace-folder
4. `sudo bash run.bash`
5. (The first run takes a few minutes to build the image, later runs start almost instantly.)

VS Code runs inside the container with the user and group id of the owner of your workspace folder, so it can write to your files and to `userdata/`.
If you change the owner of your workspace, `run.bash` rebuilds the image with the new ids.

If VS Code does not open, the reason is printed in the terminal that runs `run.bash`.

To remove the container and its image, run `sudo bash clear.bash`. Your workspace and user data are kept.

## Claude Code

The [Claude Code](https://code.claude.com/) extension is installed in VS Code.
Its whole data folder `/home/dev/.claude/` in the container is mapped to the `claude/` folder of this repository, so your login, settings and session history are kept when the container is restarted or rebuilt.

`claude/` is in `.gitignore`, except `claude/settings.json` and `claude/CLAUDE.md`, which you can commit to share them across devices. Your login (`claude/.credentials.json`) is never committed.

## Browsers

Firefox (the default browser, `$BROWSER`) and Chromium (`chromium`) are installed in the container, for example to open sign-in pages or to test your web apps.

## ( optional to start the container without root )
6. `sudo usermod -a -G docker alice` // replace alice with your username
7. logout of your user session, then log back in


