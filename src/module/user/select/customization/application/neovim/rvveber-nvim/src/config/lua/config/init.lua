vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

vim.o.number = true
vim.o.mouse = 'a'
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true

vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- Descriptions follow the shortcut help convention in `custom.keymap_help`.
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search highlight ([Esc]ape from the search)' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Diagnostics into [Q]uickfix list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Leave terminal mode ([Esc]ape twice, once goes to the program)' })
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Focus left window (h = left, as in hjkl)' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Focus right window (l = right, as in hjkl)' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Focus lower window (j = down, as in hjkl)' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Focus upper window (k = up, as in hjkl)' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight yanked text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
