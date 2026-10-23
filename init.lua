-- Set <space> as the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- General settings
vim.o.hlsearch = false
vim.opt.number = true
vim.opt.relativenumber = true 
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.cursorline = true
vim.opt.shiftwidth = 4
vim.opt.colorcolumn = '80'
vim.opt.mouse = 'a'
vim.opt.splitright = true
vim.diagnostic.config({ virtual_text = true })
vim.cmd[[
    set title
    let &titlestring = (exists('$SSH_TTY') ? 'SSH ' : '') .. '%{fnamemodify(getcwd(),":t")}'
]]

-- Plugins
vim.pack.add({
    -- Colors
    'https://github.com/joshdick/onedark.vim',
    'https://github.com/ellisonleao/gruvbox.nvim',
    -- Status line
    'https://github.com/nvim-lualine/lualine.nvim',
    -- For installing parsers using TSInstall language
    'https://github.com/nvim-treesitter/nvim-treesitter',
    -- LSP (install each language server manually, install instructions on github)
    'https://github.com/neovim/nvim-lspconfig',
     -- Completion engine 
     'https://github.com/hrsh7th/nvim-cmp',
     -- Snippets 
     'https://github.com/L3MON4D3/LuaSnip',
     'https://github.com/saadparwaiz1/cmp_luasnip',
     -- Displaying
     'https://github.com/onsails/lspkind.nvim',
     -- Completion sources 
     'https://github.com/hrsh7th/cmp-buffer',
     'https://github.com/hrsh7th/cmp-path',
     'https://github.com/hrsh7th/cmp-nvim-lsp',
    -- Oil
    'https://github.com/stevearc/oil.nvim',
    -- Todo
    'https://github.com/folke/todo-comments.nvim',
    -- git
    'https://github.com/tpope/vim-fugitive',
    -- Markdown preview
    'https://github.com/davidgranstrom/nvim-markdown-preview',
    -- Fuzzy finding
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/nvim-telescope/telescope.nvim',
})
vim.cmd.colorscheme('gruvbox')

require('telescope-config')
require('lualine-config')
require('cmp-config')
require('oil-config')
require('snip-config')
require('todo-comments').setup()
require('fugitive')
require('terminal-settings')

-- Treesitter
vim.api.nvim_create_autocmd('FileType', {
  pattern = { '<filetype>' },
  callback = function() vim.treesitter.start() end,
})

-- LSP
vim.lsp.enable({"clangd", "lua_ls"})

vim.lsp.config('ruff', {})
vim.lsp.enable('ruff')

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup('lsp_attach_disable_ruff_hover', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client == nil then
      return
    end
    local opts = { buffer = args.buf, remap = false }
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    if client.name == 'ruff' then
      -- Disable hover in favor of Pyright
      client.server_capabilities.hoverProvider = false
    end
  end,
  desc = 'LSP: Disable hover capability from Ruff',
})

vim.lsp.config('pyright', {
  settings = {
    pyright = {
      -- Using Ruff's import organizer
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        -- Ignore all files for analysis to exclusively use Ruff for linting
        ignore = { '*' },
      },
    },
  },
})

vim.lsp.enable('pyright')

-- vim.api.nvim_create_autocmd({'BufEnter', 'TermOpen'}, {
--     pattern = 'term://*',
--     callback = function()
-- 	vim.cmd.startinsert()
--     end,
--     })

-- Prevent comments rolling over
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ 'r', 'o' }) 
  end,
})

-- Return to previous place in file
vim.cmd([[
autocmd BufRead * autocmd FileType <buffer> ++once
     \ if &ft !~# 'commit\|rebase' && line("'\"") > 1 && line("'\"") <= line("$") | exe 'normal! g`"' | endif
]])

-- Highlight on yanking
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- General keyboard shortcuts
vim.keymap.set('v', '<C-y>', '"+y', { desc = 'Copy to global clipboard' })
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<leader>u', function()
  vim.cmd('cd %:h')
  print("cwd changed to " .. vim.fn.getcwd())
end, { desc = '[u]pdate cwd to current file directory' })

require('vim._core.ui2').enable({
  enable = true, -- Whether to enable or disable the UI.
  msg = { -- Options related to the message module.
    ---@type 'cmd'|'msg' Default message target, either in the
    ---cmdline or in a separate ephemeral message window.
    ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
    ---or table mapping |ui-messages| kinds and triggers to a target.
    targets = 'cmd',
    cmd = { -- Options related to messages in the cmdline window.
      height = 0.5 -- Maximum height while expanded for messages beyond 'cmdheight'.
    },
    dialog = { -- Options related to dialog window.
      height = 0.5, -- Maximum height.
    },
    msg = { -- Options related to msg window.
      height = 0.5, -- Maximum height.
      timeout = 4000, -- Time a message is visible in the message window.
    },
    pager = { -- Options related to message window.
      height = 1, -- Maximum height.
    },
  },
})
