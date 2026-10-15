-- Zotero citation picker
---@diagnostic disable-next-line: missing-fields
require("zotero").setup({
  zotero = "~/Zotero/zotero.sqlite",
  better_bibtex_db_path = nil,
  pdf_opener = "sioyek",
  ft = {
    org = {
      insert_key_formatter = function(citekey) return "[cite:@" .. citekey .. "]" end,
      locate_bib = function()
        local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        for _, line in ipairs(lines) do
          local location = line:match("#%+BIBLIOGRAPHY:%s*(.+)")
            or line:match("#%+bibliography:%s*(.+)")
          if location then return location end
        end
        return vim.fn.fnamemodify(vim.fn.expand("%"), ":r") .. ".bib"
      end,
    },
    typst = {
      insert_key_formatter = function(citekey) return "@" .. citekey end,
      locate_bib = function()
        local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        for _, line in ipairs(lines) do
          local location = line:match("^#bibliography%((.+)%)")
          if location then return location:sub(2, -2) end
        end
        return vim.fn.fnamemodify(vim.fn.expand("%"), ":r") .. ".bib"
      end,
    },
  },
})

vim.keymap.set(
  "n",
  ",fc",
  -- The zotero extension has no setup, so its picker options go here, not in
  -- telescope's `extensions` table.
  function()
    require("telescope").extensions.zotero.zotero({
      prompt_title = false,
      prompt_prefix = " Zotero >> ",
      previewer = false,
    })
  end,
  { silent = true, noremap = true, desc = "Citation" }
)
