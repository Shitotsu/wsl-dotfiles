return {
  {
    "boonyarit-iamsaard/dark-2026.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("dark-2026").setup({})
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "dark-2026" },
  },
}
