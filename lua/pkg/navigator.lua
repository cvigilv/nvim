-- Window management
require("Navigator").setup({
  auto_save = nil,
  disable_on_zoom = true,
  mux = "auto",
})
local swm = require("swm")

vim.keymap.set(
  { "n", "t" },
  "<C-h>",
  function() return swm.h() or require("Navigator").left() end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  { "n", "t" },
  "<C-j>",
  function() return swm.j() or require("Navigator").up() end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  { "n", "t" },
  "<C-k>",
  function() return swm.k() or require("Navigator").down() end,
  { noremap = true, silent = true }
)
vim.keymap.set(
  { "n", "t" },
  "<C-l>",
  function() return swm.l() or require("Navigator").right() end,
  { noremap = true, silent = true }
)
