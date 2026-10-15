-- Image insertion
require("img-clip").setup({
  default = {
    dir_path = function() return vim.uv.cwd() end,
    file_name = function()
      local title
      vim.ui.input(
        { prompt = "Image title: " },
        function(input) title = require("denote.naming").as_component_string(input or "", "title") end
      )
      return "%Y%m%dT%H%M%S==media" .. title
    end,
    use_absolute_path = false,
    prompt_for_file_name = false,
  },
  dirs = {
    [vim.g.denote.directory] = {
      template = "![$CURSOR]($FILE_PATH)",
      dir_path = vim.g.denote.directory,
      file_name = vim.fn.expand("%:t:r") .. "-%Y%m%d%H%M%S",
      use_absolute_path = false,
      prompt_for_file_name = false,
      drag_and_drop = {
        insert_mode = true,
        copy_images = true,
        download_images = true,
      },
    },
  },
  languages = {
    typst = {
      template = [[
    #figure(
      image("$FILE_PATH"),
      caption: [],
    ) <F$CURSOR>
        ]], ---@type string | fun(context: table): string
    },
  },
})
