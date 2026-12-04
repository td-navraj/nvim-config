vim.lsp.config('pyright', {
  settings = {
    pyright = {
      -- Using Ruff's import organizer
      disableOrganizeImports = true,
    },
  },
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp_keymaps', { clear = true }),
  desc = 'Map LSP go to definition',
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method('textDocument/definition', args.buf) then
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition, {
        buffer = args.buf,
        desc = 'LSP: Go to definition',
      })
    end
  end,
})

local python_lsp = vim.fn.executable('ty') == 1 and 'ty' or 'pyright'
vim.lsp.enable({ 'clangd', 'lua_ls', 'ruff', python_lsp })
