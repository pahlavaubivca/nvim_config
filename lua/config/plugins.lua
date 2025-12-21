return {
	-- Theme & UI
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1000,
		opts = {
			flavour = "macchiato", -- macchiato for light
			transparent_background = true,
			term_colors = false,
			integrations = {
				treesitter = true,
				gitsigns = true,
				which_key = true,
				telescope = true,
				-- LSP-related UIs
				native_lsp = {
					enabled = true,
					virtual_text = {
						errors = { "italic" },
						hints = { "italic" },
						warnings = { "italic" },
						information = { "italic" },
					},
					underlines = {
						errors = { "underline" },
						hints = { "underline" },
						warnings = { "underline" },
						information = { "underline" },
					},
				},
			},
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin")
			-- Full transparency override
			local transparent_groups = {
				"Normal",
				"NormalNC",
				"NormalFloat",
				"FloatBorder",
				"SignColumn",
				"LineNr",
				"CursorLineNr",
				"Folded",
				"FoldColumn",
				"TabLineFill",
				"StatusLine",
				"StatusLineNC",
				"EndOfBuffer",
				"MsgArea",
			}

			for _, group in ipairs(transparent_groups) do
				vim.api.nvim_set_hl(0, group, { bg = "none" })
			end

			-- Extra: make Gitsigns backgrounds transparent
			local git_groups = {
				"GitSignsAdd",
				"GitSignsChange",
				"GitSignsDelete",
			}
			for _, group in ipairs(git_groups) do
				vim.api.nvim_set_hl(0, group, { bg = "none" })
			end

			-- Extra: make diff highlights transparent
			local diff_groups = {
				"DiffAdd",
				"DiffChange",
				"DiffDelete",
				"DiffText",
			}

			for _, group in ipairs(diff_groups) do
				vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })

				-- vim.api.nvim_set_hl(0, group, { sp = "#a6da95", underline = true })
				-- vim.api.nvim_set_hl(0, group, { bg = "none" })
			end
		end,
	},
	{
		"nvim-tree/nvim-tree.lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			view = { width = 35, side = "left" },
			renderer = {
				highlight_git = true,
				indent_markers = { enable = true },
			},
			update_focused_file = { enable = true },
			git = { enable = true, ignore = false },
		},
		config = function(_, opts)
			require("nvim-tree").setup(opts)
			-- vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Explorer" })
		end,
	},
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = "nvim-tree/nvim-web-devicons",
		opts = {
			options = {
				close_command = function(n)
					require("utils.buffer").smart_bdelete_buf(n)
				end,
				right_mouse_command = function(n)
					require("utils.buffer").smart_bdelete_buf(n)
				end,
				middle_mouse_command = function(n)
					require("utils.buffer").smart_bdelete_buf(n)
				end,
				always_show_bufferline = true,
			},
		},
	},
	{ "nvim-lualine/lualine.nvim" },
	{ "github/copilot.vim" },
	{ "folke/which-key.nvim" },

	-- Files & search
	{ "nvim-lua/plenary.nvim" },
	{
		"nvim-telescope/telescope.nvim",
		tag = "0.1.8",
		config = {
			pickers = {
				buffers = {
					sort_mru = true,
					ignore_current_buffer = true,
				},
			},
		},
	},
	{
		"tomasky/bookmarks.nvim",
		event = "VimEnter",
		dependencies = { "nvim-telescope/telescope.nvim" },
		config = function()
			local bookmarks = require("bookmarks")

			bookmarks.setup({
				-- where to store bookmarks
				save_file = vim.fn.expand("$HOME/.bookmarks"),

				keywords = {
					["@t"] = "☑️ ",
					["@w"] = "⚠️ ",
					["@f"] = "⛏ ",
					["@n"] = " ",
				},
				-- no on_attach here
			})

			-- global keymaps (work in every buffer)
			local map = vim.keymap.set
			local opts = { silent = true }

			-- <leader>ba – add / toggle bookmark on this line
			map("n", "<leader>ba", bookmarks.bookmark_toggle, opts)

			-- <leader>bb – list bookmarks (quickfix)
			map("n", "<leader>bb", bookmarks.bookmark_list, opts)

			-- <leader>bc – clear all bookmarks in this buffer
			map("n", "<leader>bc", bookmarks.bookmark_clean, opts)

			require("telescope").load_extension("bookmarks")
		end,
	},
	{ "nvim-pack/nvim-spectre" },

	-- Syntax & LSP
	{ "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
	{ "williamboman/mason.nvim" },
	{ "williamboman/mason-lspconfig.nvim" },
	{
		"neovim/nvim-lspconfig",
	},
	{ "numToStr/Comment.nvim" },

	-- Rust & C/C++ helpers
	{ "mrcjkb/rustaceanvim", version = "*" }, -- Rust tools (uses rust-analyzer)
	-- { "rust-lang/rust-analyzer" },
	{ "p00f/clangd_extensions.nvim" }, -- Extra UI for clangd (inlay hints, etc.)

	-- Formatting & linting
	{ "stevearc/conform.nvim" },
	{ "mfussenegger/nvim-lint" },

	-- Debugging
	{ "mfussenegger/nvim-dap" },
	{ "nvim-neotest/nvim-nio" }, -- required by nvim-dap-ui on Neovim 0.11+
	{ "rcarriga/nvim-dap-ui" },
	{ "theHamsta/nvim-dap-virtual-text" },
	{ "jay-babu/mason-nvim-dap.nvim" },

	-- Completion core + sources + UI
	{ "hrsh7th/nvim-cmp" },
	{ "lukas-reineke/cmp-under-comparator" },
	{ "hrsh7th/cmp-nvim-lsp" },
	{ "hrsh7th/cmp-buffer" },
	{ "hrsh7th/cmp-path" },
	{ "saadparwaiz1/cmp_luasnip" },
	{ "onsails/lspkind.nvim" }, -- icons in completion menu

	-- Snippets
	{ "L3MON4D3/LuaSnip", build = "make install_jsregexp" },
	{ "rafamadriz/friendly-snippets" }, -- lots of ready snippets

	-- Signature help (pick ONE of the two):
	{ "hrsh7th/cmp-nvim-lsp-signature-help" }, -- integrates into cmp popup
	-- or: { "ray-x/lsp_signature.nvim" },     -- floating signature window
	-- Git integrations
	--

	{ "lewis6991/gitsigns.nvim" },
	{
		"sindrets/diffview.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
	},

	-- Pick ONE of these two (I recommend Neogit for an IDE-like panel):
	{
		"NeogitOrg/neogit",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"sindrets/diffview.nvim", -- enables Diffview integration from inside Neogit
		},
		opts = {
			integrations = { diffview = true },
			kind = "auto", -- floating when possible
		},
	},
	{
		"rmagatti/auto-session",
		event = "VimEnter",
		opts = {
			log_level = "error",
			auto_save_enabled = true,
			auto_restore_enabled = false, -- manual restore (safer)
			auto_create_enabled = true,

			enabled = true, -- master switch
			auto_save = true, -- autosave on exit
			auto_restore = false, -- you wanted manual restore = safer
			auto_create = true, -- auto-create new sessions when they don't exist
			args_allow_files_auto_save = true,
			use_git_branch = true, -- unique session per branch (optional)
			suppressed_dirs = { "~/" }, -- don’t create a session in $HOME
			bypass_save_file_types = { "NvimTree", "neo-tree", "lazy", "help", "TelescopePrompt" },

			-- Niceties when saving/restoring
			pre_save_cmds = { "NvimTreeClose" }, -- avoid tree layout issues in sessions
			post_restore_cmds = { "NvimTreeOpen" },

			-- If you cd into another project during a session
			cwd_change_handling = {
				restore_upcoming_session = true, -- auto-restore when cwd changes into a project with a session
			},
		},
	},

	-- Telescope session picker
	{
		"rmagatti/session-lens",
		dependencies = { "rmagatti/auto-session", "nvim-telescope/telescope.nvim" },
		config = function()
			require("session-lens").setup({
				path_display = { "shorten" },
				theme_conf = { border = true },
				previewer = false,
			})
			require("telescope").load_extension("session-lens")
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
	},

	{
		"stevearc/aerial.nvim",
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		opts = {
			layout = {
				default_direction = "right", -- put panel on the right
				max_width = { 40, 0.25 }, -- 40 cols or 25% of screen
				min_width = 30,
			},
			manage_folds = false,
			show_guides = true,
			-- filter what to show (tweak as you like)
			filter_kind = {
				"Class",
				"Constructor",
				"Enum",
				"Function",
				"Interface",
				"Method",
				"Module",
				"Struct",
				"TypeAlias",
			},
		},
		config = function(_, opts)
			require("aerial").setup(opts)
		end,
	},
	{
		"folke/edgy.nvim",
		opts = {
			-- LEFT: keep NvimTree pinned
			left = {
				{ title = "Explorer", ft = "NvimTree", size = { width = 35 }, pinned = true },
			},

			bottom = {
				{ title = "Terminal", ft = "toggleterm", size = { height = 12 }, pinned = true },
				-- (optional) { title = "QuickFix", ft = "qf", size = { height = 10 } },
			},
		},
	},
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		opts = {
			size = 12,
			direction = "horizontal",
			start_in_insert = true,
			shade_terminals = false,
			persist_size = true,
			close_on_exit = true,
		},
	},
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		opts = {
			indent = { char = "│" }, -- vertical line character
			scope = { enabled = true }, -- highlights current block scope
			whitespace = { remove_blankline_trail = false },
		},
	},
}
