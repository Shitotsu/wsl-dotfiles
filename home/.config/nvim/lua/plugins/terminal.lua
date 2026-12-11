return {
  "folke/snacks.nvim",
  opts = {
    terminal = {
      win = {
        position = "float",
        width = 0.82,
        height = 0.76,
        border = vim.tbl_map(function(char)
          return { char, "DiagnosticHint" }
        end, { "╭", "≋", "╮", "┊", "╯", "∿", "╰", "┊" }),
        title = { { " 🐲 Terminal ", "DiagnosticWarn" } },
        title_pos = "left",
        footer = {
          { " Alt+i to hide ", "Comment" },
          { "≋∿⌁ ", "DiagnosticWarn" },
        },
        footer_pos = "right",
      },
    },
  },
  keys = {
    {
      "<A-i>",
      function()
        Snacks.terminal.toggle(nil, { cwd = LazyVim.root() })
      end,
      mode = { "n", "t" },
      desc = "Toggle Floating Terminal",
    },
  },
}
