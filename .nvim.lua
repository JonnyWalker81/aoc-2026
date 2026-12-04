-- Advent of Code 2026 — project-local commands.
--
-- Loaded by Neovim's `exrc` when the project is trusted (see `:help 'exrc'`
-- and `:trust`). Provides :AocNew / :AocPull / :AocRun / :AocOpen.
---@diagnostic disable: undefined-global

local M = {}

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")

local function pad(day)
  return string.format("%02d", tonumber(day))
end

local function resolve_day(arg)
  if arg == nil or arg == "" then
    local name = vim.api.nvim_buf_get_name(0)
    local d = name:match("day(%d%d)%.rs$") or name:match("day(%d%d)%.txt$")
    if d then return tonumber(d) end
    return tonumber(os.date("%d"))
  end
  local n = tonumber(arg)
  if n == nil or n < 1 or n > 25 then
    error("expected a day number 1..25, got " .. tostring(arg))
  end
  return n
end

-- Run a script and stream output into a dedicated split so the user can see
-- progress and keep editing.  Opens a horizontal terminal at the bottom.
local function run_script(script, args, opts)
  opts = opts or {}
  local cmd = { script }
  for _, a in ipairs(args) do
    cmd[#cmd + 1] = tostring(a)
  end

  local title = opts.title or vim.fn.fnamemodify(script, ":t")
  vim.cmd("botright 15split")
  vim.cmd("enew")
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].bufhidden = "wipe"
  vim.b[buf].aoc_title = title

  vim.fn.jobstart(cmd, {
    cwd = root,
    term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        if opts.on_exit then opts.on_exit(code) end
        if code == 0 and opts.reload_input then
          -- If an input file is now on disk, drop into it for a quick peek.
          local p = opts.reload_input
          if vim.fn.filereadable(p) == 1 then
            vim.cmd("checktime")
          end
        end
      end)
    end,
  })
  vim.cmd("startinsert")
end

function M.new(day)
  day = resolve_day(day)
  run_script(root .. "/scripts/new-day.sh", { day }, {
    title = "aoc new " .. pad(day),
    reload_input = root .. "/inputs/day" .. pad(day) .. ".txt",
  })
end

function M.pull(day)
  day = resolve_day(day)
  run_script(root .. "/scripts/pull.sh", { day }, {
    title = "aoc pull " .. pad(day),
    reload_input = root .. "/inputs/day" .. pad(day) .. ".txt",
  })
end

function M.run(day, extra)
  day = resolve_day(day)
  local args = { day }
  if extra and extra ~= "" then
    for a in extra:gmatch("%S+") do args[#args + 1] = a end
  end
  run_script(root .. "/scripts/run.sh", args, {
    title = "aoc run " .. pad(day),
  })
end

function M.open(day)
  day = resolve_day(day)
  local src = root .. "/src/bin/day" .. pad(day) .. ".rs"
  if vim.fn.filereadable(src) == 0 then
    local choice = vim.fn.confirm(src .. " does not exist. Scaffold it now?", "&Yes\n&No", 1)
    if choice ~= 1 then return end
    M.new(day)
    vim.defer_fn(function() vim.cmd("edit " .. vim.fn.fnameescape(src)) end, 400)
    return
  end
  vim.cmd("edit " .. vim.fn.fnameescape(src))
end

vim.api.nvim_create_user_command("AocNew", function(cmd) M.new(cmd.args) end, {
  nargs = "?", desc = "AoC: scaffold a new day and pull input",
})
vim.api.nvim_create_user_command("AocPull", function(cmd) M.pull(cmd.args) end, {
  nargs = "?", desc = "AoC: pull puzzle input for a day",
})
vim.api.nvim_create_user_command("AocRun", function(cmd)
  local parts = vim.split(cmd.args, "%s+", { trimempty = true })
  local day = parts[1]
  table.remove(parts, 1)
  M.run(day, table.concat(parts, " "))
end, { nargs = "*", desc = "AoC: run a day's solution (release); extra args forwarded to cargo" })
vim.api.nvim_create_user_command("AocOpen", function(cmd) M.open(cmd.args) end, {
  nargs = "?", desc = "AoC: open a day's source file",
})

-- Handy leader-prefixed keymaps, only active in this project.
local map = function(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end
map("<Leader>an", ":AocNew<CR>",  "AoC: new day (today)")
map("<Leader>ap", ":AocPull<CR>", "AoC: pull input (today)")
map("<Leader>ar", ":AocRun<CR>",  "AoC: run current day")
map("<Leader>ao", ":AocOpen<CR>", "AoC: open current day")

return M
