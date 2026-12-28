-- From the plugin root: nvim --headless -u NONE -i NONE -n -l tests/syntax.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.opt.runtimepath:append(vim.fn.getcwd() .. "/after")

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

-- Palette changes made before loading should reach the terminal colors.
local palette = require("submonokai.palette")
local term_red, term_bright_white = palette.term_red, palette.term_bright_white
palette.term_red, palette.term_bright_white = "#123456", "#654321"
vim.cmd.colorscheme("submonokai")
assert(vim.g.terminal_color_1 == "#123456" and vim.g.terminal_color_15 == "#654321", "ignored term_* changes")
palette.term_red, palette.term_bright_white = term_red, term_bright_white

-- Switching themes should remove those colors, but not the ones the next theme sets.
assert(not pcall(vim.cmd.colorscheme, "submonokai_missing"))
assert(vim.wait(1000, function()
  return vim.g.terminal_color_1 == "#123456"
end), "a missing theme cleared the terminal colors")
vim.cmd.colorscheme("default")
assert(vim.g.terminal_color_1 == nil, "terminal colors survived switch")
vim.cmd.colorscheme("unokai")
local unokai_red = vim.g.terminal_color_1
palette.term_red = unokai_red
vim.cmd.colorscheme("submonokai")
vim.o.wildignore = "*.vim" -- Hides unokai from completion, but it still loads.
vim.cmd.colorscheme("unokai")
vim.o.wildignore = ""
assert(unokai_red and vim.g.terminal_color_1 == unokai_red, "cleared a color set by the next theme")
palette.term_red = term_red

for _, italic in ipairs({ false, true }) do
  require("submonokai").setup({ italic_comments = italic })
  vim.cmd.colorscheme("submonokai")
  for _, name in ipairs({ "Comment", "SpecialComment", "@comment", "@lsp.type.comment" }) do
    assert((highlight(name).italic or false) == italic, name .. " ignored italic_comments")
  end
end

-- Overrides applied after the colorscheme should reach both syntax engines.
vim.api.nvim_set_hl(0, "Function", { fg = "#123456", bold = true })
for _, name in ipairs({ "@function.call", "@lsp.type.function", "@lsp.type.method" }) do
  assert(vim.deep_equal(highlight(name), highlight("Function")), name .. " ignored Function override")
end

-- `async` gets its own color without Tree-sitter, separate from `const`.
vim.cmd.colorscheme("submonokai")
vim.cmd("syntax on")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "const f = async () => 1" })
vim.bo.syntax = "javascript"
local function syntax_color(column)
  return vim.fn.synIDattr(vim.fn.synIDtrans(vim.fn.synID(1, column, 1)), "fg#"):upper()
end
assert(syntax_color(1) == palette.cyan and syntax_color(11) == palette.red, "wrong JavaScript async colors")
