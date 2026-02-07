#!/bin/bash
set -euo pipefail

# Neovim Symfony Starter - Setup Script for Ubuntu LTS
# Installs dependencies for the neovim configuration.
# Review before running.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SHELL_PATH_FILE="$HOME/.config/shell/path.sh"

# Add Neovim unstable PPA (required for Neovim 0.11+)
sudo add-apt-repository -y ppa:neovim-ppa/unstable
sudo apt update

# System packages
sudo apt install -y \
	alacritty \
	fd-find \
	golang-go \
	htop \
	keepassxc \
	neovim \
	npm \
	openssh-client \
	php-amqp \
	php-bcmath \
	php-cli \
	php-curl \
	php-intl \
	php-mbstring \
	php-mysql \
	php-pgsql \
	php-sqlite3 \
	php-xdebug \
	php-xml \
	php-zip \
	python3-autopep8 \
	python3-venv \
	ripgrep \
	rsync \
	thunar \
	tmux \
	unzip \
	wget \
	wl-clipboard \
	zsh \
	git

# Install snap packages
# Browser – sandboxed is good
sudo snap install chromium firefox

# Email client
sudo snap install thunderbird

# Python IDE
#sudo snap install pycharm-community --classic

# API client, document viewer
sudo snap install postman okular

# Code editor
sudo snap install code --classic

# Install Composer to ~/.local/bin
if ! command -v composer &> /dev/null; then
	echo "Installing Composer..."
	EXPECTED_CHECKSUM="$(php -r 'copy("https://composer.github.io/installer.sig", "php://stdout");')"
	php -r "copy('https://getcomposer.org/installer', '/tmp/composer-setup.php');"
	ACTUAL_CHECKSUM="$(php -r "echo hash_file('sha384', '/tmp/composer-setup.php');")"
	if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]; then
		echo 'ERROR: Composer installer checksum mismatch' >&2
		rm /tmp/composer-setup.php
		exit 1
	fi
	mkdir -p "$HOME/.local/bin"
	php /tmp/composer-setup.php --install-dir="$HOME/.local/bin" --filename=composer
	rm /tmp/composer-setup.php
fi

# Set zsh as default shell
if [ "$SHELL" != "$(which zsh)" ]; then
	echo "Setting zsh as default shell..."
	chsh -s "$(which zsh)"
fi

# Create shared PATH config sourced by both zsh and bash
mkdir -p "$HOME/.config/shell"
cat > "$SHELL_PATH_FILE" << 'PATHEOF'
# Shared PATH configuration for nvim tooling
# Sourced from both .zprofile and .profile

if [ -d "$HOME/.local/bin" ]; then
  PATH="$HOME/.local/bin:$PATH"
fi

if [ -d "$HOME/go/bin" ]; then
  PATH="$HOME/go/bin:$PATH"
fi

if [ -d "$HOME/.local/share/lua-language-server/bin" ]; then
  PATH="$HOME/.local/share/lua-language-server/bin:$PATH"
fi
PATHEOF

# Source from .zprofile (zsh login shell)
if [ ! -f "$HOME/.zprofile" ] || ! grep -q "shell/path.sh" "$HOME/.zprofile" 2> /dev/null; then
	echo '' >> "$HOME/.zprofile"
	echo '# Shared PATH for nvim tools' >> "$HOME/.zprofile"
	echo '[ -f "$HOME/.config/shell/path.sh" ] && . "$HOME/.config/shell/path.sh"' >> "$HOME/.zprofile"
fi

# Source from .profile (bash login shell fallback)
if [ ! -f "$HOME/.profile" ] || ! grep -q "shell/path.sh" "$HOME/.profile" 2> /dev/null; then
	echo '' >> "$HOME/.profile"
	echo '# Shared PATH for nvim tools' >> "$HOME/.profile"
	echo '[ -f "$HOME/.config/shell/path.sh" ] && . "$HOME/.config/shell/path.sh"' >> "$HOME/.profile"
fi

# Make PATH available in the current script
. "$SHELL_PATH_FILE"
export PATH

# lua-language-server from GitHub release
LUA_LS_VERSION="3.17.1"
LUA_LS_DIR="$HOME/.local/share/lua-language-server"
if [ ! -d "$LUA_LS_DIR" ]; then
	echo "Installing lua-language-server ${LUA_LS_VERSION}..."
	mkdir -p "$LUA_LS_DIR"
	wget -q "https://github.com/LuaLS/lua-language-server/releases/download/${LUA_LS_VERSION}/lua-language-server-${LUA_LS_VERSION}-linux-x64.tar.gz" -O /tmp/lua-ls.tar.gz
	tar -xzf /tmp/lua-ls.tar.gz -C "$LUA_LS_DIR"
	rm /tmp/lua-ls.tar.gz
fi

# stylua (Lua formatter) to ~/.local/bin
STYLUA_VERSION="2.3.1"
mkdir -p "$HOME/.local/bin"
if ! command -v stylua &> /dev/null; then
	echo "Installing stylua ${STYLUA_VERSION}..."
	wget -q "https://github.com/JohnnyMorganz/StyLua/releases/download/v${STYLUA_VERSION}/stylua-linux-x86_64.zip" -O /tmp/stylua.zip
	unzip -o /tmp/stylua.zip -d "$HOME/.local/bin/"
	rm /tmp/stylua.zip
fi

# Node.js packages (global, no sudo needed with npm prefix)
npm config set prefix "$HOME/.local"
echo "Installing npm global packages..."
npm install -g \
	intelephense \
	pyright \
	bash-language-server \
	prettier \
	@prettier/plugin-php \
	prettier-plugin-nginx \
	prettier-plugin-sh \
	prettier-plugin-ssh-config \
	tree-sitter-cli

# Go tools
echo "Installing gopls..."
go install golang.org/x/tools/gopls@latest

# Create undo directory
mkdir -p "$HOME/.local/state/nvim/undodir"

# Copy neovim config
echo "Copying neovim config..."
mkdir -p "$HOME/.config/nvim"
rsync -rv --delete \
	--exclude lazy-lock.json \
	"$SCRIPT_DIR/.config/nvim/" "$HOME/.config/nvim/"

echo ""
echo "=== Setup complete ==="
echo "Log out and back in (or run 'exec zsh -l') for PATH changes to take effect."
echo "Run 'nvim' to start. Lazy.nvim will install plugins on first launch."
echo "Run ':Lazy sync' inside nvim to install/update all plugins."
