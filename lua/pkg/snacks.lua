-- Image and equation previews
require("snacks").setup({
  image = {
    enabled = true,
    doc = {
      enabled = true,
      inline = true,
      float = true,
      conceal = false,
      max_width = 80,
      max_height = 40,
    },
    math = { enabled = true },
  },
})
