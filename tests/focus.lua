-- From the plugin root with Neovim 0.9+:
-- nvim --headless -u NONE -i NONE -n -l tests/focus.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local api = vim.api
local theme = require("submonokai")
local colors = require("submonokai.palette")

local function highlight(name)
  return api.nvim_get_hl(0, { name = name, link = false })
end

local function fire(event)
  api.nvim_exec_autocmds(event, { modeline = false })
end

local function check_focus(transparent)
  local normal = highlight("Normal")
  local expected = not transparent and api.nvim_get_color_by_name(colors.bg) or nil
  assert(normal.bg == expected, "unexpected initial background")
  for _ = 1, 2 do
    fire("FocusLost")
    if transparent then
      assert(vim.deep_equal(highlight("Normal"), normal), "FocusLost changed transparent Normal")
    else
      assert(highlight("Normal").bg == api.nvim_get_color_by_name(colors.black), "missing dimming")
    end
    fire("FocusGained")
    assert(vim.deep_equal(highlight("Normal"), normal), "FocusGained failed to restore Normal")
  end
end

local function callback_count(event)
  return #api.nvim_get_autocmds({ group = "Submonokai", event = event })
end

local function load_theme(transparent)
  theme.setup({ transparent = transparent })
  vim.cmd("colorscheme submonokai")
  check_focus(transparent)
  for _, event in ipairs({ "TextYankPost", "InsertEnter", "InsertLeave", "ColorScheme" }) do
    assert(callback_count(event) == 1, event)
  end
  for _, event in ipairs({ "FocusLost", "FocusGained" }) do
    assert(callback_count(event) == (transparent and 0 or 1), event)
  end
end

load_theme(true)
load_theme(false)
load_theme(true)
for _, transparent in ipairs({ true, false }) do
  load_theme(transparent)
  assert(not pcall(vim.cmd, "colorscheme submonokai_missing"))
  fire("ColorScheme") -- Refresh highlights without switching themes.
  assert(callback_count("InsertEnter") == 1, "refresh removed active callbacks")
  check_focus(transparent)

  vim.cmd("colorscheme default")
  local normal, cursorline = highlight("Normal"), highlight("CursorLine")
  for _, event in ipairs({ "FocusLost", "FocusGained", "InsertEnter", "InsertLeave" }) do
    fire(event)
    assert(vim.deep_equal(highlight("Normal"), normal), event .. " changed default Normal")
    assert(vim.deep_equal(highlight("CursorLine"), cursorline), event .. " changed default CursorLine")
  end
  assert(callback_count() == 0, "callbacks survived switch")
end

-- Switching inside a non-nested autocmd suppresses the ColorScheme event.
load_theme(false)
vim.cmd("autocmd User ThemeSwitch colorscheme default")
vim.cmd("doautocmd User ThemeSwitch")
local normal = highlight("Normal")
fire("FocusLost")
assert(vim.deep_equal(highlight("Normal"), normal), "FocusLost changed default after nested switch")
assert(callback_count() == 0, "stale callbacks survived focus change")
