#!/bin/bash
set -euo pipefail

# Neovim Symfony Starter - Setup Script for Ubuntu LTS
# Installs dependencies for the neovim configuration.
# Review before running.

echo "=== Neovim Symfony Starter Setup ==="

# 1. Add Neovim unstable PPA (required for Neovim 0.11+)
sudo add-apt-repository -y ppa:neovim-ppa/unstable
sudo apt update

# 2. System packages
sudo apt install -y \
  neovim \
  golang-go \
  npm \
  fd-find \
  ripgrep \
  xclip \
  python3-venv \
  python3-autopep8 \
  wget \
  unzip \
  git

# 3. lua-language-server from GitHub release
LUA_LS_VERSION="3.13.6"
LUA_LS_DIR="$HOME/.local/share/lua-language-server"
if [ ! -d "$LUA_LS_DIR" ]; then
  echo "Installing lua-language-server ${LUA_LS_VERSION}..."
  mkdir -p "$LUA_LS_DIR"
  wget -q "https://github.com/LuaLS/lua-language-server/releases/download/${LUA_LS_VERSION}/lua-language-server-${LUA_LS_VERSION}-linux-x64.tar.gz" -O /tmp/lua-ls.tar.gz
  tar -xzf /tmp/lua-ls.tar.gz -C "$LUA_LS_DIR"
  rm /tmp/lua-ls.tar.gz
fi

# 4. stylua (Lua formatter) from GitHub release
STYLUA_VERSION="2.0.2"
if ! command -v stylua &> /dev/null; then
  echo "Installing stylua ${STYLUA_VERSION}..."
  wget -q "https://github.com/JohnnyMorganz/StyLua/releases/download/v${STYLUA_VERSION}/stylua-linux-x86_64.zip" -O /tmp/stylua.zip
  sudo unzip -o /tmp/stylua.zip -d /usr/local/bin/
  rm /tmp/stylua.zip
fi

# 5. Add tools to PATH if not already there
PATHS_TO_ADD=(
  "$HOME/.local/share/lua-language-server/bin"
  "$HOME/go/bin"
)
for p in "${PATHS_TO_ADD[@]}"; do
  if [[ ":$PATH:" != *":$p:"* ]]; then
    export PATH="$PATH:$p"
  fi
done

# Persist PATH additions in .bashrc
if ! grep -q "lua-language-server" "$HOME/.bashrc" 2>/dev/null; then
  echo '' >> "$HOME/.bashrc"
  echo '# Neovim tools' >> "$HOME/.bashrc"
  echo 'export PATH="$HOME/.local/share/lua-language-server/bin:$HOME/go/bin:$PATH"' >> "$HOME/.bashrc"
fi

# 6. Node.js packages (global)
echo "Installing npm global packages..."
sudo npm install -g \
  intelephense \
  pyright \
  bash-language-server \
  prettier \
  @prettier/plugin-php \
  prettier-plugin-nginx \
  prettier-plugin-sh \
  prettier-plugin-ssh-config \
  tree-sitter-cli

# 7. Go tools
echo "Installing gopls..."
go install golang.org/x/tools/gopls@latest

# 8. Create undo directory
mkdir -p "$HOME/.local/state/nvim/undodir"

# 9. Copy neovim config
echo "Copying neovim config..."
mkdir -p "$HOME/.config/nvim"
rsync -rv --delete \
  --exclude lazy-lock.json \
  "$(dirname "$0")/.config/nvim/" "$HOME/.config/nvim/"

echo ""
echo "=== Setup complete ==="
echo "Run 'nvim' to start. Lazy.nvim will install plugins on first launch."
echo "Run ':Lazy sync' inside nvim to install/update all plugins."
