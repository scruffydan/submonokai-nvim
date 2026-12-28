local M = {}

-- Terminal colors by ANSI number (0-15)
local function term_colors(colors)
  local result = {}
  for i, name in ipairs({ "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }) do
    result[i - 1] = colors["term_" .. name]
    result[i + 7] = colors["term_bright_" .. name]
  end
  return result
end

local function apply(opts, colors)
  for i, color in pairs(term_colors(colors)) do
    vim.g["terminal_color_" .. i] = color
  end
  for group, setting in pairs(require("submonokai.groups").setup(opts)) do
    vim.api.nvim_set_hl(0, group, setting)
  end
end

-- Update just the background. Leave user links and intervening changes intact.
local function background_dimmer(group, color)
  local dimmed = vim.api.nvim_get_color_by_name(color)
  local original
  -- Unlike nvim_set_hl, :highlight keeps separate cterm styles and allows "bg" when Normal has none.
  local function set_bg(bg)
    vim.cmd.highlight({ args = { group, "guibg=" .. vim.fn.string(bg) } })
  end
  return function(dim)
    local current = vim.api.nvim_get_hl(0, { name = group })
    if current.link then
      original = nil
    elseif dim and not original then
      -- Unlike nvim_get_hl, synIDattr keeps names such as "bg" and "DarkBlue".
      original = vim.fn.synIDattr(vim.fn.hlID(group), "bg", "gui")
      if original == "" then
        original = "NONE"
      elseif group == "Normal" and original:lower():find("^b[ga]") then
        original = ("#%06x"):format(current.bg) -- "bg" would refer to the dimmed color.
      end
      set_bg(color)
    elseif not dim and original then
      if current.bg == dimmed then
        set_bg(original)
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
        for i, color in pairs(term_colors(colors)) do
          -- Keep a color that the new theme or the user has set.
          if vim.g["terminal_color_" .. i] == color then
            vim.g["terminal_color_" .. i] = nil
          end
        end
      elseif callback then
        callback(event)
      end
    end
    vim.api.nvim_create_autocmd(events, options)
  end

  on("ColorScheme", { desc = "Clean up when switching themes" })

  on("TextYankPost", {
    desc = "Highlight yanked text",
    callback = function()
      vim.hl.hl_op({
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
      dim_cursorline(vim.api.nvim_get_mode().mode:find("^[iR]") ~= nil)
    end,
  })
end

local defaults = {
  italic_comments = true,
  transparent = false,
}

M.setup = function(opts)
  M.opts = vim.tbl_extend("force", defaults, opts or {})
end
M.setup()

M.load = function()
  if vim.fn.has("nvim-0.13") ~= 1 then
    vim.notify("submonokai: requires Neovim 0.13 or higher", vim.log.levels.ERROR)
    return
  end

  vim.o.background = "dark"
  vim.cmd.highlight("clear")
  vim.o.termguicolors = true
  vim.g.colors_name = "submonokai"

  local colors = require("submonokai.palette")
  apply(M.opts, colors)
  setup_autocmds(M.opts, colors)
end

return M
