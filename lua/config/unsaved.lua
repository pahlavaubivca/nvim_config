-- Define highlight color for unsaved lines
vim.api.nvim_set_hl(0, "UnsavedLine", { bg = "#3c3836" }) -- pick your color

-- Function to update highlight for modified lines
local ns = vim.api.nvim_create_namespace("unsaved_lines")

local function highlight_unsaved()
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	if not vim.bo.modified then
		return
	end

	-- Diff current buffer vs disk
	local ok, buf_lines = pcall(vim.api.nvim_buf_get_lines, 0, 0, -1, false)
	if not ok then
		return
	end

	local filename = vim.api.nvim_buf_get_name(0)
	if filename == "" or vim.fn.filereadable(filename) == 0 then
		return
	end
	local disk = vim.fn.readfile(filename)

	for i, line in ipairs(buf_lines) do
		if disk[i] ~= line then
			vim.api.nvim_buf_add_highlight(0, ns, "UnsavedLine", i - 1, 0, -1)
		end
	end
end

-- Update when text changes or when leaving insert mode
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "InsertLeave" }, {
	callback = highlight_unsaved,
})
-- Clear when we save
vim.api.nvim_create_autocmd("BufWritePost", {
	callback = function()
		vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	end,
})
