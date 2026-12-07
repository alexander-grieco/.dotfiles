-- Worktree tabs, like herdr's new_worktree: from a pane in a repo's main
-- checkout, name a worktree and open it as a new tab in the same session, laid
-- out like a project's default tab.
local projects = require("projects")

-- Worktrees live at ~/.worktrees/<repo>/<name>.
local worktree_root = os.getenv("HOME") .. "/.worktrees"

-- Where the focused pane's program is, or failing that its shell.
local function pane_cwd(ctx)
  local p, err = rex.call("block.method", {
    session_id = ctx.session_id, block_id = ctx.block_id, method = "process" })
  if p == nil then error(err, 0) end
  if p.foreground and p.foreground.cwd then return p.foreground.cwd end
  for _, a in ipairs(p.ancestors or {}) do
    if a.cwd then return a.cwd end
  end
  error("can't tell which directory the focused pane is in", 0)
end

local function git(dir, ...)
  local r = rex.exec{ "git", "-C", dir, ... }
  if not r.ok then error("git " .. table.concat({ ... }, " ") .. ": " .. r.stderr, 0) end
  return (r.stdout:gsub("%s+$", ""))
end

rex.action{
  name = "worktree_new",
  title = "New Worktree Tab…",
  run = function(ctx)
    local cwd = pane_cwd(ctx)
    if not rex.exec{ "git", "-C", cwd, "rev-parse", "--git-dir" }.ok then
      error(cwd .. " is not in a git repository", 0)
    end
    -- A linked worktree has its own git dir; only the main checkout shares the common one.
    local git_dir = git(cwd, "rev-parse", "--path-format=absolute", "--git-dir")
    local common = git(cwd, "rev-parse", "--path-format=absolute", "--git-common-dir")
    if git_dir ~= common then
      error("open new worktrees from the repo's main checkout, not from a worktree", 0)
    end

    local top = git(cwd, "rev-parse", "--show-toplevel")
    local repo = top:match("[^/]+$")
    local name = rex.ui.input{ title = "New worktree in " .. repo, placeholder = "branch name" }
    if name == nil then return end
    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return end
    git(top, "check-ref-format", "--branch", name)

    -- Branch names may hold slashes; keep the directory one level deep.
    local dir = string.format("%s/%s/%s", worktree_root, repo, (name:gsub("/", "-")))
    if not rex.exec{ "test", "-d", dir }.ok then
      if rex.exec{ "git", "-C", top, "show-ref", "--verify", "--quiet", "refs/heads/" .. name }.ok then
        git(top, "worktree", "add", dir, name)
      else
        git(top, "worktree", "add", "-b", name, dir)
      end
    end

    -- Reuse the worktree's tab if it is already open in this session.
    local v, err = rex.session.view{ session_id = ctx.session_id }
    if v == nil then error(err, 0) end
    for _, w in ipairs(v.windows) do
      if w.label == name then
        return rex.client.queue("session.select", { session_id = ctx.session_id, window_id = w.window_id })
      end
    end

    -- Changing a session's layout needs this call attached to it.
    local _, aerr = rex.call("session.attach", { session_id = ctx.session_id })
    if aerr then error(aerr, 0) end
    local w, err2 = rex.call("session.new_window", {
      session_id = ctx.session_id, window_label = name, layout = projects.tab_layout(dir) })
    if w == nil then error(err2, 0) end
    -- The app picks the tab it shows, so ask it to show the new one.
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = w.window_id })
  end,
}

-- Like herdr's remove_worktree: from a pane in a worktree, confirm, remove the
-- worktree (its branch stays), and close the tab it is in.
rex.action{
  name = "worktree_remove",
  title = "Remove Worktree and Close Tab…",
  run = function(ctx)
    local cwd = pane_cwd(ctx)
    if not rex.exec{ "git", "-C", cwd, "rev-parse", "--git-dir" }.ok then
      error(cwd .. " is not in a git repository", 0)
    end
    local git_dir = git(cwd, "rev-parse", "--path-format=absolute", "--git-dir")
    local common = git(cwd, "rev-parse", "--path-format=absolute", "--git-common-dir")
    if git_dir == common then
      error("this pane is in the repo's main checkout, not a worktree", 0)
    end
    local top = git(cwd, "rev-parse", "--show-toplevel")
    local main = common:gsub("/%.git/?$", "")

    local items = { { id = "remove", title = "Remove " .. top:gsub("^" .. os.getenv("HOME"), "~") } }
    if git(top, "status", "--porcelain") ~= "" then
      items = { { id = "force", title = "Remove, discarding uncommitted changes" } }
    end
    table.insert(items, { id = "cancel", title = "Cancel" })
    local choice = rex.ui.pick{ title = "Remove worktree " .. top:match("[^/]+$") .. "?", items = items }
    if choice == nil or choice == "cancel" then return end

    -- Find the tab before removing anything, so a failure leaves it open.
    local v, err = rex.session.view{ session_id = ctx.session_id }
    if v == nil then error(err, 0) end
    local window_id
    for _, w in ipairs(v.windows) do
      if w.focused_block_id == ctx.block_id then window_id = w.window_id end
    end

    if choice == "force" then
      git(main, "worktree", "remove", "--force", top)
    else
      git(main, "worktree", "remove", top)
    end

    if window_id then
      local _, aerr = rex.call("session.attach", { session_id = ctx.session_id })
      if aerr then error(aerr, 0) end
      local _, cerr = rex.call("session.close_window", { session_id = ctx.session_id, window_id = window_id })
      if cerr then error(cerr, 0) end
    end
  end,
}
