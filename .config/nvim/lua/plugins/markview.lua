return {
  "OXY2DEV/markview.nvim",
  lazy = false,
  submodules = false,
  keys = {
    { "<leader>mt", "<cmd>Markview toggle<cr>", desc = "Toggle Markdown preview" },
    { "<leader>mh", "<cmd>Markview HybridToggle<cr>", desc = "Toggle Markdown hybrid mode" },
    { "<leader>ms", "<cmd>Markview splitToggle<cr>", desc = "Toggle Markdown split preview" },
  },
  config = function()
    require("markview").setup({
      preview = {
        enable = false,
      },
    })
  end,
}
