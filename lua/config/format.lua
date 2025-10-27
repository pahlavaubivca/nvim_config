local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		rust = { "rustfmt" },
		c = { "clang-format" },
		cpp = { "clang-format" },
		lua = { "stylua" },
	},
	format_on_save = function(bufnr)
		local disable = vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat
		if disable then
			return
		end
		return { timeout_ms = 3000, lsp_fallback = true }
	end,
})

-- Linting (optional but useful)
require("lint").linters_by_ft = {
	c = { "clangtidy" },
	cpp = { "clangtidy" },
	rust = {}, -- clippy is run via rust-analyzer check; you can also add a task
}

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
	callback = function()
		require("lint").try_lint()
	end,
})
