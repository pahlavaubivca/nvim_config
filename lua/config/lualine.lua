require("lualine").setup({
	options = {
		theme = "catppuccin",
		component_separators = { left = "│", right = "│" },
		section_separators = { left = "", right = "" },
		globalstatus = true, -- single statusline for all windows (nice IDE feel)
	},
	sections = {
		lualine_a = { "mode" },
		-- ← branch + diff + diagnostics on the left (classic IDE vibe)
		lualine_b = { "branch", "diff", "diagnostics" },
		lualine_c = { { "filename", path = 1 } }, -- path=1 = relative; 2 = absolute
		lualine_x = { "encoding", "fileformat", "filetype" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})
