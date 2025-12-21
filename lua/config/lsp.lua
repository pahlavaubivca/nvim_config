-- mason core
require("mason").setup()

-- mason-lspconfig: install servers, and auto-enable them
require("mason-lspconfig").setup({
	ensure_installed = { "clangd", "lua_ls", "protols" },
	-- By default v2+ auto-enables servers via vim.lsp.enable()
	-- set automatic_enable=false if you want to call vim.lsp.enable() manually
})

-- diagnostics UI (unchanged)
vim.diagnostic.config({
	virtual_text = true,
	float = { border = "rounded" },
	update_in_insert = false,
})

-- capabilities (for nvim-cmp)
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- === clangd (new API) ===
vim.lsp.config["clangd"] = {
	cmd = { "clangd", "--background-index", "--clang-tidy" },
	capabilities = capabilities,
	init_options = {
		clangdfilestatus = true,
	},
	-- Optional on_attach (you can keep your hints logic here)
	on_attach = function(client, bufnr)
		pcall(function()
			require("clangd_extensions.inlay_hints").setup_autocmd()
			require("clangd_extensions.inlay_hints").set_inlay_hints()
		end)
	end,
	-- Root detection: prefer new root_markers in 0.11+
	root_markers = { "compile_commands.json", "compile_flags.txt", ".git" },
}

-- === rust-analyzer (still via rustaceanvim) ===
vim.g.rustaceanvim = {
	server = {
		on_attach = function(_, _) end,
		settings = {
			["rust-analyzer"] = {
				cargo = { allFeatures = true }, -- note camelCase per RA schema
				check = { command = "clippy" },
				lruCapacity = 64,
				numThreads = 4,
				files = {
					excludeDirs = {
						".git",
						-- "target",
						"node_modules",
						".direnv",
					},
				},
			},
		},
	},
}

-- === lua_ls (new API) ===
vim.lsp.config["lua_ls"] = {
	capabilities = capabilities,
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			workspace = { checkThirdParty = true },
			telemetry = { enable = false },
		},
	},
	root_markers = { ".luarc.json", ".luarc.jsonc", ".stylua.toml", ".git" },
}
