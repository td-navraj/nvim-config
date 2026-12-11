-- Terminal mode settings
vim.keymap.set('t', '<C-[>', '<C-\\><C-n>', { desc = 'Escape terminal mode' })

vim.api.nvim_create_autocmd('TermOpen', {
  pattern = '*codex*',
  callback = function()
    vim.keymap.set('t', '<C-l>', '<Nop>', { buffer = true })
  end,
})

-- vim.keymap.set('t', '<C-h>', '<C-\\><C-n><C-w><C-h>', { desc = 'Move focus to the left window' })
-- vim.keymap.set('t', '<C-l>', '<C-\\><C-n><C-w><C-l>', { desc = 'Move focus to the right window' })
-- vim.keymap.set('t', '<C-j>', '<C-\\><C-n><C-w><C-j>', { desc = 'Move focus to the lower window' })
-- vim.keymap.set('t', '<C-k>', '<C-\\><C-n><C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.keymap.set('n', '<leader>tr', function() vim.cmd('vertical terminal') end, { desc = 'Open terminal in right split' })
vim.keymap.set('n', '<leader>tc', function() vim.cmd('te codex --sandbox workspace-write -a never') end, { desc = 'Open codex in terminal' })

vim.keymap.set('n', '<leader>to', function()
    -- Find the first available terminal buffer
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[bufnr].buftype == 'terminal' then
	    vim.api.nvim_set_current_buf(bufnr)
	    return
	end
    end
    print("No active terminal found")
end, { desc = 'Open existing terminal buffer' })

local function find_terminal ()
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[bufnr].buftype == 'terminal' then
	    return bufnr
	end
    end
    print("No active terminal found")
    return nil
end

local function find_terminal_bufs ()
    local tbufs = {}
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[bufnr].buftype == 'terminal' then
	    tbufs[#tbufs+1] = bufnr
	end
    end
    print(#tbufs .. " terminals found")
    if #tbufs == 0 then
	print("No terminals found")
	return nil
    end
    return tbufs
end

vim.keymap.set('n', '<leader>tl', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
	return
    end
    print("Entering terminal 1 / " .. #tbufs)
    vim.api.nvim_set_current_buf(tbufs[1])
end, { desc = "Open terminal with lowest buffer number" })

vim.keymap.set('n', '<leader>tm', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
	return
    elseif #tbufs == 1 then
	print("Only 1 terminal")
	vim.api.nvim_set_current_buf(tbufs[1])
	return
    end
    print("Entering terminal 2 / " .. #tbufs)
    vim.api.nvim_set_current_buf(tbufs[2])
end, { desc = "Open terminal with medium buffer number" })

vim.keymap.set('n', '<leader>th', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
	return
    end
    print("Entering terminal " .. #tbufs .. " / " .. #tbufs)
    vim.api.nvim_set_current_buf(tbufs[#tbufs])
end, { desc = "Open terminal with highest buffer number" })

vim.keymap.set('n', '<leader>tj', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
        return
    end

    local bufnr = vim.api.nvim_get_current_buf()
    local target_buf_ind = nil
    local curr_buf_ind = nil

    if #tbufs == 1 or vim.bo[bufnr].buftype ~= 'terminal' then
        target_buf_ind = 1
    else
        for ind, tbufnr in ipairs(tbufs) do
            if tbufnr == bufnr then
                curr_buf_ind = ind
                break
            end
        end

        if curr_buf_ind == 1 then
            target_buf_ind = #tbufs
        else
            target_buf_ind = curr_buf_ind - 1
        end
    end

    print("Entering terminal " .. target_buf_ind .. " / " .. #tbufs)
    vim.api.nvim_set_current_buf(tbufs[target_buf_ind])

end, { desc = "Toggle down through terminals based on buffer number" })


vim.keymap.set('n', '<leader>tk', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
        return
    end

    local bufnr = vim.api.nvim_get_current_buf()
    local target_buf_ind = nil
    local curr_buf_ind = nil

    if #tbufs == 1 or vim.bo[bufnr].buftype ~= 'terminal' then
        target_buf_ind = #tbufs
    else
        for ind, tbufnr in ipairs(tbufs) do
            if tbufnr == bufnr then
                curr_buf_ind = ind
                break
            end
        end

        if curr_buf_ind == #tbufs then
            target_buf_ind = 1
        else
            target_buf_ind = curr_buf_ind + 1
        end
    end

    print("Entering terminal " .. target_buf_ind .. " / " .. #tbufs)
    vim.api.nvim_set_current_buf(tbufs[target_buf_ind])
end, { desc = "Toggle up through terminals based on buffer number" })

vim.keymap.set('n', '<leader>test', function()
    local tbufs = find_terminal_bufs()
    if tbufs == nil then  -- no terminal bufs
	return
    end
    for _, value in ipairs(tbufs) do
	print(value)
    end
end)


vim.keymap.set('n', '<leader>fblack', function()
    local bufnr = find_terminal()
    if bufnr == nil then
	return
    end
    vim.cmd('write')
    local fname = vim.api.nvim_buf_get_name(0)
    local job_id = vim.b[bufnr].terminal_job_id
    vim.api.nvim_chan_send(job_id, "uvx black " .. fname .. "\r")
end)

vim.keymap.set('n', '<leader>fr', function()
    local bufnr = find_terminal()
    if bufnr == nil then
	return
    end
    vim.cmd('write')
    local fname = vim.api.nvim_buf_get_name(0)
    local job_id = vim.b[bufnr].terminal_job_id
    vim.api.nvim_chan_send(job_id, "uv run ruff format " .. fname .. "\r")
end)


vim.keymap.set('n', '<leader>fi', function()
    local bufnr = find_terminal()
    if bufnr == nil then
	return
    end
    vim.cmd('write')
    local fname = vim.api.nvim_buf_get_name(0)
    local job_id = vim.b[bufnr].terminal_job_id
    vim.api.nvim_chan_send(job_id, "uvx isort " .. fname .. "\r")
end)

vim.keymap.set('n', '<leader>fp', function()
    local bufnr = find_terminal()
    if bufnr == nil then
	return
    end
    vim.cmd('write')
    local fname = vim.api.nvim_buf_get_name(0)
    local job_id = vim.b[bufnr].terminal_job_id
    vim.api.nvim_chan_send(job_id, "npx prettier --write " .. fname .. "\r")
end)

vim.keymap.set('n', '<leader>pl', function()
    -- Find the first available terminal buffer
    local tbufs = find_terminal_bufs()
    if tbufs == nil then
	return
    end
    local bufnr = tbufs[1]
    -- Save current buffer
    vim.cmd('write')
    -- Get name of current buffer
    local fname = vim.api.nvim_buf_get_name(0)
    local ftype = vim.bo[0].filetype
    local job_id = vim.b[bufnr].terminal_job_id
    if job_id then
	print("Running " .. fname .. " on terminal 1 / " .. #tbufs)
	if ftype == "python" then
	    vim.api.nvim_chan_send(job_id, "uv run " .. fname .. "\r")
	    return
	elseif ftype == "sh" then
	    vim.api.nvim_chan_send(job_id, "./" .. fname .. "\r")
	    return
	else
	    print("Non-implemented file type " .. ftype)
	    return
	end
    end
    print("No active terminal found")
end, { desc = "Run current buffer using lowest terminal buf" })

vim.keymap.set('n', '<leader>c', function()
    -- Find the first available terminal buffer
    local tbufs = find_terminal_bufs()
    if tbufs == nil then
	return
    end
    local bufnr = tbufs[1]
    -- Save current buffer
    vim.cmd('write')
    local job_id = vim.b[bufnr].terminal_job_id
    vim.api.nvim_chan_send(job_id, "\x03")
end, { desc = "Send Ctrl-C to first terminal" })


vim.keymap.set('n', '<leader>pt', function()
    -- Find the first available terminal buffer
    local tbufs = find_terminal_bufs()
    if tbufs == nil then
	return
    end
    local bufnr = tbufs[1]
    -- Save current buffer
    vim.cmd('write')
    -- Get name of current buffer
    local fname = vim.api.nvim_buf_get_name(0)
    local ftype = vim.bo[0].filetype
    local job_id = vim.b[bufnr].terminal_job_id
    if job_id then
	print("Running " .. fname .. " on terminal 1 / " .. #tbufs)
	if ftype == "python" then
	    vim.api.nvim_chan_send(job_id, "uv run pytest -s " .. fname .. "\r")
	    return
	elseif ftype == "sh" then
	    vim.api.nvim_chan_send(job_id, "./" .. fname .. "\r")
	    return
	else
	    print("Non-implemented file type " .. ftype)
	    return
	end
    end
    print("No active terminal found")
end, { desc = "Run current buffer using lowest terminal buf" })

vim.keymap.set('n', '<leader>ph', function()
    -- Find the first available terminal buffer
    local tbufs = find_terminal_bufs()
    if tbufs == nil then
	return
    end
    local bufnr = tbufs[#tbufs]
    -- Save current buffer
    vim.cmd('write')
    -- Get name of current buffer
    local fname = vim.api.nvim_buf_get_name(0)
    local ftype = vim.bo[0].filetype
    local job_id = vim.b[bufnr].terminal_job_id
    if job_id then
	print("Running " .. fname .. " on terminal " .. #tbufs .. " / " .. #tbufs)
	if ftype == "python" then
	    vim.api.nvim_chan_send(job_id, "uv run " .. fname .. "\r")
	    return
	elseif ftype == "sh" then
	    vim.api.nvim_chan_send(job_id, "./" .. fname .. "\r")
	    return
	else
	    print("Non-implemented file type " .. ftype)
	    return
	end
    end
    print("No active terminal found")
end, { desc = "Run current buffer using highest terminal buf" })
