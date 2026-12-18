#!/bin/bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Dotfiles sync
#
# Usage:
#   ./sync.sh            # apply symlinks
#   DRY_RUN=1 ./sync.sh  # print what would change, change nothing
# ---------------------------------------------------------------------------

### paths ###
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

### OS detection ###
case "$(uname -s)" in
  Darwin*) OS="macos" ;;
  Linux*)  OS="linux" ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
echo "Detected OS: $OS"

### platform-specific directories ###
case "$OS" in
  macos)
    ghostty_dir="$HOME/Library/Application Support/com.mitchellh.ghostty"
    zed_dir="$HOME/Library/Application Support/Zed"
    ;;
  linux)
    ghostty_dir="$HOME/.config/ghostty"
    zed_dir="$HOME/.config/zed"
    ;;
esac

claude_themes_dir="$HOME/.claude/themes"
opencode_skills_dir="$HOME/.config/opencode/skills"
codex_skills_dir="$HOME/.codex/skills"
claude_skills_dir="$HOME/.claude/skills"
agy_skills_dir="$HOME/.gemini/config/skills"

### functions ###
install_link() {
  local src="$1" dst="$2"
  if [ -n "${DRY_RUN:-}" ]; then
    echo "(dry-run) would link $src => $dst"
    return
  fi
  mkdir -p "$(dirname -- "$dst")"
  rm -rf "$dst"
  ln -sfn "$src" "$dst"
  echo "Linked $src => $dst"
}

### entries ###
install_link "$SCRIPT_DIR/nvim"                     "$HOME/.config/nvim"
install_link "$SCRIPT_DIR/zsh/zshrc"                "$HOME/.zshrc"
install_link "$SCRIPT_DIR/wezterm/wezterm.lua"      "$HOME/.wezterm.lua"

# ghostty: config filename differs per platform; on Linux also drop the
# legacy `config` file so Ghostty never sees two configs.
install_link "$SCRIPT_DIR/ghostty/config"           "$ghostty_dir/config.ghostty"
if [ "$OS" = "linux" ]; then
  rm -f "$ghostty_dir/config"
fi

install_link "$SCRIPT_DIR/ghostty/themes/orng-dark" "$ghostty_dir/themes/orng-dark"
install_link "$SCRIPT_DIR/zed/settings.json"         "$zed_dir/settings.json"
install_link "$SCRIPT_DIR/claude/themes/orng-dark.json" "$claude_themes_dir/orng-dark.json"

# git: global hooks (see git-hooks/dispatch). Repos that set their own
# core.hooksPath, e.g. via Husky, take precedence over this.
if [ -n "${DRY_RUN:-}" ]; then
  echo "(dry-run) would set git core.hooksPath => $SCRIPT_DIR/git-hooks"
else
  git config --global core.hooksPath "$SCRIPT_DIR/git-hooks"
  echo "Set git core.hooksPath => $SCRIPT_DIR/git-hooks"
fi

for skill in "$SCRIPT_DIR"/skills/*; do
  [ -d "$skill" ] || continue
  install_link "$skill" "$opencode_skills_dir/$(basename "$skill")"
  install_link "$skill" "$codex_skills_dir/$(basename "$skill")"
  install_link "$skill" "$claude_skills_dir/$(basename "$skill")"
  install_link "$skill" "$agy_skills_dir/$(basename "$skill")"
done

# claude: register this repo as the "dev" plugin marketplace and install the
# mods it lists. Plugins are read straight from the repo, so after a git pull
# /reload-plugins or a new session picks up changes without reinstalling.
if command -v claude >/dev/null 2>&1; then
  marketplaces="$(claude plugin marketplace list 2>/dev/null || true)"
  if grep -Eq '(^|[[:space:]])dev$' <<<"$marketplaces"; then
    echo "Claude marketplace dev already added"
  elif [ -n "${DRY_RUN:-}" ]; then
    echo "(dry-run) would add Claude marketplace $SCRIPT_DIR"
  else
    claude plugin marketplace add "$SCRIPT_DIR"
  fi

  plugins="$(claude plugin list 2>/dev/null || true)"
  if grep -Eq '(^|[[:space:]])neon-arcade@dev$' <<<"$plugins"; then
    echo "Claude plugin neon-arcade@dev already installed"
  elif [ -n "${DRY_RUN:-}" ]; then
    echo "(dry-run) would install Claude plugin neon-arcade@dev"
  else
    claude plugin install neon-arcade@dev --scope user
  fi
fi
