-- local b = require("bufferline")
-- b.setup({})
require("Comment").setup()

local map = vim.keymap.set
local opts = { noremap = true, silent = true }
local bookmarks = require("bookmarks")
local comment = require("Comment.api")
local esc = vim.api.nvim_replace_termcodes("<ESC>", true, false, true)
local smart_bdelete_utils = require("utils.smart_bdelete")
-- Quick save/quit
map("n", "<leader>w", ":w<CR>", { desc = "Write" })
map("n", "<leader>q", ":q<CR>", { desc = "Quit" })

map("n", "<leader>op", "<cmd>NvimTreeToggle<CR>", { desc = "Explorer" })

-- map("n", "<leader>op", "<cmd>NvimTree<CR>", { desc = "Explorer" })
-- Telescope
map("n", "<leader>ff", require("telescope.builtin").find_files, { desc = "Find files" })
map("n", "<leader>fg", require("telescope.builtin").live_grep, { desc = "Live grep" })
map("n", "<leader>fb", require("telescope.builtin").buffers, { desc = "Buffers" })
map("n", "<leader>fh", require("telescope.builtin").help_tags, { desc = "Help" })

map("n", "<S-Tab>", "<cmd>Telescope buffers<CR>", { desc = "Switch buffer (Ctrl+Tab)" })
map("n", "<leader>nb", "<C-o>", { desc = "Jump back" })
map("n", "<leader>nf", "<C-i>", { desc = "Jump forward" })
map("n", "<leader>npc", "g;", { desc = "Prev change" })
map("n", "<leader>nnc", "g,", { desc = "Next change" })
map("n", "<leader>efr", require("spectre").open, { desc = "Search & Replace" })
-- LSP
map("n", "<leader>nd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>nr", vim.lsp.buf.references, { desc = "References" })
map("n", "<leader>ni", vim.lsp.buf.implementation, opts)
map("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
map("n", "<leader>ern", vim.lsp.buf.rename, { desc = "Rename symbol" })

map("n", "<leader>eca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "]e", function()
	vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "Next error only" })

map("n", "[e", function()
	vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "Previous error only" })
---
local function focus_newest_float()
	local floats = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		local cfg = vim.api.nvim_win_get_config(win)
		if cfg and cfg.relative ~= "" then
			table.insert(floats, { win = win, z = cfg.zindex or 50 })
		end
	end
	table.sort(floats, function(a, b)
		return a.z < b.z
	end)
	local last = floats[#floats]
	if last and vim.api.nvim_win_is_valid(last.win) then
		vim.api.nvim_set_current_win(last.win)
		return true
	end
	return false
end
map("n", "<leader>efm", function()
	vim.diagnostic.open_float(nil, { scope = "line", focusable = true, focus = false })
	-- small defer so the window exists before we try to focus it
	vim.defer_fn(focus_newest_float, 10)
	-- vim.diagnostic.open_float(nil, { focus = true })
end, { desc = "Show diagnostic and focus" })

-- Format
map({ "n", "v" }, "<leader>er", function()
	require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Format buffer" })

map("n", "<leader>ec", comment.toggle.linewise.current, { desc = "Toggle line comment (current line)" })

-- VISUAL: whole selection (note: no `.current()`)
map("x", "<leader>ec", function()
	vim.api.nvim_feedkeys(esc, "nx", false) -- keep visual range marks
	comment.toggle.linewise(vim.fn.visualmode()) -- comment selected lines
end, { desc = "Toggle line comment on selection" })

map("n", "<leader>eer", "<leader>rn", { remap = true })
-- DAP
map("n", "<F9>", function()
	require("dap").continue()
end, { desc = "DAP Continue" })
map("n", "<F8>", function()
	require("dap").step_over()
end, { desc = "DAP Step Over" })
map("n", "<F7>", function()
	require("dap").step_into()
end, { desc = "DAP Step Into" })
map("n", "<F6>", function()
	require("dap").step_out()
end, { desc = "DAP Step Out" })
map("n", "<leader>db", function()
	require("dap").toggle_breakpoint()
end, { desc = "Toggle BP" })
map("n", "<leader>du", function()
	require("dapui").toggle()
end, { desc = "DAP UI" })

-- terminal
--

-- map("n", "<leader>ot", ":belowright 15split | term<CR>", { desc = "Open terminal split" })
map("n", "<leader>ot", function()
	vim.cmd("ToggleTerm direction=horizontal count=1")
end, { desc = "Terminal 1 (bottom)" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
-- window operations
map("n", "<leader>w", "<C-w>", { remap = true, desc = "Window prefix" })
-- So now:
--   <leader>wh = go left
--   <leader>wj = go down
--   <leader>wk = go up
--   <leader>wl = go right
--   <leader>ws = split horizontally
--   <leader>wv = split vertically
--   <leader>wc = close window
--   <leader>wo = only this window

-- Terminal mode: first leave terminal mode then send <C-w>
map("t", "<leader>w", [[<C-\><C-n><C-w>]], { remap = true, desc = "Window prefix (terminal)" })
map("n", "<C-h>", "3<C-w><", opts) -- make window 2 cols narrower
map("n", "<C-l>", "3<C-w>>", opts) -- make window 2 cols wider
map("n", "<C-k>", "3<C-w>+", opts) -- make window 2 rows taller
map("n", "<C-j>", "3<C-w>-", opts) -- make window 2 rows shorter
vim.keymap.set("n", "<leader>wm", function()
	local buf = vim.api.nvim_get_current_buf()
	vim.cmd("wincmd l") -- jump to right window
	vim.api.nvim_win_set_buf(0, buf) -- set that window's buffer
	vim.cmd("wincmd h") -- (optional) jump back
end, { desc = "Move buffer to right window" })
-- map("n", "<leader>bn", b.cycle_next, { desc = "Next buffer" })
-- map("n", "<leader>bp", b.cycle_prev, { desc = "Prev buffer" })
-- map("n", "<leader>bc", ":bdelete<CR>", { desc = "Close buffer" })
-- local function smart_bdelete()
-- 	local bufnr = vim.api.nvim_get_current_buf()
-- 	-- special/side buffers should keep :q behavior
-- 	local bt = vim.bo.buftype
-- 	local ft = vim.bo.filetype
-- 	local special_ft = { NvimTree = true, aerial = true, qf = true, help = true, lazy = true, ["neo-tree"] = true }
--
-- 	if bt ~= "" or special_ft[ft] then
-- 		vim.cmd("quit")
-- 		return
-- 	end
--
-- 	-- If more than one listed buffer, move to next then delete current
-- 	local listed = vim.fn.getbufinfo({ buflisted = 1 })
-- 	if #listed > 1 then
-- 		-- prefer next, fallback to previous
-- 		local ok = pcall(vim.cmd, "bnext")
-- 		if not ok then
-- 			pcall(vim.cmd, "bprevious")
-- 		end
-- 	else
-- 		-- this was the only buffer: open a fresh one in-place
-- 		vim.cmd("enew")
-- 	end
--
-- 	-- finally delete old buffer
-- 	pcall(vim.cmd, "bdelete " .. bufnr)
-- end
map("n", "<leader>tn", ":enew<CR>", { desc = "New tab" })
-- map("n", "<leader>tc", ":bdelete<CR>", { desc = "Close tab" })

map("n", "<leader>tc", smart_bdelete_utils.smart_bdelete, { desc = "Close tab" })
vim.api.nvim_create_user_command("Bclose", smart_bdelete_utils.smart_bdelete, {})
map("n", "<leader>tl", ":BufferLineCycleNext<CR>", { desc = "Next tab" })
map("n", "<leader>th", ":BufferLineCyclePrev<CR>", { desc = "Prev tab" })
-- bookmarks
map("n", "<leader>bb", function()
	bookmarks.toggle_bookmarks()
end)

map("n", "<leader>ba", function()
	bookmarks.add_bookmarks(false)
end)
map("n", "<leader>bc", function()
	bookmarks.close_bookmarks()
end)

-- git keymap

map("n", "<leader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage hunk" })
map("n", "<leader>gr", ":Gitsigns reset_hunk<CR>", { desc = "Reset hunk" })
map("n", "<leader>gS", ":Gitsigns stage_buffer<CR>", { desc = "Stage buffer" })
map("n", "<leader>gP", ":Gitsigns preview_hunk<CR>", { desc = "Preview hunk" })
map("n", "<leader>gb", ":Gitsigns toggle_current_line_blame<CR>", { desc = "Toggle blame" })
map("n", "]h", function()
	require("gitsigns").nav_hunk("next")
end, { desc = "Next hunk" })
map("n", "[h", function()
	require("gitsigns").nav_hunk("prev")
end, { desc = "Prev hunk" })

-- === Diffview (unchanged) ===
map("n", "<leader>gd", ":DiffviewOpen<CR>", { desc = "Diff (index vs working)" })
map("n", "<leader>gD", ":DiffviewOpen HEAD~..HEAD<CR>", { desc = "Diff last commit" })
map("n", "<leader>gh", ":DiffviewFileHistory %<CR>", { desc = "File history (current)" })
map("n", "<leader>gH", ":DiffviewFileHistory<CR>", { desc = "Repo history" })
map("n", "<leader>gq", ":DiffviewClose<CR>", { desc = "Close Diffview" })

-- === Neogit: actions (status / commit / branches / pull / push) ===
map("n", "<leader>gg", ":Neogit kind=auto<CR>", { desc = "Neogit status" })
map("n", "<leader>gc", ":Neogit commit<CR>", { desc = "Neogit commit popup" })
map("n", "<leader>gb", ":Neogit branch<CR>", { desc = "Neogit branch popup" })
map("n", "<leader>gF", ":Neogit pull<CR>", { desc = "Neogit pull" })
map("n", "<leader>gP", ":Neogit push<CR>", { desc = "Neogit push" })

-- Tip: inside Neogit status buffer:
--   s = stage hunk/file, u = unstage, cc = commit, P = push, F = pull, etc.

-- === Telescope: keep ONLY for searching ===
map("n", "<leader>sc", ":Telescope git_commits<CR>", { desc = "Search commits" })
map("n", "<leader>sC", ":Telescope git_bcommits<CR>", { desc = "Search commits (current file)" })
map("n", "<leader>sb", ":Telescope git_branches<CR>", { desc = "Search branches" })
map("n", "<leader>ss", ":Telescope git_status<CR>", { desc = "Search changed files" })

-- persistence
map("n", "<leader>qs", ":AutoSession save<CR>", { desc = "Session: Save" })
map("n", "<leader>qr", ":AutoSession restore<CR>", { desc = "Session: Restore for cwd" })
map("n", "<leader>ql", ":AutoSession restore_last<CR>", { desc = "Session: Restore last" })
map("n", "<leader>qd", ":AutoSession delete<CR>", { desc = "Session: Delete" })

-- Telescope session search
map("n", "<leader>qf", function()
	require("telescope").extensions["session-lens"].search_session()
end, { desc = "Session: Find (Telescope)" })

map("n", "<leader>oa", "<cmd>AerialToggle right<CR>", { desc = "Outline (right)" })
map("n", "an", require("aerial").next, { desc = "Next symbol" })
map("n", "ap", require("aerial").prev, { desc = "Prev symbol" })
map("n", "<leader>o", function()
	local api = require("nvim-tree.api")
	local node = api.tree.get_node_under_cursor()
	if not node then
		return
	end

	local path = node.absolute_path
	local uv = vim.loop

	-- if it's a file, open its parent dir; if it's a dir, open it
	local dir = uv.fs_stat(path).type == "directory" and path or vim.fn.fnamemodify(path, ":h")
	vim.fn.jobstart({ "dolphin", dir }, { detach = true })
end, { desc = "Open selected folder in Dolphin" })

-- edgy size settings
--
local function resize_smart(dir, step)
	-- try Edgy first
	local ok, edgy = pcall(require, "edgy")
	if ok then
		local win = edgy.get_win() -- current Edgy window or nil
		if win then
			if dir == "left" then
				win:resize("width", -step)
				return
			end
			if dir == "right" then
				win:resize("width", step)
				return
			end
			if dir == "up" then
				win:resize("height", step)
				return
			end
			if dir == "down" then
				win:resize("height", -step)
				return
			end
		end
	end
	-- fallback: normal windows
	local map = { left = "<", right = ">", up = "+", down = "-" }
	vim.cmd(("normal! %d<C-w>%s"):format(step, map[dir]))
end

local opts = { noremap = true, silent = true, desc = "Smart resize (Edgy-aware)" }
map("n", "<C-Left>", function()
	resize_smart("left", 3)
end, opts)
map("n", "<C-Right>", function()
	resize_smart("right", 3)
end, opts)
map("n", "<C-Up>", function()
	resize_smart("up", 3)
end, opts)
map("n", "<C-Down>", function()
	resize_smart("down", 3)
end, opts)

-- Optional: equalize edgy panes (bind to whatever you like)
map("n", "<leader>o=", function()
	local win = require("edgy").get_win()
	if win then
		win.view.edgebar:equalize()
	end
end, { desc = "Equalize Edgy panes" })
