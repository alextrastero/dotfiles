-- Keybinding overrides shared across machines.
-- omarchy-setup.sh links this to ~/.config/hypr/bindings.lua, which Omarchy's hyprland.lua requires.
-- See current bindings and descriptions: omarchy menu keybindings --print

-- Terminal opens straight into herdr; plain terminal moves to herdr's default key.
o.rebind("SUPER + RETURN", "Herdr", { omarchy = "terminal-herdr" })
o.rebind("SUPER + CTRL + RETURN", "Terminal", o.launch_terminal())

-- Agent starts in the dotfiles repo, straight in the terminal: tmux copy-mode blanks omp's sixel images.
o.rebind("SUPER + SHIFT + CTRL + A", "Agent", "cd ~/dev/dotfiles && omarchy-agent --pick")

-- Claude web app takes ChatGPT's key.
o.rebind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })
