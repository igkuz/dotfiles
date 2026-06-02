return {
  {
    "stevearc/overseer.nvim",
    opts = {},
    keys = {
      { "<leader>to", "<cmd>OverseerToggle<cr>", desc = "Toggle task list" },
    },
  },
  {
    "vim-test/vim-test",
    dependencies = { "stevearc/overseer.nvim" },
    keys = {
      { "<leader>tf", "<cmd>TestFile<cr>",    desc = "Test file" },
      { "<leader>tn", "<cmd>TestNearest<cr>", desc = "Test nearest" },
      { "<leader>tl", "<cmd>TestLast<cr>",    desc = "Test last" },
      { "<leader>ts", "<cmd>TestSuite<cr>",   desc = "Test suite" },
    },
  },
}
