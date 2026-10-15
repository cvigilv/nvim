-- Parsers used by writing previews and syntax-aware editing. Install the
-- parsers bundled with Neovim too, since Bob's runtime may find stale parsers
-- under /usr/local before the ones shipped with the current nightly build.
local parsers = {
  "c",
  "julia",
  "latex",
  "lua",
  "make",
  "markdown",
  "query",
  "typst",
  "vim",
  "vimdoc",
}
require("nvim-treesitter").install(parsers)
