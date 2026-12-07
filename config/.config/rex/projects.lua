-- Project picker, like herdr-navigator's roots: pick a directory and switch to
-- its session, or create one there with a "term" tab and an "nvim" tab
-- (nvim | claude, 70/30).
local shell = "com.superlogical.terminal.shell"
local home = os.getenv("HOME")

-- Root and how many levels deep to list, from herdr-navigator's config.
local roots = {
  { "~/fp-github", 3 },
  { "~/fp-gitlab", 3 },
  { "~", 1 },
  { "~/Nextcloud", 3 },
  { "~/Documents", 3 },
  { "~/rust", 3 },
}

local function list_dirs()
  -- zoxide first, ranked by frecency, like herdr-navigator and sesh. This is
  -- also what surfaces hidden directories such as ~/.dotfiles.
  local cmds = { "PATH=/opt/homebrew/bin:$PATH zoxide query -l" }
  for _, r in ipairs(roots) do
    -- Skip hidden directories and anything under them.
    table.insert(cmds, string.format(
      "find %s -mindepth 1 -maxdepth %d -name '.*' -prune -o -type d -print", r[1], r[2]))
  end
  local r = rex.exec{ "sh", "-c", "{ " .. table.concat(cmds, "; ") .. "; } 2>/dev/null" }
  local items, seen = {}, {}
  for dir in r.stdout:gmatch("[^\n]+") do
    if not seen[dir] then
      seen[dir] = true
      table.insert(items, { id = dir, title = (dir:gsub("^" .. home, "~")) })
    end
  end
  return items
end

local function term(dir, cmd)
  return rex.layout.block{ flavor = shell, options = { cwd = dir, command = cmd } }
end

-- The default tab: nvim on the left, a shell above claude on the right (60/40).
local function tab_layout(dir)
  return rex.layout.horizontal(0.6,
    term(dir, { "nvim", "." }),
    rex.layout.vertical(0.5,
      term(dir),
      term(dir, { "claude", "--dangerously-skip-permissions" })))
end

-- Switch to the session labelled label, or create it in dir with one default tab.
local function open_session(label, dir)
  for _, s in ipairs(rex.call("session.list").sessions or {}) do
    if s.label == label then
      return rex.client.queue("session.select", { session_id = s.session_id })
    end
  end

  local s, err = rex.call("session.create", {
    label = label,
    initial_windows = {
      { window_label = "nvim", layout = tab_layout(dir) },
    },
  })
  if s == nil then error(err, 0) end
  rex.client.queue("session.select", { session_id = s.session_id })
end

rex.action{
  name = "project_open",
  title = "Open Project…",
  run = function()
    local dir = rex.ui.pick{ title = "Open project", items = list_dirs() }
    if dir == nil then return end
    open_session(dir:match("[^/]+$"), dir)
  end,
}

return { open_session = open_session, tab_layout = tab_layout }
