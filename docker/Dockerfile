FROM ubuntu:26.10

# https://github.com/cmiles74/docker-vscode
# https://hub.docker.com/r/joengenduvel/docker-vscode/dockerfile

ENV DISPLAY=10.0.75.1:0.0
ARG DEBIAN_FRONTEND=noninteractive

##
## ubuntu stuff
##

RUN apt-get update \
 && apt-get upgrade -y \
 && apt-get install -y curl apt-transport-https libgtk2.0-0 libxss1 libasound2t64 xauth x11-apps dbus git gpg libx11-xcb-dev wget libatk1.0-0 libc6 libcairo2 libcups2 libdbus-1-3 libexpat1 libfontconfig1 libgcc1 libgdk-pixbuf-2.0-0 libglib2.0-0 libgtk-3-0 libnspr4 libpango-1.0-0 libpangocairo-1.0-0 libstdc++6 libx11-6 libx11-xcb1 libxcb1 libxcomposite1 libxcursor1 libxdamage1 libxext6 libxfixes3 libxi6 libxrandr2 libxrender1 libxtst6 ca-certificates fonts-liberation libayatana-appindicator3-1 libnss3 lsb-release xdg-utils

RUN mkdir /var/run/dbus

# install firefox
RUN apt-get install firefox -y
RUN apt-get install --no-install-recommends firefox
ENV BROWSER /usr/bin/firefox

# install nodejs and npm
# https://nodejs.org/en/download/releases/
RUN wget https://nodejs.org/dist/v26.15.0/node-v26.15.0-linux-x64.tar.gz -O /tmp/nodejs.tar.gz
RUN tar -C /usr/local --strip-components 1 -xzf /tmp/nodejs.tar.gz
RUN ls -l /usr/local/bin/node
RUN ls -l /usr/local/bin/npm
RUN ln -s `which node` /usr/bin/nodejs
RUN npm i -g npm
RUN npm install -g n

# npm autocomplete https://docs.npmjs.com/cli/v6/commands/npm-completion
RUN npm completion >> ~/.bashrc

# npm modules
RUN npm install -g eslint
RUN npm install -g typescript

# install python (needed for some vscode plugins like python formater)
RUN apt-get install python3 -y
RUN python3 --version
RUN apt-get update && apt-get install python3-venv -y
RUN python3 -m venv /opt/python-tools \
 && /opt/python-tools/bin/pip install pylint autopep8
ENV PATH="/opt/python-tools/bin:${PATH}"

## install deno cli
RUN apt-get install unzip xz-utils zip -y
RUN npm install -g deno
RUN deno --version

ENV USER=dev
ENV GROUP=developers
RUN groupadd $GROUP && useradd -m -G $GROUP $USER

# install flutter and its bundled Dart SDK
# @link https://docs.flutter.dev/get-started/install/linux
RUN wget -q https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.3-stable.tar.xz -O /tmp/flutter_linux.tar.xz \
 && mkdir /usr/local/flutter && chown $USER:$GROUP /usr/local/flutter \
 && su $USER -s /bin/sh -c 'tar --no-same-owner -C /usr/local -xf /tmp/flutter_linux.tar.xz' \
 && rm /tmp/flutter_linux.tar.xz
ENV PATH="/usr/local/flutter/bin:${PATH}"


# install flat plat theme
# TODO I had to comment this out because it broke scolling inside of the vscode editor
#RUN wget 'https://github.com/nana-4/Flat-Plat/releases/download/3.20.20160404/Flat-Plat-3.20.20160404.tar.gz'
#RUN tar -xf Flat-Plat*
#RUN mv Flat-Plat /usr/share/themes
#RUN rm Flat-Plat*gz
#RUN mv /usr/share/themes/Default /usr/share/themes/Default.bak
#RUN ln -s /usr/share/themes/Flat-Plat /usr/share/themes/Default

##
## /ubuntu stuff
##

##
## vscode stuff
##

RUN curl https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg \
  && mv microsoft.gpg /etc/apt/trusted.gpg.d/microsoft.gpg \
  && sh -c 'echo "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" > /etc/apt/sources.list.d/vscode.list'

# show available vscode versions
RUN echo "vs-code versions:" && apt-cache policy code

## Install vscode and the OpenSSL 3 library needed for extension signature verification
RUN apt-get update && apt-get install -y libssl3t64 code=1.151.0-1797318014 \
  && apt-get install -f

RUN cp /usr/lib/x86_64-linux-gnu/libxcb.so.1 /usr/share/code/ \
  && cp /usr/lib/x86_64-linux-gnu/libxcb.so.1.1.0 /usr/share/code/ \
  && sed -i 's/BIG-REQUESTS/_IG-REQUESTS/' /usr/share/code/libxcb.so.1 \
  && sed -i 's/BIG-REQUESTS/_IG-REQUESTS/' /usr/share/code/libxcb.so.1.1.0

# change user so vscode does not run as root
USER $USER

RUN flutter --version && dart --version

# vscode-extensions
RUN /usr/bin/code --install-extension dbaeumer.vscode-eslint
RUN /usr/bin/code --install-extension naumovs.color-highlight
RUN /usr/bin/code --install-extension mde.select-highlight-minimap
RUN /usr/bin/code --install-extension eamodio.gitlens
RUN /usr/bin/code --install-extension vscode-icons-team.vscode-icons
RUN /usr/bin/code --install-extension ms-azuretools.vscode-docker
RUN /usr/bin/code --install-extension donjayamanne.githistory
RUN /usr/bin/code --install-extension naumovs.theme-oceanicnext
RUN /usr/bin/code --install-extension pflannery.vscode-versionlens
RUN /usr/bin/code --install-extension rokoroku.vscode-theme-darcula
RUN /usr/bin/code --install-extension xabikos.JavaScriptSnippets
RUN /usr/bin/code --install-extension zhuangtongfa.Material-theme
RUN /usr/bin/code --install-extension octref.vetur
RUN /usr/bin/code --install-extension oderwat.indent-rainbow
RUN /usr/bin/code --install-extension tomoki1207.pdf
RUN /usr/bin/code --install-extension mikebovenlander.formate
RUN /usr/bin/code --install-extension redhat.vscode-yaml
RUN /usr/bin/code --install-extension william-voyek.vscode-nginx
RUN /usr/bin/code --install-extension ms-python.python
RUN /usr/bin/code --install-extension redhat.vscode-xml
RUN /usr/bin/code --install-extension angular.ng-template
RUN /usr/bin/code --install-extension yzhang.markdown-all-in-one
RUN /usr/bin/code --install-extension anthropic.claude-code

# RUN /usr/bin/code --install-extension denoland.vscode-deno
# RUN /usr/bin/code --install-extension dart-code.dart-code
# RUN /usr/bin/code --install-extension dart-code.flutter

RUN /usr/bin/code --list-extensions

USER root


##
## /vscode stuff
##


# BUGFIXES

# https://github.com/angular-fullstack/generator-angular-fullstack/issues/1538
RUN apt-get install xdg-utils --fix-missing -y

# fixes broken delete of files
# RUN apt-get update && apt-get install gvfs-bin -y


# https://www.codegrepper.com/code-examples/shell/Writing+login+information+to+the+keychain+failed+with+error+%27The+name+org.freedesktop.secrets+was+not+provided+by
RUN apt-get install gnome-keyring -y
RUN apt-get install libsecret-1-dev -y


WORKDIR /workspace

COPY entrypoint.bash /usr/bin/entrypoint.bash
ENTRYPOINT /bin/bash /usr/bin/entrypoint.bash
