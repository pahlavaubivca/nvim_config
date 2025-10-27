local M = {}

function M.smart_bdelete()
	local bufnr = vim.api.nvim_get_current_buf()
	local bt = vim.bo.buftype
	local ft = vim.bo.filetype
	local special_ft = {
		NvimTree = true,
		aerial = true,
		qf = true,
		help = true,
		lazy = true,
		["neo-tree"] = true,
	}

	if bt ~= "" or special_ft[ft] then
		vim.cmd("quit")
		return
	end

	local listed = vim.fn.getbufinfo({ buflisted = 1 })
	if #listed > 1 then
		local ok = pcall(vim.cmd, "bnext")
		if not ok then
			pcall(vim.cmd, "bprevious")
		end
	else
		vim.cmd("enew")
	end

	pcall(vim.cmd, "bdelete " .. bufnr)
end

function M.smart_bdelete_buf(bufnr)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end

	local curwin = vim.api.nvim_get_current_win()
	local curbuf = vim.api.nvim_win_get_buf(curwin)

	if bufnr ~= curbuf then
		-- deleting a background tab never changes layout
		pcall(vim.cmd, "bdelete " .. bufnr)
		return
	end

	-- same behavior as smart_bdelete() for the current buffer
	return M.smart_bdelete()
end

return M
