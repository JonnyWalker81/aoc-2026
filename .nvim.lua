-- Advent of Code 2026 — project-local commands.
--
-- Loaded by Neovim's `exrc` after `:trust`, or by cipher-nixvim's
-- VimEnter autocmd (no trust needed). Provides:
--   :AocNew [day] :AocPull [day] :AocRun [day] :AocOpen [day]
--   <leader>z{n,p,r,o,q} keymaps  (<leader>a is avante, <leader>d is debug)
--
-- Output from :AocRun / :AocPull / :AocNew streams into a single reusable
-- terminal split at the bottom. Press `q` or `<Esc><Esc>` in normal mode
-- to dismiss it; it never stacks.
---@diagnostic disable: undefined-global

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")

local M = {}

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

-- ---------------------------------------------------------------------------
-- Output window: single reusable terminal split, never stacks.

local function find_aoc_window()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.b[buf].aoc_output then
      return win, buf
    end
  end
  return nil, nil
end

local function close_aoc_window()
  local win, buf = find_aoc_window()
  if buf and vim.api.nvim_buf_is_valid(buf) then
    local chan = vim.b[buf].terminal_job_id
    if chan then pcall(vim.fn.jobstop, chan) end
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
  if win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  end
end

local function open_aoc_window(title)
  close_aoc_window()
  local prev_win = vim.api.nvim_get_current_win()
  vim.cmd("botright 15split")
  vim.cmd("enew")
  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()

  vim.b[buf].aoc_output = true
  vim.b[buf].aoc_title = title
  vim.bo[buf].bufhidden = "wipe"
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].winfixheight = true

  local close = function()
    local w = find_aoc_window()
    if w then pcall(vim.api.nvim_win_close, w, true) end
  end

  -- Normal-mode dismiss: single-key q, or <Esc><Esc>.
  vim.keymap.set("n", "q",        close, { buffer = buf, silent = true, desc = "AoC: close output" })
  vim.keymap.set("n", "<Esc>",    close, { buffer = buf, silent = true, desc = "AoC: close output" })
  -- Terminal-mode <Esc> drops into normal mode (so subsequent <Esc> or q closes).
  vim.keymap.set("t", "<Esc>",    [[<C-\><C-n>]], { buffer = buf, silent = true, desc = "AoC: exit terminal mode" })
  vim.keymap.set("t", "<C-q>",    close, { buffer = buf, silent = true, desc = "AoC: close output" })

  return buf, win, prev_win
end

local function run_script(script, args, opts)
  opts = opts or {}
  local cmd = { script }
  for _, a in ipairs(args) do cmd[#cmd + 1] = tostring(a) end

  local title = opts.title or vim.fn.fnamemodify(script, ":t")
  local buf, _, prev_win = open_aoc_window(title)

  vim.fn.jobstart(cmd, {
    cwd = root,
    term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        vim.cmd("checktime")
        if opts.on_exit then opts.on_exit(code) end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.b[buf].aoc_title = string.format("%s [exit %d]", title, code)
        end
      end)
    end,
  })

  -- Stay in normal mode on the terminal buffer so q/<Esc> work.
  vim.cmd("stopinsert")
  if prev_win and vim.api.nvim_win_is_valid(prev_win) then
    vim.api.nvim_set_current_win(prev_win)
  end
end

-- ---------------------------------------------------------------------------
-- Commands.

function M.new(day)
  day = resolve_day(day)
  run_script(root .. "/scripts/new-day.sh", { day }, { title = "aoc new " .. pad(day) })
end

function M.pull(day)
  day = resolve_day(day)
  run_script(root .. "/scripts/pull.sh", { day }, { title = "aoc pull " .. pad(day) })
end

function M.run(day, extra)
  day = resolve_day(day)
  local args = { day }
  if extra and extra ~= "" then
    for a in extra:gmatch("%S+") do args[#args + 1] = a end
  end
  run_script(root .. "/scripts/run.sh", args, { title = "aoc run " .. pad(day) })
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

function M.close() close_aoc_window() end

vim.api.nvim_create_user_command("AocNew",   function(c) M.new(c.args)   end, { nargs = "?", desc = "AoC: scaffold a new day + pull input" })
vim.api.nvim_create_user_command("AocPull",  function(c) M.pull(c.args)  end, { nargs = "?", desc = "AoC: pull puzzle input" })
vim.api.nvim_create_user_command("AocRun",   function(c)
  local parts = vim.split(c.args, "%s+", { trimempty = true })
  local day = parts[1]; table.remove(parts, 1)
  M.run(day, table.concat(parts, " "))
end, { nargs = "*", desc = "AoC: run a day (release); trailing args forwarded to cargo" })
vim.api.nvim_create_user_command("AocOpen",  function(c) M.open(c.args)  end, { nargs = "?", desc = "AoC: open a day's source file" })
vim.api.nvim_create_user_command("AocClose", function()  M.close()       end, { desc = "AoC: close the output window" })

-- ---------------------------------------------------------------------------
-- Keymaps.  <leader>z — <leader>a is avante (AI), <leader>d is debug.

local function nmap(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
end

nmap("<Leader>zn", "<cmd>AocNew<CR>",   "AoC: new day (today)")
nmap("<Leader>zp", "<cmd>AocPull<CR>",  "AoC: pull input (today)")
nmap("<Leader>zr", "<cmd>AocRun<CR>",   "AoC: run current day")
nmap("<Leader>zo", "<cmd>AocOpen<CR>",  "AoC: open current day")
nmap("<Leader>zq", "<cmd>AocClose<CR>", "AoC: close output window")

-- Register the group name for which-key if present.  which-key v3 uses
-- `wk.add({ ... })`, older versions used `wk.register({ ... })`.
local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
  if type(wk.add) == "function" then
    wk.add({ { "<Leader>z", group = "aoc", icon = "🎄" } })
  elseif type(wk.register) == "function" then
    wk.register({ ["<Leader>z"] = { name = "aoc" } })
  end
end

return M
