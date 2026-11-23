-- Git through a single entry point: Neogit's status buffer offers every action
-- as an on-screen popup (press `?` there), so no git commands need memorizing.
-- Diffview renders the side-by-side diffs that Neogit's diff popup opens.
return {
  {
    'NeogitOrg/neogit',
    cmd = 'Neogit',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'sindrets/diffview.nvim',
      'nvim-telescope/telescope.nvim',
    },
    keys = {
      { '<leader>g', '<cmd>Neogit<cr>', desc = '[G]it status (press ? inside for all actions)' },
    },
    opts = {
      integrations = {
        diffview = true,
        telescope = true,
      },
    },
  },
  {
    'sindrets/diffview.nvim',
    lazy = true,
    opts = {
      -- Icons need nvim-web-devicons, which is only enabled with a Nerd Font.
      use_icons = vim.g.have_nerd_font,
    },
  },
}
