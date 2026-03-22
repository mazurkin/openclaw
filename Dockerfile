FROM ubuntu:22.04
USER root

# docker environment
ENV DEBIAN_FRONTEND=noninteractive

# linux packages, folders and the user
RUN apt-get update \
 && apt-get install -y --no-install-recommends wget time bind9-utils nano gnuplot screen locales xz-utils \
 && apt-get install -y --no-install-recommends python3 openjdk-17-jdk make \
 && apt-get install -y --no-install-recommends git gh \
 && apt-get install -y --no-install-recommends jq gawk sed \
 && apt-get clean \
 && rm -rf "/var/lib/apt/lists/*" \
 && locale-gen "en_US.UTF-8" \
 && groupadd --gid 1000 agent \
 && useradd --uid 1000 --gid 1000 agent

# node.js
ARG NODE_VERSION=24.14.0
RUN mkdir -p "/opt/nodejs" \
 && wget -qc -O - "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" | tar -xJv -C "/opt/nodejs" \
 && ln -sfT "/opt/nodejs/node-v${NODE_VERSION}-linux-x64" "/opt/nodejs/default" \
 && update-alternatives --install "/usr/local/bin/node"     "node"     "/opt/nodejs/default/bin/node"     1000 \
 && update-alternatives --install "/usr/local/bin/corepack" "corepack" "/opt/nodejs/default/bin/corepack" 1000 \
 && update-alternatives --install "/usr/local/bin/npm"      "npm"      "/opt/nodejs/default/bin/npm"      1000 \
 && update-alternatives --install "/usr/local/bin/npx"      "npx"      "/opt/nodejs/default/bin/npx"      1000

# timezone and locale
ENV TZ="America/New_York"
ENV LC_ALL="en_US.UTF-8"

# npm global prefix for non-root user
ENV NPM_CONFIG_PREFIX="/home/agent/.npm-global"

# gloabal PATH
ENV PATH="/home/agent/.npm-global/bin:/home/agent/bin:${PATH}"

# user
USER agent

# working folder
WORKDIR "/home/agent/"

# install openclaw as non-root user
ARG OPENCLAW_VERSION=2026.3.13
RUN npm install \
      --loglevel=verbose \
      --dns-result-order=ipv4first \
      --global \
      "openclaw@${OPENCLAW_VERSION}"

# local files
COPY "assets/home/.condarc" "assets/home/.screenrc" "assets/home/.vimrc" "assets/home/.bash_profile" "/home/agent/"

# mutable volumes (the rest of the filesystem is considered as immutable)
VOLUME ["/home/agent"]
VOLUME ["/tmp"]
VOLUME ["/run"]

# command
ENTRYPOINT ["/usr/bin/screen"]

# parameters
CMD []
