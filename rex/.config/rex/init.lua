local function bind_prefix(key, action, args)
  rex.bind("ctrl+space>" .. key, action, args)
  -- macOS can intercept Ctrl+Space for input-source switching.
  rex.bind("ctrl+alt+space>" .. key, action, args)
end

local function terminal_foreground(block_id)
  local process = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  return process and process.foreground
end

local function terminal_cwd(ctx)
  local foreground = ctx.block_id and terminal_foreground(ctx.block_id)
  return foreground and foreground.cwd
end

local function select_tab(session_id, window_id)
  rex.client.queue("session.select", { session_id = session_id, window_id = window_id })
end

-- Match tmux's pane_current_path, even when a foreground program has its
-- own working directory. Non-terminal panes fall back to Rex's default.
rex.action {
  name = "tmux_new_shell",
  title = "New Shell in Current Directory",
  args = { split = "string?" },
  run = function(ctx, args)
    local cwd = terminal_cwd(ctx)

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

rex.action {
  name = "session_tab_goto",
  title = "Go to Tab in Current Session",
  args = { index = "integer" },
  run = function(ctx, args)
    if not ctx.session_id then return end

    local view = assert(rex.session.view {})
    local tab = view.windows and view.windows[args.index]
    if tab then
      select_tab(ctx.session_id, tab.window_id)
    end
  end,
}

rex.action {
  name = "session_tab_picker",
  title = "Pick Tab in Current Session",
  run = function(ctx)
    if not ctx.session_id then return end

    local view = assert(rex.session.view {})
    local items = {}
    for index, tab in ipairs(view.windows or {}) do
      local pane_count = 0
      local focused
      for _, layer in ipairs(tab.layers or {}) do
        for _, pane in ipairs(layer.blocks or {}) do
          pane_count = pane_count + 1
          if pane.block_id == tab.focused_block_id then focused = pane end
        end
      end

      local subtitle = { pane_count .. (pane_count == 1 and " pane" or " panes") }
      if focused then
        local is_terminal = focused.creator_name == "com.superlogical.terminal"
        local foreground = is_terminal and terminal_foreground(focused.block_id)
        table.insert(subtitle, foreground and foreground.name or focused.label)
        if foreground and foreground.cwd then table.insert(subtitle, foreground.cwd) end
      end

      table.insert(items, {
        id = tab.window_id,
        title = index .. " · " .. tab.label,
        subtitle = table.concat(subtitle, " · "),
        detail = tab.window_id == view.active_window_id and "Current" or nil,
      })
    end
    if #items == 0 then return end

    local window_id, reason, detail = rex.ui.pick {
      title = "Tabs in " .. view.label,
      placeholder = "Filter tabs…",
      items = items,
    }
    if reason == "cancelled" then return end
    assert(window_id, detail or reason)
    select_tab(ctx.session_id, window_id)
  end,
}

rex.action {
  name = "open_worktree_tab",
  title = "Open Git Worktree in New Tab",
  run = function(ctx)
    local cwd = assert(terminal_cwd(ctx), "Focus a terminal inside the Git worktree.")
    local result = assert(rex.exec({ "git", "worktree", "list", "--porcelain", "-z" }, { cwd = cwd }))
    assert(result.ok, result.stderr)

    local items = {}
    for entry in result.stdout:gmatch("(.-)%z%z") do
      local path = entry:match("^worktree ([^%z]+)")
      if path and not entry:match("%zbare$") and not entry:match("%zprunable") then
        local branch = entry:match("%zbranch refs/heads/([^%z]+)")
        local commit = entry:match("%zHEAD ([0-9a-f]+)")
        table.insert(items, {
          id = path,
          title = branch or (commit and ("Detached at " .. commit:sub(1, 7))) or path,
          subtitle = path,
          icon = "folder",
        })
      end
    end
    assert(#items > 0, "Git found no available worktrees.")

    local path = items[1].id
    if #items > 1 then
      local reason, detail
      path, reason, detail = rex.ui.pick {
        title = "Open Git Worktree in New Tab",
        placeholder = "Filter by branch or path",
        items = items,
      }
      if reason == "cancelled" then return end
      assert(path, detail or reason)
    end

    local label = path:match("([^/]+)$")
    local select_in_app = #items > 1 and (ctx.origin == "key" or ctx.origin == "palette")
    local tab = assert(rex.session.new_window {
      focus = not select_in_app,
      window_label = label and #label <= 128 and label or nil,
      layout = rex.layout.block {
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = path },
      },
    })
    if select_in_app then
      -- Put the new tab after the source tab so the app can select it
      -- when the picker closes, even with other sessions in the sidebar.
      local source = assert(rex.session.describe_block { block_id = ctx.block_id })
      local view = assert(rex.session.view {})
      for index, window in ipairs(view.windows) do
        if window.window_id == source.block.window_id then
          local next_tab = view.windows[index + 1]
          if next_tab and next_tab.window_id ~= tab.window_id then
            assert(rex.session.move_window {
              window_id = tab.window_id,
              before_window_id = next_tab.window_id,
            })
          end
          rex.client.queue("client.tab.next")
          break
        end
      end
    end
    return tab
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
bind_prefix("shift+4", "session.rename")
bind_prefix("w", "open_worktree_tab")
bind_prefix("n", "client.tab.next")
bind_prefix("p", "client.tab.previous")
bind_prefix(",", "client.tab.rename")
bind_prefix("0", "session_tab_picker")

-- Rex's built-in copy mode already has vi motions, v, ctrl+v, and y.
bind_prefix("[", "pane.copy_mode.enter")
bind_prefix("]", "pane.paste")

for tab = 1, 9 do
  bind_prefix(tab, "session_tab_goto", { index = tab })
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
