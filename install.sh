#!/bin/bash

# Stop on the first failure so a broken step is visible instead of silently cascading
set -eo pipefail

PACKAGE_MANAGER="NONE"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
PROCESSOR_ARCH="$(uname -m)"

echo "Setting up dotfiles"
if [ -d ~/.config ]; then
    echo "Backing up ~/.config to ~/.config.bak"
    cp -r ~/.config ~/.config.bak
fi
if [ -f ~/.zshrc ]; then
    echo "Backing up ~/.zshrc to ~/.zshrc.bak"
    cp ~/.zshrc ~/.zshrc.bak
fi
if [ -f ~/.gitconfig ]; then
    echo "Backing up ~/.gitconfig to ~/.gitconfig.bak"
    cp ~/.gitconfig ~/.gitconfig.bak
fi
if [ -f ~/.claude/settings.json ]; then
    echo "Backing up ~/.claude/settings.json to ~/.claude/settings.json.bak"
    cp ~/.claude/settings.json ~/.claude/settings.json.bak
fi

cp -rf "$SCRIPT_DIR/.config" ~/
cp -f "$SCRIPT_DIR/.zshrc" ~/.zshrc
cp -f "$SCRIPT_DIR/.gitconfig" ~/.gitconfig
cp -f "$SCRIPT_DIR/.tigrc" ~/.tigrc
mkdir -p ~/.claude
cp -f "$SCRIPT_DIR/.claude/settings.json" ~/.claude/settings.json

# Determine Package Manager based on OS and Processor arch
if [[ "$(uname)" == "Linux" ]]; then
    if [[ $PROCESSOR_ARCH == "x86_64" ]]; then
        PACKAGE_MANAGER="BREW_LINUX"
    elif [[ $PROCESSOR_ARCH == "arm64" ]]; then
        PACKAGE_MANAGER="NIX_LINUX"
    fi
elif [[ "$(uname)" == "Darwin" ]]; then
    PACKAGE_MANAGER="BREW_MACOS"
fi

# Install Package Manager
if [[ $PACKAGE_MANAGER == "BREW_LINUX" ]]; then
    echo "Install linux homebrew package manager"
    if [[ ! -d /home/linuxbrew ]]; then
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    $SCRIPT_DIR/install_scripts/homebrew_packages.sh
fi

if [[ $PACKAGE_MANAGER == "BREW_MACOS" ]]; then
    echo "Install macos homebrew package manager"
    if [[ ! -d /opt/homebrew ]]; then
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv)"
    $SCRIPT_DIR/install_scripts/homebrew_packages.sh
fi

if [[ $PACKAGE_MANAGER == "NIX_LINUX" ]]; then
    echo "Install linux nix package manager"
    sh <(curl -L https://nixos.org/nix/install) --daemon
    $SCRIPT_DIR/install_scripts/nix_packages.sh
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

if command -v pipx &>/dev/null; then
    pipx install argcomplete
else
    echo "WARN: pipx not found, skipping argcomplete install" >&2
fi

echo "Defaulting shell to zshell"
ZSH_PATH="$(which zsh)"
echo "$ZSH_PATH"
# chsh only accepts shells listed in /etc/shells; brew's zsh isn't there by default
if ! grep -qxF "$ZSH_PATH" /etc/shells; then
    echo "Adding $ZSH_PATH to /etc/shells"
    echo "$ZSH_PATH" | sudo tee -a /etc/shells >/dev/null
fi
sudo chsh -s "$ZSH_PATH" "$(whoami)"

echo "To complete installation by restarting the terminal with zshell..."
echo "Edit .gitconfig to include your email"
echo "Load tmux using command 'tmx' and 'prefix + I' to install plugins..."
