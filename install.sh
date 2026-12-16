#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        echo "  ok: $dst"
        return
    fi
    rm -rf "$dst"
    ln -s "$src" "$dst"
    echo "  linked: $dst -> $src"
}

echo "==> user binaries"
mkdir -p "$HOME/.local/bin"

echo "==> cleanup"
for stale in "$HOME/.golang.bash" "$HOME/.golang.zsh"; do
    if [ -L "$stale" ] && [ ! -e "$stale" ]; then
        rm "$stale"
        echo "  removed stale symlink: $stale"
    fi
done

echo "==> neovim"
link "$REPO/neovim-minimal" "$HOME/.config/nvim"

echo "==> tmux"
link "$REPO/tmux-config" "$HOME/.config/tmux"

echo "==> aliases"
link "$REPO/aliases/aliases" "$HOME/.aliases"

if ! grep -qF 'source "$HOME/.aliases"' "$HOME/.bashrc" 2>/dev/null; then
    echo '' >> "$HOME/.bashrc"
    echo 'source "$HOME/.aliases"' >> "$HOME/.bashrc"
    echo "  added aliases source to ~/.bashrc"
else
    echo "  aliases already sourced in ~/.bashrc"
fi

if ! grep -qF 'source "$HOME/.aliases"' "$HOME/.zshrc" 2>/dev/null; then
    echo '' >> "$HOME/.zshrc"
    echo 'source "$HOME/.aliases"' >> "$HOME/.zshrc"
    echo "  added aliases source to ~/.zshrc"
else
    echo "  aliases already sourced in ~/.zshrc"
fi

echo "==> env"
link "$REPO/env/env.bash" "$HOME/.env.bash"
link "$REPO/env/env.zsh"  "$HOME/.env.zsh"

if ! grep -qF '.env.bash' "$HOME/.bashrc" 2>/dev/null; then
    echo '' >> "$HOME/.bashrc"
    echo '[ -f "$HOME/.env.bash" ] && source "$HOME/.env.bash"' >> "$HOME/.bashrc"
    echo "  added env source to ~/.bashrc"
else
    echo "  env already sourced in ~/.bashrc"
fi

if ! grep -qF '.env.zsh' "$HOME/.zshrc" 2>/dev/null; then
    echo '' >> "$HOME/.zshrc"
    echo '[ -f "$HOME/.env.zsh" ] && source "$HOME/.env.zsh"' >> "$HOME/.zshrc"
    echo "  added env source to ~/.zshrc"
else
    echo "  env already sourced in ~/.zshrc"
fi

echo "==> fzf"
link "$REPO/fzf/fzf.bash" "$HOME/.fzf.bash"
link "$REPO/fzf/fzf.zsh"  "$HOME/.fzf.zsh"

if ! grep -qF '.fzf.bash' "$HOME/.bashrc" 2>/dev/null; then
    echo '' >> "$HOME/.bashrc"
    echo '[ -f "$HOME/.fzf.bash" ] && source "$HOME/.fzf.bash"' >> "$HOME/.bashrc"
    echo "  added fzf source to ~/.bashrc"
else
    echo "  fzf already sourced in ~/.bashrc"
fi

if ! grep -qF '.fzf.zsh' "$HOME/.zshrc" 2>/dev/null; then
    echo '' >> "$HOME/.zshrc"
    echo '[ -f "$HOME/.fzf.zsh" ] && source "$HOME/.fzf.zsh"' >> "$HOME/.zshrc"
    echo "  added fzf source to ~/.zshrc"
else
    echo "  fzf already sourced in ~/.zshrc"
fi

echo "==> starship"
link "$REPO/starship/starship.toml" "$HOME/.config/starship.toml"

echo "==> zsh plugins"
link "$REPO/zsh" "$HOME/.config/zsh"

if ! grep -qF '.config/zsh/zsh-plugins.zsh' "$HOME/.zshrc" 2>/dev/null; then
    echo '' >> "$HOME/.zshrc"
    echo '[ -f "$HOME/.config/zsh/zsh-plugins.zsh" ] && source "$HOME/.config/zsh/zsh-plugins.zsh"' >> "$HOME/.zshrc"
    echo "  added zsh plugins source to ~/.zshrc"
else
    echo "  zsh plugins already sourced in ~/.zshrc"
fi

echo "==> git hooks and global ignore"
link "$REPO/git/hooks" "$HOME/.config/git/hooks"
link "$REPO/git/ignore" "$HOME/.config/git/ignore"

if [ "$(git config --global --get core.hooksPath || true)" != "$HOME/.config/git/hooks" ]; then
    git config --global core.hooksPath "$HOME/.config/git/hooks"
    echo "  set core.hooksPath to ~/.config/git/hooks"
else
    echo "  core.hooksPath already set"
fi

echo "==> gitleaks"
link "$REPO/gitleaks/gitleaks.toml" "$HOME/.config/gitleaks/gitleaks.toml"

echo "==> opencode"
link "$REPO/opencode/opencode.json" "$HOME/.config/opencode/opencode.json"

echo "==> submodules"
git -C "$REPO" submodule update --init --recursive

echo "done"
