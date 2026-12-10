---@module "pkg"
---@author Carlos Vigil-Vásquez
---@license MIT 2025

-- Helpers
local gh = function(x) return "https://github.com/" .. x end

-- Local plugins are loaded from their working trees in $GITDIR, not installed by vim.pack.
local cvv = function(name)
  local gitdir = os.getenv("GITDIR")
  if not gitdir or gitdir == "" then error("[pack] GITDIR is not set; cannot load local plugins") end
  local path = vim.fs.joinpath(vim.fs.abspath(gitdir), name)
  if vim.fn.isdirectory(path) == 0 then error("[pack] Local plugin not found: " .. path) end
  vim.opt.runtimepath:prepend(path)
  local after = vim.fs.joinpath(path, "after")
  if vim.fn.isdirectory(after) == 1 then vim.opt.runtimepath:append(after) end
end

-- Ensure packages are installed
vim.pack.add({
  -- Libraries
  gh("kkharji/sqlite.lua"),
  gh("rktjmp/lush.nvim"),

  -- Navigation
  gh("hrsh7th/nvim-swm"),
  gh("numToStr/Navigator.nvim"),
  gh("stevearc/oil.nvim"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-lua/plenary.nvim"),
  gh("nvim-telescope/telescope.nvim"),
  gh("nvim-orgmode/telescope-orgmode.nvim"),
  gh("nvim-telescope/telescope-ui-select.nvim"),
  gh("yorickpeterse/nvim-jump"),
  gh("unblevable/quick-scope"),

  -- UI
  gh("Aasim-A/scrollEOF.nvim"),
  gh("stevearc/quicker.nvim"),
  gh("folke/which-key.nvim"),
  gh("hernancerm/bareline.nvim"),
  gh("folke/zen-mode.nvim"),
  gh("folke/twilight.nvim"),
  gh("zenbones-theme/zenbones.nvim"),

  -- PKM
  gh("nvim-orgmode/orgmode"),
  gh("xav-ie/himalaya-nvim"),
  gh("HakonHarnes/img-clip.nvim"),
  gh("folke/snacks.nvim"),

  -- Syntax
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("nvim-treesitter/nvim-treesitter-textobjects"),
  -- gh("kaarmu/typst.vim"),
  gh("chomosuke/typst-preview.nvim"),

  -- Tooling
  gh("echasnovski/mini.completion"),
  gh("folke/lazydev.nvim"),
  gh("danymat/neogen"),
  gh("lewis6991/gitsigns.nvim"),
  gh("mfussenegger/nvim-lint"),
  gh("stevearc/conform.nvim"),
  gh("spacedentist/resolve.nvim"),
  gh("jpalardy/vim-slime"),

  -- LLM
  gh("github/copilot.vim"),
  gh("olimorris/codecompanion.nvim"),
})

-- Local plugins
cvv("jason.nvim")
cvv("telescope-zotero.nvim")
cvv("denote.nvim")
cvv("diferente.nvim")
cvv("esqueleto.nvim")
cvv("slime-peek.nvim")
cvv("afuera.nvim")

-- Add commands for vim.pack
vim.api.nvim_create_user_command("Pack", function(opts)
  -- Core
  local _tbl = require("lib.tables")
  local cmd = opts.fargs
  if #cmd == 0 then
    error("[pack] No operation specified")
  elseif cmd[1] == "add" then
    vim.pack.add(_tbl.tbl_slice(cmd, 2))
  elseif cmd[1] == "delete" then
    vim.pack.del(_tbl.tbl_slice(cmd, 2))
  elseif cmd[1] == "update" then
    local pkgs = nil
    if #cmd > 1 then pkgs = _tbl.tbl_slice(cmd, 2) end
    vim.pack.update(pkgs)
  elseif cmd[1] == "sync" then
    vim.pack.update(nil, { target = "lockfile" })
  elseif cmd[1] == "clean" then
    local toclean = vim
      .iter(vim.pack.get())
      :filter(function(x) return not x.active end)
      :map(function(x) return x.spec.name end)
      :totable()
    if #toclean == 0 then
      print("No packages to clean")
    else
      print("Cleaning packages: " .. table.concat(toclean, ", "))
      vim.pack.del(toclean)
    end
  else
    error("[pack] Unsupported operation " .. opts.fargs[1])
  end
end, {
  desc = "Pack user commands",
  nargs = "*",
  complete = require("lib.cmds").make_user_completion({
    "add",
    ["update"] = vim.iter(vim.pack.get()):map(function(e) return e.spec.name end):totable(),
    ["delete"] = vim.iter(vim.pack.get()):map(function(e) return e.spec.name end):totable(),
    "clean",
    "sync",
  }, false, true),
})

-- Ensure libraries are setup before anything else
vim.g.sqlite_clib_path = "/opt/homebrew/Cellar/sqlite/3.49.1/lib/libsqlite3.dylib"

-- Configure packages, one module per package under lua/pkg/. Order matters:
-- denote sets vim.g.denote, which img-clip and esqueleto read.
local configs = {
  -- Syntax
  "nvim-treesitter",
  "nvim-treesitter-textobjects",
  "typst-preview",
  -- PKM
  "denote",
  "orgmode",
  "correo",
  "snacks",
  "img-clip",
  -- Tooling
  "conform",
  "gitsigns",
  "nvim-lint",
  "mini-completion",
  "resolve",
  "neogen",
  "vim-slime",
  -- UI
  "zenbones",
  "bareline",
  -- Navigation
  "zotero",
  "telescope",
  "navigator",
  "oil",
  "quick-scope",
  -- AI
  "copilot",
  "codecompanion",
  -- Local plugins
  "diferente",
  "esqueleto",
  "afuera",
}

-- Every config file must be listed above
local listed = {}
for _, name in ipairs(configs) do
  listed[name .. ".lua"] = true
end
local plugin_dir = vim.fn.stdpath("config") .. "/lua/pkg"
for _, file in ipairs(vim.fn.readdir(plugin_dir)) do
  if file:match("%.lua$") and file ~= "init.lua" and not listed[file] then
    error("[pack] Plugin config not listed in pkg/init.lua: " .. file)
  end
end

for _, name in ipairs(configs) do
  local ok, err = pcall(require, "pkg." .. name)
  if not ok then error("[pack] Error loading plugin config " .. name .. ": " .. err) end
end
