local conform = require("conform")

-- Formatters per language
local formatters = {
  ["*"] = { "trim_whitespace", "trim_newlines" },
  bib = { "bibtex-tidy" },
  json = { "jq" },
  julia = { "runic" },
  lua = { "stylua" },
  markdown = { "injected" },
  python = { "ruff" },
  sh = { "shfmt" },
  typst = { "typstyle" },
}

-- Custom formatters
conform.formatters = {
  runic = {
    command = "julia",
    args = { "--project=@runic", "-e", "using Runic; exit(Runic.main(ARGS))" },
  },
}

conform.setup({
  notify_on_error = true,
  notify_no_formatters = false,
  default_format_opts = {
    quiet = true,
    lsp_fallback = "first",
    timeout_ms = 10000,
  },
})
for ft, tools in pairs(formatters) do
  conform.formatters_by_ft[ft] = tools
end

-- Keymaps
vim.keymap.set(
  "n",
  "<leader>lf",
  function() require("conform").format({ async = true }) end,
  { desc = "Format buffer" }
)
