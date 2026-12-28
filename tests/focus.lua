-- Neovim 0.13, from the plugin root: nvim --headless -u NONE -i NONE -n -l tests/focus.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local colors = require("submonokai.palette")
local bg = vim.api.nvim_get_color_by_name(colors.bg)
local black = vim.api.nvim_get_color_by_name(colors.black)

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function callback_count()
  return #vim.api.nvim_get_autocmds({ group = "Submonokai" })
end

local function check_focus(focused, unfocused)
  local normal = highlight("Normal")
  assert(normal.bg == focused, "unexpected initial background")
  vim.cmd.doautocmd("FocusLost")
  vim.cmd.doautocmd("FocusLost")
  local dimmed = vim.deepcopy(normal)
  dimmed.bg = unfocused
  assert(vim.deep_equal(highlight("Normal"), dimmed), "FocusLost should only change the background")
  vim.cmd.doautocmd("FocusGained")
  assert(vim.deep_equal(highlight("Normal"), normal), "FocusGained failed to restore Normal")
end

local function check_insert(keys, dim)
  local original = highlight("CursorLine")
  local during
  vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "n:[iR]*",
    once = true,
    callback = function()
      during = highlight("CursorLine")
    end,
  })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "nx", false)
  local expected = vim.deepcopy(original)
  if dim then
    expected.bg = black
  end
  assert(vim.deep_equal(during, expected), keys .. " unexpected highlight during insert")
  assert(vim.deep_equal(highlight("CursorLine"), original), keys .. " failed to restore CursorLine")
end

local function check_default()
  local normal, cursorline = highlight("Normal"), highlight("CursorLine")
  for _, event in ipairs({ "FocusLost", "FocusGained" }) do
    vim.cmd.doautocmd(event)
    assert(vim.deep_equal(highlight("Normal"), normal), event .. " changed default Normal")
    assert(vim.deep_equal(highlight("CursorLine"), cursorline), event .. " changed default CursorLine")
  end
  check_insert("i<C-c>", false)
  assert(callback_count() == 0, "callbacks survived switch")
end

vim.cmd.colorscheme("submonokai")
check_focus(bg, black) -- Default configuration before setup.
check_insert("i<C-c>", true)
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#222222", bold = true })
check_focus(0x222222, black)
vim.cmd.doautocmd("FocusLost")
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#333333" })
vim.cmd.doautocmd("FocusGained")
assert(highlight("Normal").bg == 0x333333, "FocusGained overwrote a newer background")
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#222222", bold = true, cterm = { italic = true } })
check_focus(0x222222, black) -- Separate terminal styles survive.
for _, name in ipairs({ "bg", "DarkBlue" }) do
  vim.api.nvim_set_hl(0, "CursorLine", { bg = name })
  check_insert("i<C-c>", true)
  assert(vim.fn.synIDattr(vim.fn.hlID("CursorLine"), "bg", "gui") == name, "lost background name " .. name)
end
vim.cmd.doautocmd("ModeChanged n:i") -- Plugins can fire this without changing the mode.
assert(vim.fn.synIDattr(vim.fn.hlID("CursorLine"), "bg", "gui") == "DarkBlue", "faked ModeChanged dimmed CursorLine")
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#222222" })
vim.api.nvim_set_hl(0, "Normal", { bg = "bg", update = true })
check_focus(0x222222, black) -- "bg" on Normal refers to itself.
vim.cmd("highlight Normal guibg=NONE")
vim.cmd("highlight Normal guibg=bg")
check_focus(nil, black) -- Here it refers to nothing.
vim.api.nvim_set_hl(0, "CursorLine", { link = "Visual" })
check_insert("i<Esc>", false)
assert(vim.api.nvim_get_hl(0, { name = "CursorLine" }).link == "Visual", "lost CursorLine link")

for _, transparent in ipairs({ true, false }) do
  require("submonokai").setup({ transparent = transparent })
  vim.cmd.colorscheme("submonokai")
  local count = callback_count()
  vim.cmd.colorscheme("submonokai")
  assert(not pcall(vim.cmd.colorscheme, "submonokai_missing"))
  vim.cmd.doautocmd("ColorScheme")
  assert(count > 0 and callback_count() == count, "reload or refresh changed callbacks")
  if transparent then
    check_focus(nil, nil)
    vim.cmd("highlight CursorLine guibg=bg") -- Normal has no background to resolve this.
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("i<Esc>", true, false, true), "nx", false)
    assert(vim.fn.synIDattr(vim.fn.hlID("CursorLine"), "bg", "gui") == "bg", "lost transparent CursorLine")
  else
    check_focus(bg, black)
  end

  vim.api.nvim_set_hl(0, "CursorLine", { underline = true, sp = "#abcdef" })
  check_insert("i<Esc>", true)
  check_insert("R<C-c>", true)

  vim.cmd.colorscheme("default")
  assert(callback_count() == 0, "ColorScheme did not clear callbacks")
  assert(vim.g.terminal_color_1 == nil, "terminal colors survived switch")
  check_default()
end

-- Reloading in insert mode keeps the cursor line dim, and keeps the user's own color.
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "submonokai",
  callback = function()
    vim.api.nvim_set_hl(0, "CursorLine", { bg = "#223344" })
  end,
})
vim.cmd.colorscheme("submonokai")
local reloaded
vim.keymap.set("i", "<F2>", function()
  vim.cmd.colorscheme("submonokai")
  reloaded = highlight("CursorLine").bg
end)
vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("i<F2><Esc>", true, false, true), "mx", false)
assert(reloaded == black, "reload in insert mode brightened CursorLine")
assert(highlight("CursorLine").bg == 0x223344, "reload in insert mode lost a custom CursorLine")

vim.cmd("noautocmd colorscheme default")
check_default()

vim.cmd.colorscheme("submonokai")
vim.o.background = "light" -- Neovim drops the theme without a ColorScheme event.
assert(callback_count() == 0 and vim.g.terminal_color_1 == nil, "light background did not clean up")
