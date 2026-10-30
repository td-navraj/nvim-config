vim.keymap.set('n', '<leader>gd', function()
    -- Get the current tab number (returns 2 for 2nd tab)
    local curr_tab_num = vim.api.nvim_tabpage_get_number(0)
    -- Open a tabpage containing the current buffer before current tab page
    vim.api.nvim_open_tabpage(0, true, { after = curr_tab_num - 1 })
    -- Vertical diff split of this file
    vim.cmd('Gvdiffsplit')
end, { desc = "Open git diff in a new tab" })

vim.keymap.set('n', '<leader>ga', function()
    vim.cmd('Git add %')
    local fname = vim.api.nvim_buf_get_name(0)
    print("Added .. ", fname, " to the staging area")
end, { desc = "Git add file to staging area" })

vim.keymap.set('n', '<leader>gc', function()
    vim.cmd('Git commit --verbose')
    -- vim.cmd('wincmd T')
end, { desc = "Git commit" })
