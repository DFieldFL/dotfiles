#!/bin/bash

set -euo pipefail

brew update
brew install wget git gh zsh zinit tmux tpm zoxide eza bat fzf btop tig jesseduffield/lazygit/lazygit k9s neovim diff-so-fancy starship pipx devcontainer

# OS-specific packages: a package that doesn't exist on this OS would fail the whole install above
if [[ "$(uname)" == "Darwin" ]]; then
    brew install gpg-suite-no-mail pinentry-mac
else
    brew install gnupg
fi
