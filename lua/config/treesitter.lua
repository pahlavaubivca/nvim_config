require("nvim-treesitter.configs").setup({
	ensure_installed = { "c", "cpp", "rust", "lua", "vim", "vimdoc", "query", "bash", "json", "toml" },
	highlight = { enable = true },
	indent = { enable = true },
})
