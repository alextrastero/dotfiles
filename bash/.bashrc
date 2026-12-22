# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything else (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

source "$HOME/.aliases"

# Ctrl-W stops at dashes, slashes, dots and other non-alphanumerics.
# The tty's werase char would otherwise keep Ctrl-W on whitespace-only unix-word-rubout.
stty werase undef
bind '"\C-w": backward-kill-word'

# List completion candidates one per line instead of in columns.
bind 'set completion-display-width 0'

# Same as zsh. Omarchy's EDITOR (omarchy-launch-editor) passes args after `--`,
# so nvim opens `+LINE` from tig and others as a file instead of jumping to the line.
export VISUAL="nvim"
export EDITOR="$VISUAL"

# omp: on resize, repaint once after the size settles instead of flipping to the
# alternate screen and back (visible jump under herdr).
export PI_TUI_RESIZE_IN_PLACE=1

# omp turns inline images off when it detects herdr; herdr forwards Kitty graphics to the outer terminal (kitty).
[ -n "$HERDR_ENV" ] && export PI_FORCE_IMAGE_PROTOCOL=kitty

# Clear kitty keyboard protocol flags a TUI left pushed (omp leaks them when the
# pane resizes during shutdown), otherwise Ctrl+C arrives as `9;5u` and Esc as `u`.
# Terminals without the protocol ignore the sequence.
PROMPT_COMMAND+=("printf '\e[<99u'")
