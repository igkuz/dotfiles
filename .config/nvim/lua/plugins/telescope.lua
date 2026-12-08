return {
  'nvim-telescope/telescope.nvim',
  tag = 'v0.2.2',
  dependencies = { 'nvim-lua/plenary.nvim' },
  config = function()
    local builtin = require('telescope.builtin')
    local actions = require('telescope.actions')

    require('telescope').setup({
      defaults = {
        history = {
          path = vim.fn.stdpath('data') .. '/telescope_history',
          limit = 100,
        },
        mappings = {
          i = {
            ['<S-Down>'] = actions.cycle_history_next,
            ['<S-Up>'] = actions.cycle_history_prev,
          },
        },
      },
    })

    vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
    vim.keymap.set('n', '<leader>fF', function()
      builtin.find_files({ no_ignore = true, hidden = true })
    end, { desc = 'Telescope find files (all)' })
    vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
    vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
    vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
    vim.keymap.set('n', '<leader>fw', function() 
      builtin.live_grep({
        default_text = vim.fn.expand("<cword>"),
      })
    end, { desc = 'Live grep word under cursor' })
  end,
}
