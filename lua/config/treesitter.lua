require("nvim-treesitter.configs").setup({
	ensure_installed = { "c", "cpp", "rust", "lua", "vim", "vimdoc", "query", "bash", "json", "toml", "proto" },
	highlight = { enable = true },
	indent = { enable = true },
	folds = {
		enable = true,
	},
})
