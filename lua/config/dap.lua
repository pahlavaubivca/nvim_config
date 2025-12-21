local dap = require("dap")
local dapui = require("dapui")

require("mason-nvim-dap").setup({
	ensure_installed = { "codelldb" },
	handlers = {},
})

-- DAP UI
require("nvim-dap-virtual-text").setup()
dapui.setup()

-- Auto-open/close UI
dap.listeners.after.event_initialized["dapui_config"] = function()
	dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
	dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
	dapui.close()
end

-- codelldb adapter (Mason installs it)
local mason_path = vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/"
local codelldb_path = mason_path .. "adapter/codelldb"
local liblldb_path = mason_path .. "lldb/lib/liblldb.so" -- adjust on macOS/Windows

dap.adapters.codelldb = {
	type = "server",
	port = "${port}",
	executable = { command = codelldb_path, args = { "--port", "${port}" } },
}

-- C/C++ (uses codelldb)
dap.configurations.c = {
	{
		name = "Launch file",
		type = "codelldb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to exec: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
	},
}
dap.configurations.cpp = dap.configurations.c

-- Rust (also uses codelldb)
dap.configurations.rust = {
	{
		name = "Debug cargo run",
		type = "codelldb",
		request = "launch",
		program = function()
			-- Build and locate the binary under target/debug
			vim.fn.jobstart({ "cargo", "build" }, { stdout_buffered = true })
			local crate = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
			return vim.fn.getcwd() .. "/target/debug/" .. crate
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
	},
}
