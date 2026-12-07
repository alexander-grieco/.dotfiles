-- Migrated from tmux (~/.tmux.conf), Herdr (~/.config/herdr/config.toml) and Ghostty.

-- Prefix ctrl+f: pressing it twice sends ctrl+f to the program.
rex.bind("ctrl+f>ctrl+f", "pane.send_key", { key = "ctrl+f" })

-- tmux
rex.bind("ctrl+f>r", "client.config.reload")

-- Repeat mode for tmux `bind -r` bindings: ctrl+f then ctrl+r enters, enter or escape leaves.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+f>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

rex.bind("ctrl+f>k", "pane.focus", { direction = "up" })
rex.bind("repeat/k", "pane.focus", { direction = "up" })
rex.bind("ctrl+f>j", "pane.focus", { direction = "down" })
rex.bind("repeat/j", "pane.focus", { direction = "down" })
rex.bind("ctrl+f>h", "pane.focus", { direction = "left" })
rex.bind("repeat/h", "pane.focus", { direction = "left" })
rex.bind("ctrl+f>l", "pane.focus", { direction = "right" })
rex.bind("repeat/l", "pane.focus", { direction = "right" })

rex.bind("alt+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("alt+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("alt+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("alt+j", "pane.resize", { amount = 5, direction = "down" })

rex.bind("ctrl+f>v", "pane.split", { direction = "right" })
rex.bind("ctrl+f>shift+v", "pane.split", { direction = "down" })
rex.bind("ctrl+f>c", "client.tab.new")

rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")

rex.bind("ctrl+f>x", "pane.close")
rex.bind("ctrl+f>z", "pane.zoom") -- toggle

-- Herdr
require("projects")
require("worktrees")
rex.bind("ctrl+f>f", "project_open")    -- herdr-navigator: jump to a project
rex.bind("ctrl+f>shift+g", "worktree_new") -- herdr new_worktree
rex.bind("ctrl+f>shift+w", "worktree_remove") -- herdr remove_worktree
rex.bind("ctrl+f>up", "session.switch") -- existing sessions only
rex.bind("ctrl+f>d", "session.close")
rex.bind("shift+up", "session.previous")
rex.bind("shift+down", "session.next")
rex.bind("ctrl+f>shift+t", "client.tab.rename")

-- ctrl+n/ctrl+p cycle tabs within the current session only (like herdr), wrapping around.
local function cycle_tab(ctx, step)
  local v, err = rex.session.view{ session_id = ctx.session_id }
  if v == nil then error(err, 0) end
  for i, w in ipairs(v.windows) do
    if w.focused_block_id == ctx.block_id then
      -- The app picks the tab it shows, so ask it rather than focusing on the server.
      local n = v.windows[(i - 1 + step) % #v.windows + 1]
      return rex.client.queue("session.select", { session_id = ctx.session_id, window_id = n.window_id })
    end
  end
end

rex.action{ name = "tab_next", title = "Next Tab in Session", run = function(ctx) cycle_tab(ctx, 1) end }
rex.action{ name = "tab_prev", title = "Previous Tab in Session", run = function(ctx) cycle_tab(ctx, -1) end }
rex.bind("ctrl+n", "tab_next")
rex.bind("ctrl+p", "tab_prev")

