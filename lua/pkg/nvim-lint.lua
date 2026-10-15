-- Linters per language
require("lint").linters_by_ft = {
  lua = { "luacheck" },
  python = { "mypy" },
  sh = { "shellcheck" },
}

-- Autocommands
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  pattern = "*",
  callback = function() require("lint").try_lint() end,
  desc = "Automatic linting",
})
