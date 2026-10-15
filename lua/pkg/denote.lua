-- Denote
vim.g.denote = {
  filetype = "markdown-yaml",
  directory = "/Users/carlos/the-system/The System/",
  prompts = { "title", "signature", "keywords" },
}

vim.cmd([[
hi! def link DenoteDate      Number
hi! def link DenoteSignature Type
hi! def link DenoteTitle     Title
hi! def link DenoteKeywords  WarningMsg
hi! def link DenoteExtension SpecialComment
]])

vim.keymap.set(
  "n",
  ",zf",
  "<CMD>Telescope denote search<CR>",
  { silent = true, noremap = true, desc = "Denote search" }
)

vim.keymap.set(
  "n",
  ",zl",
  "<CMD>Telescope denote insert_link<CR>",
  { silent = true, noremap = true, desc = "Denote link" }
)
