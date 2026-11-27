---@module "colors.claro"
---@author Carlos Vigil-Vásquez
---@license MIT 2026

vim.cmd("highlight clear")
vim.o.background = "light"
vim.g.color_name = "claro"

local base = require("zenbones")
local lush = require("lush")

-- Define base colors
local is_dark = vim.o.background == "dark"
local bg = is_dark and "#000000" or "#ffffff"
local accent = lush.hsluv("#008ec4")
local counter = lush.hsluv("#c18401").mix(accent, 25)

-- Define and apply lush specs
local specs = lush.extends({ base }).with(function(injected_functions)
  local sym = injected_functions.sym
  return {
    Folded({}),
    OutOfBounds({ bg = base.Normal.bg.darken(3).desaturate(20) }),
    AfueraOOB({ OutOfBounds, fg = base.Removed.fg }),
    ColorColumn({ OutOfBounds }),
    MsgArea({ bg = bg }),
    ModeArea({ bg = bg }),
    TabLineFill({ bg = bg }),
    NormalFloat({ bg = base.Normal.bg.darken(3).desaturate(20) }),
    FloatBorder({ fg = base.Normal.bg, bg = base.Normal.bg.darken(3).desaturate(20) }),
    NormalNC({ base.Normal }),
    StatusLine({ base.StatusLine, bold = true }),
    StatusLineNC({ base.StatusLineNC, italic = true }),
    String({ fg = accent.saturation(100), italic = true }),
    Number({ fg = accent.saturation(100) }),
    sym("Function")({ fg = counter.saturation(100) }),
    sym("Special")({ fg = counter.saturation(100) }),

    -- TODO: Replace the default menu highlight groups (Pmenu & co.) with this values
    BlinkCmpMenuBorder({ fg = base.Normal.bg, bg = base.Normal.bg.darken(5) }),
    BlinkCmpMenu({ fg = base.Pmenu.fg, bg = base.Normal.bg.darken(5) }),
    BlinkCmpMenuSelection({ bg = base.Visual.bg, bold = true }),
    BlinkCmpKind({ fg = base.Comment.fg, bg = base.Normal.bg.darken(5), italic = true }),
    BlinkCmpDocBorder({ fg = base.Normal.bg, bg = base.Normal.bg.darken(5) }),
    BlinkCmpDoc({ fg = base.Pmenu.fg, bg = base.Normal.bg.darken(5) }),
  }
end)
lush.apply(lush.compile(specs))

-- Additional highlight groups
vim.cmd("hi! link @org.keyword.face.TODO DiagnosticVirtualTextError")
vim.cmd("hi! link @org.keyword.face.NEXT DiagnosticVirtualTextHint")
vim.cmd("hi! link @org.keyword.face.PROG DiagnosticVirtualTextWarn")
vim.cmd("hi! link @org.keyword.face.DONE DiagnosticVirtualTextOk")
vim.cmd("hi! link @org.keyword.face.CNCL DiagnosticVirtualTextOk")
vim.cmd(
  "hi! @org.keyword.face.INTR.org guibg=#000000 guifg=#ffffff"
    .. (is_dark and " gui=reverse cterm=reverse" or "")
)
