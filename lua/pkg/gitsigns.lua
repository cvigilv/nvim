local gitsigns = require("gitsigns")

gitsigns.setup({
  -- Buffer-local keymaps, only for buffers gitsigns attaches to
  on_attach = function(buf)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
    end

    -- On a staged hunk, `stage_hunk` unstages it
    map("n", "<leader>ga", function() gitsigns.stage_hunk() end, "Stage/unstage hunk")
    map(
      "x",
      "<leader>ga",
      function() gitsigns.stage_hunk({ vim.fn.line("v"), vim.fn.line(".") }) end,
      "Stage/unstage selected lines"
    )
    map(
      "n",
      "<leader>gd",
      function() gitsigns.diffthis(nil, { unified = true }) end,
      "Toggle inline diff"
    )
    map("n", "]g", function() gitsigns.nav_hunk("next") end, "Go to next Git hunk")
    map("n", "[g", function() gitsigns.nav_hunk("prev") end, "Go to previous Git hunk")
  end,
})

-- Show added and removed lines inline (`:Gitsigns diffthis unified=true`) after a buffer is
-- reloaded with changes made outside Neovim.
--
-- A reload detaches gitsigns from the buffer and re-attaches it asynchronously, so the diff
-- cannot be opened from `FileChangedShellPost` directly: the event only marks the buffer as
-- pending. The diff opens once gitsigns has recomputed the hunks and the buffer is shown in the
-- current window. The `gitsigns.cache`, `gitsigns.manager` and `gitsigns.unified` modules are
-- internal; check them when updating gitsigns.

---Buffers reloaded with external changes whose diff has not been opened yet.
---@type table<integer, true>
local pending = {}

---Open the unified diff for `buf` if it is pending, attached and shown in the current window.
---@param buf integer Buffer handle
local function show_inline_diff(buf)
  if not pending[buf] or buf ~= vim.api.nvim_get_current_buf() then return end
  if require("gitsigns.cache").cache[buf] == nil then return end
  pending[buf] = nil
  -- `diffthis` with `unified = true` closes the view when it is already open in this window
  if require("gitsigns.unified").get_view() ~= nil then return end
  gitsigns.diffthis(nil, { unified = true })
end

local group = vim.api.nvim_create_augroup("GitsignsExternalChanges", { clear = true })

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = group,
  callback = function(args) pending[args.buf] = true end,
  desc = "Mark externally changed buffers for the gitsigns inline diff",
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  group = group,
  callback = function(args) show_inline_diff(args.buf) end,
  desc = "Open the gitsigns inline diff for an externally changed buffer",
})

vim.api.nvim_create_autocmd("BufWipeout", {
  group = group,
  callback = function(args) pending[args.buf] = nil end,
  desc = "Forget wiped buffers",
})

-- Runs after every hunk update, including the first one after gitsigns re-attaches
require("gitsigns.manager").on_update(function(ctx) show_inline_diff(ctx.bufnr) end)

-- Removed lines in an inline diff are virtual lines whose gutter gitsigns draws itself,
-- ignoring 'statuscolumn'. Wrap the internal function that places them (check it when updating
-- gitsigns) and redraw that gutter in the statuscolumn layout, with a "-" marker.
local deleted_preview = require("gitsigns.deleted_preview")
local place_inline_preview_lines = deleted_preview.place_inline_preview_lines
local gutter_suffix = require("lib.statuscolumn.components").suffix("-")

deleted_preview.place_inline_preview_lines = function(bufnr, ns, hunk, staged, opts)
  local id = place_inline_preview_lines(bufnr, ns, hunk, staged, opts)
  -- Only virtual lines drawn over the gutter carry a line-number prefix
  if not (opts and opts.leftcol and opts.lno_hl) then return id end

  local row, col, details = unpack(vim.api.nvim_buf_get_extmark_by_id(bufnr, ns, id, {
    details = true,
  }))
  local width = vim.fn.getwininfo(opts.win)[1].textoff
  -- Before the statuscolumn is first measured, textoff can be narrower than the gutter text;
  -- gitsigns places these lines again on every redraw, so keep its gutter until then
  local max_lnum = tostring(hunk.removed.start + #details.virt_lines - 1)
  if width < #max_lnum + #gutter_suffix then return id end

  for i, line in ipairs(details.virt_lines) do
    -- Drop the chunks gitsigns drew in the gutter: exactly `width` cells
    local used = 0
    while used < width do
      used = used + vim.fn.strdisplaywidth(assert(table.remove(line, 1))[1])
    end
    assert(used == width, "gitsigns removed-line gutter does not match the window's textoff")

    local lnum = tostring(hunk.removed.start + i - 1)
    local pad = string.rep(" ", width - #lnum - #gutter_suffix)
    table.insert(line, 1, { pad .. lnum .. gutter_suffix, "GitSignsVirtLnum" })
  end

  return vim.api.nvim_buf_set_extmark(bufnr, ns, row, col, {
    id = id,
    virt_lines = details.virt_lines,
    virt_lines_above = details.virt_lines_above,
    virt_lines_leftcol = true,
    virt_lines_overflow = "scroll",
  })
end
