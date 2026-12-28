local M = {}

local c = require("submonokai.palette")

M.setup = function(opts)
  opts = opts or {}

  local function opaque(color)
    if not opts.transparent then
      return color
    end
  end

  -- Groups missing here use Neovim's default links, such as @comment -> Comment.
  return {
    -- Editor UI
    Normal = { fg = c.fg, bg = opaque(c.bg) },
    NormalNC = { fg = c.fg, bg = c.black },  -- Dimmed background for inactive windows
    NormalFloat = { link = "Normal" },
    Cursor = { fg = c.bg, bg = c.fg },
    CursorLine = { bg = c.cursorline },
    CursorLineNr = { fg = c.yellow },
    CursorColumn = { link = "CursorLine" },
    ColorColumn = { link = "CursorLine" },
    LineNr = { fg = c.linenr, bg = opaque(c.black) },
    SignColumn = { bg = opaque(c.black) },
    WinSeparator = { fg = c.orange },
    Folded = { fg = c.comment, bg = c.fold },
    FoldColumn = { fg = c.comment },
    NonText = { fg = c.nontext },
    SpecialKey = { fg = c.orange },
    EndOfBuffer = { fg = c.bg },

    -- Search
    Search = { fg = c.black, bg = c.yellow },
    IncSearch = { fg = c.black, bg = c.orange },
    CurSearch = { link = "IncSearch" },

    -- Yank highlight
    YankHighlight = { fg = c.black, bg = c.yellow },

    -- Selection
    Visual = { bg = c.selection },

    -- Popup menu
    Pmenu = { fg = c.fg, bg = c.sidebar },
    PmenuSel = { fg = c.fg, bg = c.menu_sel },
    PmenuSbar = { bg = c.sidebar },
    PmenuThumb = { bg = c.selection },

    -- Status/Tab line
    StatusLine = { fg = c.fg, bg = c.statusline },
    StatusLineNC = { fg = c.comment, bg = c.statusline },
    TabLine = { fg = c.comment, bg = c.statusline },
    TabLineSel = { fg = c.fg, bg = c.bg },
    TabLineFill = { bg = c.statusline },
    WildMenu = { fg = c.black, bg = c.yellow },

    -- Messages
    ErrorMsg = { fg = c.red },
    WarningMsg = { fg = c.orange },
    OkMsg = { link = "DiagnosticOk" },
    MoreMsg = { fg = c.yellow },
    ModeMsg = { fg = c.yellow, bold = true },
    Question = { fg = c.yellow },

    -- Spelling
    SpellBad = { undercurl = true, sp = c.red },
    SpellCap = { undercurl = true, sp = c.blue },
    SpellLocal = { undercurl = true, sp = c.cyan },
    SpellRare = { undercurl = true, sp = c.magenta },

    -- Matching
    MatchParen = { fg = c.fg, bg = c.selection, bold = true },

    -- Diff
    DiffAdd = { fg = c.yellow },
    DiffChange = { fg = c.orange },
    DiffDelete = { fg = c.red },
    DiffText = { fg = c.yellow, bg = c.selection },
    Added = { fg = c.yellow },
    Changed = { fg = c.orange },
    Removed = { fg = c.red },
    diffFile = { fg = c.cyan },
    diffNewFile = { link = "Added" },
    diffOldFile = { link = "Removed" },

    -- Misc
    Directory = { fg = c.cyan },
    Title = { fg = c.red, bold = true },
    Conceal = { fg = c.comment },
    FloatBorder = { fg = c.grey },

    -- QuickFix/Location Lists
    QuickFixLine = { bg = c.selection },
    qfLineNr = { fg = c.yellow },
    qfFileName = { fg = c.cyan },

    -- Window/Buffer Management
    WinBar = { link = "Normal" },
    WinBarNC = { fg = c.comment, bg = opaque(c.bg) },

    -- Syntax (simplified - 5 main colors)
    Comment = { fg = c.comment, italic = opts.italic_comments ~= false },
    Constant = { fg = c.cyan },
    String = { fg = c.yellow },
    Character = { link = "String" },
    Number = { fg = c.blue },
    Identifier = { fg = c.fg },
    Function = { fg = c.yellow },
    Statement = { fg = c.red },
    Label = { fg = c.blue },
    Operator = { fg = c.magenta },
    Keyword = { fg = c.cyan },
    Exception = { fg = c.magenta },
    PreProc = { fg = c.cyan },
    Type = { fg = c.orange },
    StorageClass = { link = "Keyword" },
    Structure = { fg = c.white },
    Typedef = { link = "Keyword" },
    Special = { fg = c.magenta },
    SpecialChar = { fg = c.orange },
    Delimiter = { fg = c.fg },
    SpecialComment = { link = "Comment" },
    Debug = { fg = c.red },
    Ignore = { link = "Comment" },
    Error = { fg = c.red },
    Todo = { fg = c.orange, bold = true },

    -- Syntax files that bypass the standard groups for imports, async, escapes, and regex
    goImport = { link = "Include" },
    javaScriptAsync = { link = "@keyword.coroutine" }, -- from after/syntax/javascript.vim
    typescriptAsyncFor = { link = "@keyword.coroutine" },
    typescriptAsyncFuncKeyword = { link = "@keyword.coroutine" },
    typescriptObjectAsyncKeyword = { link = "@keyword.coroutine" },
    rustAsync = { link = "@keyword.coroutine" },
    rustAwait = { link = "@keyword.coroutine" },
    cssSpecialCharQ = { link = "SpecialChar" },
    cssSpecialCharQQ = { link = "SpecialChar" },
    cssUnicodeEscape = { link = "SpecialChar" },
    goSpecialString = { link = "SpecialChar" },
    javaScriptSpecial = { link = "SpecialChar" },
    jsonEscape = { link = "SpecialChar" },
    pythonEscape = { link = "SpecialChar" },
    rustEscape = { link = "SpecialChar" },
    typescriptSpecial = { link = "SpecialChar" },
    javaScriptRegexpString = { link = "@string.regexp" },
    typescriptRegexpString = { link = "@string.regexp" },

    -- TreeSitter highlights (simplified)
    ["@punctuation.special"] = { link = "Delimiter" },

    ["@constant.builtin"] = { link = "@constant" },
    ["@string.documentation"] = { fg = c.comment },

    ["@function.builtin"] = { fg = c.cyan },
    ["@constructor"] = { fg = c.cyan },

    ["@keyword.operator"] = { fg = c.red },
    ["@keyword.return"] = { link = "Statement" },
    ["@keyword.conditional"] = { link = "Conditional" },
    ["@keyword.repeat"] = { link = "Repeat" },
    ["@keyword.exception"] = { link = "Exception" },

    ["@type.builtin"] = { link = "@type" },
    ["@module"] = { fg = c.yellow },
    ["@attribute"] = { fg = c.yellow },

    ["@variable"] = { link = "Identifier" },
    ["@variable.builtin"] = { fg = c.red },
    ["@variable.parameter"] = { fg = c.orange },

    -- Markup
    ["@markup.heading"] = { fg = c.orange, bold = true },
    ["@markup.link"] = { fg = c.cyan, underline = true },
    ["@markup.link.label"] = { fg = c.cyan },
    ["@markup.list"] = { fg = c.red },
    ["@markup.list.checked"] = { fg = c.yellow },
    ["@markup.list.unchecked"] = { fg = c.comment },
    ["@markup.quote"] = { fg = c.comment, italic = true },
    ["@markup.raw"] = { fg = c.yellow },

    ["@tag.attribute"] = { fg = c.yellow },
    ["@tag.delimiter"] = { link = "Delimiter" },

    -- Language-specific TreeSitter highlights
    -- Python
    ["@attribute.python"] = { fg = c.yellow, italic = true },
    ["@attribute.builtin.python"] = { link = "@attribute.python" },

    -- Lua
    ["@keyword.luadoc"] = { fg = c.magenta, italic = true },

    -- JSON/JSONC
    ["@label.json"] = { fg = c.red },
    ["@label.jsonc"] = { link = "@label.json" },

    -- Go/C labels
    ["@label.c"] = { fg = c.cyan, italic = true },
    ["@label.go"] = { link = "@label.c" },

    -- TypeScript/JavaScript
    ["@keyword.import"] = { link = "Include" },
    ["@keyword.coroutine"] = { fg = c.red },

    -- HTML/JSX
    ["@tag.builtin"] = { link = "@tag" },

    -- Additional TreeSitter groups
    ["@character.special"] = { link = "Special" },

    -- LSP Semantic tokens
    -- Types
    ["@lsp.type.typeParameter"] = { link = "@lsp.type.parameter" },

    -- Functions and Methods
    ["@lsp.type.macro"] = { fg = c.cyan },

    -- Keywords and Language Constructs
    ["@lsp.type.keyword"] = {}, -- Tree-sitter tells if, return, and other keywords apart
    ["@lsp.type.modifier"] = { fg = c.cyan },

    -- Literals
    ["@lsp.type.boolean"] = { link = "Boolean" },

    -- Additional LSP Types
    ["@lsp.type.event"] = { fg = c.orange },
    ["@lsp.type.formatSpecifier"] = { link = "SpecialChar" },
    ["@lsp.type.escapeSequence"] = { link = "@string.escape" },
    ["@lsp.type.label"] = { link = "@label" },
    ["@lsp.type.selfKeyword"] = { link = "@variable.builtin" },
    ["@lsp.type.selfParameter"] = { link = "@variable.builtin" },

    -- LSP Modifiers
    ["@lsp.mod.mutable"] = { underline = true },
    ["@lsp.mod.unsafe"] = { fg = c.red, bold = true },

    -- Type-Modifier Combinations (for built-in/standard library items)
    ["@lsp.typemod.function.defaultLibrary"] = { fg = c.cyan },
    ["@lsp.typemod.method.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.constant"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.property.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },

    -- Language-specific semantic tokens
    ["@lsp.typemod.function.builtin"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.global"] = { fg = c.fg },
    ["@lsp.typemod.variable.static"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.method.static"] = { link = "@lsp.typemod.function.defaultLibrary" },

    -- LSP References and Signatures
    LspReferenceText = { bg = c.selection, underline = true },
    LspSignatureActiveParameter = { bg = c.selection },
    LspInlayHint = { fg = c.comment, italic = true },
    LspCodeLens = { link = "LspInlayHint" },

    -- Diagnostics
    DiagnosticError = { fg = c.diag_error },
    DiagnosticWarn = { fg = c.diag_warn },
    DiagnosticInfo = { fg = c.diag_info },
    DiagnosticHint = { fg = c.diag_hint },
    DiagnosticOk = { fg = c.yellow },
    DiagnosticUnderlineError = { undercurl = true, sp = c.diag_error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.diag_warn },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.diag_info },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.diag_hint },
    DiagnosticUnderlineOk = { undercurl = true, sp = c.yellow },
    DiagnosticDeprecated = { strikethrough = true },
    DiagnosticUnnecessary = { undercurl = true, sp = c.comment, italic = true },

    -- Git Signs
    GitSignsAdd = { fg = c.yellow },
    GitSignsChange = { fg = c.orange },
    GitSignsDelete = { fg = c.red },
    GitSignsAddLn = { fg = c.black, bg = c.yellow },
    GitSignsChangeLn = { fg = c.black, bg = c.orange },
    GitSignsCurrentLineBlame = { fg = c.comment },

    -- NvimTree
    NvimTreeNormal = { fg = c.fg, bg = opaque(c.sidebar) },
    NvimTreeRootFolder = { fg = c.magenta, bold = true },
    NvimTreeGitDirtyIcon = { fg = c.orange },
    NvimTreeGitNewIcon = { fg = c.yellow },
    NvimTreeFolderIcon = { fg = c.cyan },
    NvimTreeIndentMarker = { fg = c.nontext },
    NvimTreeEmptyFolderName = { fg = c.comment },
    NvimTreeFolderName = { fg = c.fg },
    NvimTreeSpecialFile = { fg = c.cyan, underline = true },
    NvimTreeOpenedFolderName = { link = "NvimTreeFolderName" },
    NvimTreeCursorLine = { link = "Visual" },
    NvimTreeWinSeparator = { fg = c.sidebar, bg = opaque(c.sidebar) },

    -- Telescope
    TelescopeNormal = { link = "Normal" },
    TelescopeBorder = { fg = c.grey },
    TelescopePromptPrefix = { fg = c.magenta },
    TelescopeSelectionCaret = { link = "TelescopePromptPrefix" },
    TelescopeSelection = { link = "Visual" },
    TelescopeMatching = { fg = c.yellow, bold = true },

    -- nvim-cmp
    CmpItemAbbr = { fg = c.fg },
    CmpItemAbbrMatch = { fg = c.yellow, bold = true },
    CmpItemAbbrMatchFuzzy = { link = "CmpItemAbbrMatch" },
    CmpItemKind = { fg = c.cyan },
    CmpItemMenu = { fg = c.comment },
    CmpItemKindMethod = { fg = c.yellow },
    CmpItemKindFunction = { link = "CmpItemKindMethod" },
    CmpItemKindConstructor = { link = "CmpItemKind" },
    CmpItemKindVariable = { link = "CmpItemAbbr" },
    CmpItemKindClass = { link = "CmpItemKind" },
    CmpItemKindInterface = { link = "CmpItemKind" },
    CmpItemKindModule = { link = "CmpItemAbbr" },
    CmpItemKindProperty = { link = "CmpItemAbbr" },
    CmpItemKindKeyword = { link = "CmpItemKind" },
    CmpItemKindText = { link = "CmpItemAbbr" },
    CmpItemKindSnippet = { fg = c.orange },
    CmpItemKindConstant = { link = "CmpItemKind" },

    -- Indent Blankline
    IblIndent = { fg = c.nontext },
    IblScope = { fg = c.comment },

    -- Which-key
    WhichKey = { fg = c.cyan },
    WhichKeyGroup = { link = "WhichKey" },
    WhichKeyDesc = { fg = c.fg },
    WhichKeySeparator = { fg = c.comment },

    -- Lazy.nvim
    LazyH1 = { fg = c.black, bg = c.cyan, bold = true },
    LazyButton = { fg = c.fg, bg = c.selection },
    LazyButtonActive = { fg = c.black, bg = c.yellow },
    LazySpecial = { fg = c.cyan },

    -- Mason
    MasonHeader = { link = "LazyH1" },
    MasonHighlight = { link = "LazySpecial" },
    MasonHighlightBlock = { fg = c.black, bg = c.cyan },
    MasonHighlightBlockBold = { link = "LazyH1" },
    MasonMuted = { fg = c.comment },
    MasonMutedBlock = { link = "Visual" },

    -- Neogit
    NeogitBranch = { fg = c.blue, bold = true },
    NeogitRemote = { fg = c.cyan },
    NeogitObjectId = { fg = c.orange },
    NeogitGraphAuthor = { fg = c.yellow },
    NeogitTagName = { fg = c.yellow },
    NeogitTagDistance = { fg = c.yellow },
    NeogitCursorLine = { bg = c.selection },
    NeogitCommitViewHeader = { fg = c.black, bg = c.orange },
    NeogitActiveItem = { fg = c.black, bg = c.orange, bold = true },
    -- Commit popup flags
    NeogitPopupSwitchEnabled = { fg = c.orange },
    NeogitPopupSwitchDisabled = { fg = c.comment },
    -- Graph colors
    NeogitGraphRed = { fg = c.red },
    NeogitGraphWhite = { fg = c.fg },
    NeogitGraphYellow = { fg = c.yellow },
    NeogitGraphGreen = { fg = c.green },
    NeogitGraphCyan = { fg = c.cyan },
    NeogitGraphBlue = { fg = c.blue },
    NeogitGraphPurple = { fg = c.magenta },
    NeogitGraphGray = { fg = c.comment },
    NeogitGraphOrange = { fg = c.orange },

    -- Rainbow Delimiters
    RainbowDelimiterRed = { fg = c.red },
    RainbowDelimiterYellow = { fg = c.yellow },
    RainbowDelimiterBlue = { fg = c.blue },
    RainbowDelimiterOrange = { fg = c.orange },
    RainbowDelimiterGreen = { fg = c.green },
    RainbowDelimiterViolet = { fg = c.magenta },
    RainbowDelimiterCyan = { fg = c.cyan },
  }
end

return M
