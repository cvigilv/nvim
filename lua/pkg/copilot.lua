-- Copilot
vim.g.copilot_filetypes = { ["*"] = false }
vim.keymap.set("i", "<C-]>", "<Plug>(copilot-suggest)", {desc = "Trigger Copilot suggestion"})
