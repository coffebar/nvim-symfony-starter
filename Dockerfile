FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

# Prerequisites for add-apt-repository and sudo
RUN apt-get update && apt-get install -y \
  software-properties-common \
  sudo \
  zsh \
  && rm -rf /var/lib/apt/lists/* \
  && printf '#!/bin/sh\nexit 0\n' > /usr/bin/snap && chmod +x /usr/bin/snap

# Create a regular user with sudo access (simulates real setup)
# Pre-set zsh as shell so setup.sh skips chsh (which fails in Docker due to PAM)
RUN useradd -m -s /usr/bin/zsh testuser \
  && echo "testuser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/testuser

ENV SHELL=/usr/bin/zsh

USER testuser
WORKDIR /home/testuser/nvim-symfony-starter

COPY --chown=testuser:testuser . .

RUN bash setup.sh

# Verify key binaries are available
RUN . "$HOME/.config/shell/path.sh" && \
  nvim --version | head -1 && \
  php --version | head -1 && \
  composer --version && \
  gopls version && \
  lua-language-server --version && \
  stylua --version && \
  prettier --version && \
  which intelephense && \
  pyright --version && \
  which bash-language-server && \
  tree-sitter --version && \
  echo "=== All binaries OK ==="
