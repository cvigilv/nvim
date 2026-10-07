local conform = require("conform")
local lint = require("lint")

-- Tools per language
local languages = {
  ["*"] = { formatter = { "trim_whitespace", "trim_newlines" }, linter = nil },
  bib = { formatter = { "bibtex-tidy" }, linter = nil },
  json = { formatter = { "jq" }, linter = nil },
  julia = { formatter = { "runic" }, linter = nil },
  lua = { formatter = { "stylua" }, linter = { "luacheck" } },
  markdown = { formatter = { "injected" }, linter = nil },
  python = { formatter = { "ruff" }, linter = { "mypy" } },
  sh = { formatter = { "shfmt" }, linter = { "shellcheck" } },
  typst = { formatter = { "typstyle" }, linter = nil },
}

-- Custom formatters
conform.formatters = {
  runic = {
    command = "julia",
    args = { "--project=@runic", "-e", "using Runic; exit(Runic.main(ARGS))" },
  },
}

-- Tool configuration
lint.linters_by_ft = {}
conform.setup({
  notify_on_error = true,
  notify_no_formatters = false,
  default_format_opts = {
    quiet = true,
    lsp_fallback = "first",
    timeout_ms = 10000,
  },
})
for ft, tools in pairs(languages) do
  conform.formatters_by_ft[ft] = tools["formatter"]
  if tools.linter then table.insert(lint.linters_by_ft, { [ft] = tools.linter }) end
end

-- Autocommands
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  pattern = "*",
  callback = function() require("lint").try_lint() end,
  desc = "Automatic linting",
})

-- Keymaps
vim.keymap.set(
  "n",
  "<leader>lf",
  function() require("conform").format({ async = true }) end,
  { desc = "Format buffer" }
)

-- Completion
require("mini.completion").setup({
  lsp_completion = { source_func = "omnifunc" },
  fallback_action = "",
})

-- Git
require("resolve").setup()

-- Docstrings
require("neogen").setup({
  enabled = true,
  languages = {
    lua = { template = { annotation_convention = "emmylua" } },
    python = { template = { annotation_convention = "numpydoc" } },
  },
})

-- Keymaps
vim.keymap.set(
  "n",
  "<Leader>ld",
  function() require("neogen").generate({ type = "func" }) end,
  { desc = "Generate function docstring", noremap = true, silent = true }
)

vim.keymap.set("n", "<Leader>lD", function()
  vim.ui.select(
    { "class", "func", "type", "file" },
    { prompt = "Select docstring to generate:" },
    function(choice) require("neogen").generate({ type = choice }) end
  )
end, { desc = "Pick docstring to generate", noremap = true, silent = true })

-- Slime
vim.g.slime_target = "tmux"
vim.g.slime_paste_file = vim.api.nvim_eval("tempname()")
vim.g.slime_default_config = {
  socket_name = "default",
  target_pane = "{right-of}",
}
vim.g.slime_bracketed_paste = true
