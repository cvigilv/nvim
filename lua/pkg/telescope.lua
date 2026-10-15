-- Picker
local action_state = require("telescope.actions.state")
local actions = require("telescope.actions")

-- Helpers
-- Checks if the given file path has a media file extension.
---@param path string The file path to check.
---@return boolean is_media true if the file has a media extension, false otherwise.
local function ismedia(path)
  local media_extensions = {
    "png",
    "jpg",
    "jpeg",
    "gif",
    "webp",
    "svg",
    "mp4",
    "mkv",
    "avi",
    "mov",
    "webm",
    "pdf",
    "mp3",
    "wav",
    "flac",
    "ogg",
  }
  return path and vim.tbl_contains(media_extensions, vim.fn.fnamemodify(path, ":e"))
end

-- Custom actions
-- Opens the selected media file using the system's default application.
---@param prompt_bufnr number The Telescope prompt buffer number
local function open_media(prompt_bufnr)
  local selection = action_state.get_selected_entry()
  local path = selection.path or selection.value

  -- Check if file is a PDF
  if ismedia(path) then
    actions.close(prompt_bufnr)

    -- Determine command based on OS
    local open_cmd
    if vim.fn.has("mac") == 1 then
      open_cmd = "open"
    elseif vim.fn.has("unix") == 1 then
      open_cmd = "xdg-open"
    elseif vim.fn.has("win32") == 1 then
      open_cmd = "start"
    end

    -- Execute the command to open PDF externally
    if open_cmd then vim.fn.jobstart({ open_cmd, path }) end
  else
    -- Use default action for non-PDF files
    actions.select_default(prompt_bufnr)
  end
end

require("telescope").setup({
  defaults = require("telescope.themes").get_ivy({
    borderchars = { "", "", "", "", "", "", "", "" },
    prompt_prefix = "? ",
    selection_prefix = "  ",
    multi_icon = "!",
    layout_config = { height = 16, width = 0.6 },
    selection_strategy = "reset",
    sorting_strategy = "ascending",
    path_display = { "filename_first" },
  }),
  pickers = {
    find_files = {
      prompt_title = false,
      prompt_prefix = " Files >> ",
      previewer = false,
      mappings = {
        i = { ["<CR>"] = open_media },
        n = { ["<CR>"] = open_media },
      },
    },
    git_files = {
      prompt_title = false,
      prompt_prefix = " Git >> ",
      previewer = false,
      mappings = {
        i = { ["<CR>"] = open_media },
        n = { ["<CR>"] = open_media },
      },
    },
    live_grep = { prompt_title = false, prompt_prefix = " Grep >> " },
    builtin = { prompt_title = false, prompt_prefix = " Pickers >> ", previewer = false },
    buffers = { prompt_title = false, prompt_prefix = " Buffers >> ", previewer = false },
    diagnostics = {
      prompt_title = false,
      prompt_prefix = " Diagnostics >> ",
      previewer = false,
    },
  },
  extensions = {
    ["ui-select"] = { require("telescope.themes").get_ivy() },
  },
})
-- Extensions load only after setup: Telescope passes `extensions` options to an
-- extension's setup when it is first loaded.
for _, ext in ipairs({ "ui-select", "denote", "zotero" }) do
  require("telescope").load_extension(ext)
end

local telescope_builtin = require("telescope.builtin")
vim.keymap.set(
  "n",
  ",ff",
  telescope_builtin.find_files,
  { silent = true, noremap = true, desc = "Find files" }
)
vim.keymap.set(
  "n",
  ",fs",
  "<CMD>Telescope live_grep<CR>",
  { silent = true, noremap = true, desc = "Find string with Grep" }
)
vim.keymap.set(
  "n",
  ",ft",
  function() telescope_builtin.grep_string({ search = " TODO: " }) end,
  { silent = true, noremap = true, desc = "Find TODO comments" }
)
vim.keymap.set(
  "n",
  ",fr",
  function() telescope_builtin.resume() end,
  { silent = true, noremap = true, desc = "Open last search result" }
)
vim.keymap.set(
  "n",
  ",fb",
  "<CMD>Telescope buffers<CR>",
  { silent = true, noremap = true, desc = "Buffers" }
)
vim.keymap.set(
  "n",
  ",fh",
  "<CMD>Telescope help_tags<CR>",
  { silent = true, noremap = true, desc = "Help tags" }
)
vim.keymap.set(
  "n",
  ",fd",
  "<CMD>Telescope diagnostics<CR>",
  { silent = true, noremap = true, desc = "LSP diagnostics" }
)
vim.keymap.set(
  "n",
  ",f?",
  "<CMD>Telescope builtin<CR>",
  { silent = true, noremap = true, desc = "Pickers" }
)
