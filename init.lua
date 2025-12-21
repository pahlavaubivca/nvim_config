-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.linespace = 8
-- Basic UI
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes:3"
vim.opt.updatetime = 250
vim.opt.clipboard = "unnamedplus" -- global clipboard
vim.opt.splitbelow = true -- terminals/splits open downward by default
vim.opt.splitright = true -- vertical splits open to the right
vim.opt.equalalways = false
vim.opt.splitkeep = "screen"
vim.opt.foldmethod = "indent"
vim.opt.foldenable = true
vim.opt.foldlevelstart = 99

-- vim.opt.cmdheight = 1
vim.opt.cmdheight = 0
vim.api.nvim_create_autocmd("VimResized", {
	callback = function()
		-- force it back
		vim.opt.cmdheight = 1
		-- optional: redraw to clean leftover messages
		vim.cmd("redraw")
	end,
})
vim.api.nvim_create_autocmd({ "VimResized", "WinResized", "BufWinEnter" }, {
	callback = function()
		vim.schedule(function()
			vim.opt.cmdheight = 1
			vim.cmd("redraw")
		end)
	end,
})
-- vim.api.nvim_create_autocmd("OptionSet", {
-- 	pattern = "cmdheight",
-- 	callback = function()
-- 		-- show who did it
-- 		vim.schedule(function()
-- 			print("cmdheight changed to", vim.o.cmdheight)
-- 			print(debug.traceback("cmdheight changed here", 2))
-- 		end)
-- 	end,
-- })
-- stop "current window gets bigger on focus" behavior
-- vim.opt.winwidth = 75 -- disable focus-min width
-- vim.opt.winheight = 1 -- disable focus-min height
--
-- -- set minimal allowed sizes so splits don't collapse
-- vim.opt.winminwidth = 50 -- pick what feels right
-- vim.opt.winminheight = 1
--
-- -- nice defaults for where splits go
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Load plugins
require("lazy").setup(require("config.plugins"), {
	ui = { border = "rounded" },
	change_detection = { notify = false },
})

-- Keymaps
require("config.keymaps")

-- Modules
require("config.treesitter")
require("config.lsp")
-- require("config.rust-lsp")
require("config.format")
require("config.dap")

require("config.bufferline") -- load your own config file
require("config.cmp")
require("config.gitsigns")
require("config.diffview")

require("config.lualine")
require("config.unsaved")
-- Theme
-- vim.cmd.colorscheme("catppuccin")
-- require("lspconfig").
