local function bind_prefix(key, action, args)
  rex.bind("ctrl+space>" .. key, action, args)
  -- macOS can intercept Ctrl+Space for input-source switching.
  rex.bind("ctrl+alt+space>" .. key, action, args)
end

-- Match tmux's pane_current_path, even when a foreground program has its
-- own working directory. Non-terminal panes fall back to Rex's default.
rex.action {
  name = "tmux_new_shell",
  title = "New Shell in Current Directory",
  args = { split = "string?" },
  run = function(ctx, args)
    local cwd
    if ctx.block_id then
      local process = rex.block.call("com.superlogical.terminal", "process")
      cwd = process and process.foreground and process.foreground.cwd
    end

    local layout = rex.layout.block {
      flavor = "com.superlogical.terminal.shell",
      options = cwd and { cwd = cwd },
    }
    if args.split then
      return assert(rex.session.new_split {
        anchor_id = ctx.block_id,
        direction = args.split,
        side = "after",
        focus = true,
        layout = layout,
      })
    end
    return assert(rex.session.new_window { layout = layout })
  end,
}

rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+alt+space>ctrl+alt+space", "pane.send_key", { key = "ctrl+space" })
bind_prefix("r", "client.config.reload")
bind_prefix("v", "tmux_new_shell", { split = "horizontal" })
bind_prefix("-", "tmux_new_shell", { split = "vertical" })
bind_prefix("c", "tmux_new_shell")
bind_prefix("m", "pane.zoom")
bind_prefix("x", "pane.close")
bind_prefix("s", "session.switch")
bind_prefix("n", "client.tab.next")
bind_prefix("p", "client.tab.previous")
bind_prefix(",", "client.tab.rename")

-- Rex's built-in copy mode already has vi motions, v, ctrl+v, and y.
bind_prefix("[", "pane.copy_mode.enter")
bind_prefix("]", "pane.paste")

for tab = 1, 9 do
  bind_prefix(tab, "client.tab.goto", { index = tab })
end

-- Rex resizes by a percentage of the split. Use Shift+r to resize
-- repeatedly without the prefix, and Escape to go back to typing.
rex.mode("tmux-resize", { exclusive = true })
bind_prefix("shift+r", "client.mode.enter", { name = "tmux-resize" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  local resize = { direction = direction, amount = 2 }
  bind_prefix(key, "pane.focus", { direction = direction })
  bind_prefix("shift+" .. key, "pane.resize", resize)
  rex.bind("tmux-resize/" .. key, "pane.resize", resize)
  rex.bind("tmux-resize/shift+" .. key, "pane.resize", resize)
end
