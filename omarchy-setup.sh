#!/bin/bash
set -euo pipefail

DOTFILES="$HOME/dev/dotfiles"

# ── packages ─────────────────────────────────────────────────
# omarchy-pkg-add skips anything already installed
omarchy-pkg-add tig tree
# kitty as the default terminal (Super + Return): herdr forwards inline images only as Kitty graphics, which foot lacks
omarchy-install-terminal kitty
# replaces the kitty.conf Omarchy copies in on install
ln -sfn "$DOTFILES/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"

# ── theme ────────────────────────────────────────────────────
# Still backgrounds only: drop the live loops OWE plays in place of each still, and turn off the intro clips
# (omarchy requires omarchy-themes-intros, so those stay installed)
omarchy-pkg-drop omarchy-themes-loops
omarchy theme bg intro status && omarchy theme bg intro disable
# everforest matches nvim/lua/plugins/colorscheme.lua; theme set restyles every app, so skip it when already applied.
# The applied theme is a staged copy that keeps its loops until restaged, which theme refresh does without an intro.
if [ "$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null)" != everforest ]; then
  omarchy theme set everforest
elif [ -d "$HOME/.local/state/omarchy/current/theme/backgrounds/loops" ]; then
  omarchy-theme-refresh
fi

# ── shell ────────────────────────────────────────────────────
# bash/.bashrc keeps Omarchy's stub and loads the aliases shared with zsh
ln -sfn "$DOTFILES/bash/.bashrc"   "$HOME/.bashrc"
ln -sfn "$DOTFILES/zsh/.aliases"   "$HOME/.aliases"
ln -sfn "$DOTFILES/ignore/.ignore" "$HOME/.ignore"
ln -sfn "$DOTFILES/tig/tigrc"      "$HOME/.tigrc"
# Omarchy ships its own starship.toml; replace it with ours
ln -sfn "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"

# ── ssh ──────────────────────────────────────────────────────
# Omarchy's opt-in agent (gcr-ssh-agent): graphical passphrase prompt that the keyring can remember
omarchy setup security ssh agent
# Machines set up with OpenSSH's agent: drop it so the session has a single SSH_AUTH_SOCK
systemctl --user disable --now ssh-agent.socket ssh-agent.service 2>/dev/null || true
rm -f "$HOME/.config/environment.d/ssh-agent.conf"
mkdir -p -m 700 "$HOME/.ssh"
ln -sfn "$DOTFILES/ssh/config" "$HOME/.ssh/config"

# ── hyprland ─────────────────────────────────────────────────
# hyprland.lua stays Omarchy's per-machine file; it already requires input and bindings and only gains a require for our rules
ln -sfn "$DOTFILES/hypr/input.lua"    "$HOME/.config/hypr/input.lua"
ln -sfn "$DOTFILES/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
ln -sfn "$DOTFILES/hypr/windows.lua"  "$HOME/.config/hypr/windows.lua"
grep -qs 'require("hypr.windows")' "$HOME/.config/hypr/hyprland.lua" ||
  echo 'require("hypr.windows")' >> "$HOME/.config/hypr/hyprland.lua"

# ── tmux ─────────────────────────────────────────────────────
# tmux loads ~/.config/tmux/tmux.conf after ~/.tmux.conf, so Omarchy's copy would override ours.
# Its default stays in /usr/share/omarchy/config/tmux, and Omarchy migrations skip a missing file.
rm -f "$HOME/.config/tmux/tmux.conf"
ln -sfn "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
[ -d "$HOME/.tmux/plugins/tpm" ] ||
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
# tpm reads the plugin list from a running server, so give it a throwaway session
tmux new-session -d -s tpm-install
# A tmux server that was already running joins with its old config; load ours so tpm finds the plugins
tmux source-file "$HOME/.tmux.conf"
"$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null
tmux kill-session -t tpm-install

# ── neovim ───────────────────────────────────────────────────
# Omarchy copies its LazyVim starter into ~/.config/nvim; replace it with ours
link() {
  if [ -d "$2" ] && [ ! -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%Y%m%d%H%M%S)"
    echo "$2 was a directory - moved to $2.bak.*, copy anything you need into $DOTFILES/$1"
  fi
  ln -sfn "$DOTFILES/$1" "$2"
}
link nvim "$HOME/.config/nvim"

# ── agent skills ─────────────────────────────────────────────
# Omarchy and Superwhisper link their skills into ~/.claude/skills, and Omarchy's linker fails when
# that dir is a symlink, so it stays a real dir holding one link per skill in skills/.
[ -L "$HOME/.claude/skills" ] && rm "$HOME/.claude/skills"
mkdir -p "$HOME/.claude/skills" "$HOME/.omp/agent"
for skill in "$DOTFILES/skills"/*/; do
  skill=${skill%/}
  ln -sfn "$skill" "$HOME/.claude/skills/${skill##*/}"
done
link skills "$HOME/.omp/agent/skills"

# ── omp ──────────────────────────────────────────────────────
mkdir -p "$HOME/.omp/agent/extensions"
link omp/config.yml  "$HOME/.omp/agent/config.yml"
link omp/mcp.json    "$HOME/.omp/agent/mcp.json"
link omp/extensions/herdr-omp-agent-state.ts "$HOME/.omp/agent/extensions/herdr-omp-agent-state.ts"
link omp/extensions/note.ts "$HOME/.omp/agent/extensions/note.ts"
# omp never reads ~/.claude, so its user-level context is ~/.omp/agent/AGENTS.md
link claude/CLAUDE.md "$HOME/.omp/agent/AGENTS.md"
# i-have-adhd plugin, installed but off by default. Turn it on for one session with /i-have-adhd.
# To turn it on in every session: touch "$HOME/.omp/agent/.i-have-adhd-always".
omp plugin list 2>/dev/null | grep -q 'i-have-adhd@i-have-adhd' || {
  omp plugin marketplace add ayghri/i-have-adhd
  omp plugin install --scope user i-have-adhd@i-have-adhd
}
# Browser relay: agents drive the logged-in Chromium (bug repros); browser.relay in omp/config.yml makes it the default.
# Chromium disables unpacked extensions until Developer mode is on in chrome://extensions (one-time, per profile).
[ -f "$HOME/.config/chromium/NativeMessagingHosts/sh.omp.browser.json" ] ||
  omp browser-relay install

# ── claude code ──────────────────────────────────────────────
mkdir -p "$HOME/.claude"
link claude/CLAUDE.md "$HOME/.claude/CLAUDE.md"

# ── herdr ────────────────────────────────────────────────────
# installed and started by Omarchy; replace its config with ours
mkdir -p "$HOME/.config/herdr"
ln -sfn "$DOTFILES/herdr/config.toml" "$HOME/.config/herdr/config.toml"
# reviewr: diff review with line comments sent to the agent, bound in herdr/config.toml
grep -qs '"persiyanov.reviewr"' "$HOME/.config/herdr/plugins.json" ||
  herdr plugin install persiyanov/herdr-reviewr --yes
mkdir -p "$HOME/.config/herdr/plugins/config/persiyanov.reviewr"
ln -sfn "$DOTFILES/herdr/reviewr.toml" "$HOME/.config/herdr/plugins/config/persiyanov.reviewr/config.toml"
# herdr-bar: fuzzy switcher over agents, tabs and panes, bound in herdr/config.toml.
# Leaves tab titles to auto-title (it skips naming when another renaming plugin is enabled).
grep -qs '"herdr-bar"' "$HOME/.config/herdr/plugins.json" ||
  herdr plugin install jeffarese/herdr-bar --yes
# auto-title: names tabs/panes from agent session (omp, claude), process, git branch.
# Starts with the herdr server; after installing into a running one: herdr plugin action invoke herdr.auto-title.restart
grep -qs '"herdr.auto-title"' "$HOME/.config/herdr/plugins.json" ||
  herdr plugin install kryptamine/herdr-auto-title --ref stable --yes
# tasks: a worktree workspace per task with omp in it, bound in herdr/config.toml; the local skills
# ~/.agents/skills/{new,qa,done}-task and ~/.agents/skills/empty-workspace call its task.sh.
# herdr/plugins is untracked, so machines without it skip both plugins.
[ ! -d "$DOTFILES/herdr/plugins/tasks" ] || grep -qs '"odella.tasks"' "$HOME/.config/herdr/plugins.json" ||
  herdr plugin link "$DOTFILES/herdr/plugins/tasks"
# agents: popup board of every agent as a card in Needs you / Working / Done columns, bound in herdr/config.toml
[ ! -d "$DOTFILES/herdr/plugins/agents" ] || grep -qs '"odella.agents"' "$HOME/.config/herdr/plugins.json" ||
  herdr plugin link "$DOTFILES/herdr/plugins/agents"
