local M = {}

local hl = vim.hl or vim.highlight
local highlight_yank = hl.hl_op or hl.on_yank

local TRANSPARENTS = {
  "Normal",
  "SignColumn",
  "NvimTreeNormal",
  "NvimTreeVertSplit",
}

local function apply_term_colors(colors)
  vim.g.terminal_color_0 = colors.term_black
  vim.g.terminal_color_1 = colors.term_red
  vim.g.terminal_color_2 = colors.term_green
  vim.g.terminal_color_3 = colors.term_yellow
  vim.g.terminal_color_4 = colors.term_blue
  vim.g.terminal_color_5 = colors.term_magenta
  vim.g.terminal_color_6 = colors.term_cyan
  vim.g.terminal_color_7 = colors.term_white
  vim.g.terminal_color_8 = colors.term_bright_black
  vim.g.terminal_color_9 = colors.term_bright_red
  vim.g.terminal_color_10 = colors.term_bright_green
  vim.g.terminal_color_11 = colors.term_bright_yellow
  vim.g.terminal_color_12 = colors.term_bright_blue
  vim.g.terminal_color_13 = colors.term_bright_magenta
  vim.g.terminal_color_14 = colors.term_bright_cyan
  vim.g.terminal_color_15 = colors.term_bright_white
  vim.g.terminal_color_background = colors.bg
  vim.g.terminal_color_foreground = colors.fg
end

local function apply(opts, colors)
  apply_term_colors(colors)
  local groups = require("submonokai.groups").setup()

  if opts.transparent then
    for _, group in ipairs(TRANSPARENTS) do
      groups[group].bg = nil
    end
  end

  if not opts.italic_comments then
    if groups["Comment"] then
      groups["Comment"].italic = nil
    end
    if groups["@comment"] then
      groups["@comment"].italic = nil
    end
    if groups["SpecialComment"] then
      groups["SpecialComment"].italic = nil
    end
  end

  for group, setting in pairs(groups) do
    vim.api.nvim_set_hl(0, group, setting)
  end
end

-- :highlight updates just guibg. Leave user links and intervening changes intact.
local function background_dimmer(group, color)
  local id = vim.fn.hlID(group)
  local original
  return function(dim)
    if vim.fn.synIDtrans(id) ~= id then
      original = nil
      return
    end

    local bg = vim.fn.synIDattr(id, "bg#", "gui")
    if dim and not original then
      original = bg == "" and "NONE" or bg
      vim.cmd.highlight(group, "guibg=" .. color)
    elseif not dim and original then
      if bg == color:lower() then
        vim.cmd.highlight(group, "guibg=" .. original)
      end
      original = nil
    end
  end
end

local function setup_autocmds(opts, colors)
  local augroup = vim.api.nvim_create_augroup("Submonokai", { clear = true })

  -- ColorScheme can be replayed or suppressed, so check the active theme
  -- before applying any highlights as well as when a switch is announced.
  local function on(events, options)
    local callback = options.callback
    options.group = augroup
    options.callback = function(event)
      if vim.g.colors_name ~= "submonokai" then
        vim.api.nvim_clear_autocmds({ group = augroup })
      elseif callback then
        callback(event)
      end
    end
    vim.api.nvim_create_autocmd(events, options)
  end

  on("ColorScheme", { desc = "Clear Submonokai callbacks when switching themes" })

  on("TextYankPost", {
    desc = "Highlight yanked text",
    callback = function()
      highlight_yank({
        higroup = 'YankHighlight',
        timeout = 200,
      })
    end,
  })

  -- Dim opaque backgrounds with `set -g focus-events on` in tmux.conf.
  if not opts.transparent then
    local dim_normal = background_dimmer("Normal", colors.black)
    on({ "FocusLost", "FocusGained" }, {
      desc = "Dim the background while unfocused",
      callback = function(event)
        dim_normal(event.event == "FocusLost")
      end,
    })
  end

  -- Ctrl-C skips InsertLeave, but still triggers ModeChanged.
  local dim_cursorline = background_dimmer("CursorLine", colors.black)
  on("ModeChanged", {
    pattern = { "*:[iR]*", "[iR]*:*" },
    desc = "Dim the cursor line in insert mode",
    callback = function()
      dim_cursorline(vim.v.event.new_mode:match("^[iR]") ~= nil)
    end,
  })
end

M.opts = {
  italic_comments = true,
  transparent = false,
}

M.setup = function(opts)
  M.opts = vim.tbl_deep_extend("force", M.opts, opts or {})
end

M.load = function()
  if vim.fn.has("nvim-0.8") ~= 1 then
    vim.notify("submonokai: requires neovim 0.8 or higher")
    return
  end

  if vim.g.colors_name then
    vim.cmd("hi clear")
  end

  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = "dark"
  vim.o.termguicolors = true
  vim.g.colors_name = "submonokai"

  local colors = require("submonokai.palette")
  apply(M.opts, colors)
  setup_autocmds(M.opts, colors)
end

return M
