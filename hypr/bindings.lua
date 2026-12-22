-- Keybinding overrides shared across machines.
-- omarchy-setup.sh links this to ~/.config/hypr/bindings.lua, which Omarchy's hyprland.lua requires.
-- See current bindings and descriptions: omarchy menu keybindings --print

-- Terminal opens straight into herdr; plain terminal moves to herdr's default key.
o.rebind("SUPER + RETURN", "Herdr", { omarchy = "terminal-herdr" })
o.rebind("SUPER + CTRL + RETURN", "Terminal", o.launch_terminal())

-- Tmux terminal attaches to the shared Work session. Omarchy's own binding sits in its
-- preinstalled-apps block, which is off once preinstalls are removed.
o.bind("SUPER + ALT + RETURN", "Tmux", { omarchy = "terminal-tmux" })

-- Super + Grave opens Omarchy's Quake console with a terminal instead of the default agent.
-- Omarchy seeds the console with the agent only when it is created empty, so a closed
-- console is opened by starting the terminal straight into it.
local QUAKE_CONSOLE = "special:qconsole"

local function quake_terminal()
  if hl.get_workspace(QUAKE_CONSOLE) then
    hl.dispatch(hl.dsp.workspace.toggle_special("qconsole"))
  else
    hl.exec_cmd("omarchy-launch-terminal", { workspace = QUAKE_CONSOLE })
  end
end

o.rebind("SUPER + code:49", "Toggle Quake console", quake_terminal)

-- Agent starts in the dotfiles repo, straight in the terminal: tmux copy-mode blanks omp's sixel images.
o.rebind("SUPER + SHIFT + CTRL + A", "Agent", "cd ~/dev/dotfiles && omarchy-agent --pick")

-- Claude web app takes ChatGPT's key.
o.rebind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })

-- Pop-out (Super + O) sized as a share of the focused monitor's usable area instead of
-- Omarchy's fixed 1300x900, so it fits both the laptop panel and the external display.
-- Monitor width/height are physical pixels; window sizes and reserved space are logical.
local pop_width, pop_height = 0.6, 0.7

local function pop()
  local monitor = hl.get_active_monitor()
  local width, height = monitor.width / monitor.scale, monitor.height / monitor.scale
  if monitor.transform % 2 == 1 then
    width, height = height, width
  end

  local reserved = monitor.reserved
  width = math.floor((width - reserved.left - reserved.right) * pop_width)
  height = math.floor((height - reserved.top - reserved.bottom) * pop_height)

  hl.exec_cmd(string.format("omarchy-hyprland-window-pop %d %d", width, height))
end

o.bind_commands[pop] = "omarchy-hyprland-window-pop"
o.rebind("SUPER + O", "Pop window out (float & pin)", pop)
