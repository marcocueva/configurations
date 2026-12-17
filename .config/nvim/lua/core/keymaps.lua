local opts = { noremap = true, silent = true }

local term_opts = { silent = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

--Remap space as leader key
keymap("", "<Space>", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

-- Normal --
-- Better window navigation
keymap("n", "<C-h>", "<C-w>h", opts) -- left window
keymap("n", "<C-k>", "<C-w>k", opts) -- up window
keymap("n", "<C-j>", "<C-w>j", opts) -- down window
keymap("n", "<C-l>", "<C-w>l", opts) -- right window

-- Resize with arrows when using multiple windows
keymap("n", "<C-Up>", ":resize -2<CR>", opts)
keymap("n", "<c-down>", ":resize +2<cr>", opts)
keymap("n", "<c-right>", ":vertical resize -2<cr>", opts)
keymap("n", "<c-left>", ":vertical resize +2<cr>", opts)

-- navigate buffers
keymap("n", "<tab>", ":bnext<cr>", opts) -- Next Tab
keymap("n", "<s-tab>", ":bprevious<cr>", opts) -- Previous tab
keymap("n", "<leader>h", ":nohlsearch<cr>", opts) -- No highlight search

-- move text up and down
keymap("n", "<a-j>", "<esc>:m .+1<cr>==gi", opts) -- Alt-j
keymap("n", "<a-k>", "<esc>:m .-2<cr>==gi", opts) -- Alt-k

-- insert --
-- press jk fast to exit insert mode
keymap("i", "jk", "<esc>", opts) -- Insert mode -> jk -> Normal mode
keymap("i", "kj", "<esc>", opts) -- Insert mode -> kj -> Normal mode

-- visual --
-- stay in indent mode
keymap("v", "<", "<gv", opts) -- Right Indentation
keymap("v", ">", ">gv", opts) -- Left Indentation

-- move text up and down
keymap("v", "<a-j>", ":m .+1<cr>==", opts)
keymap("v", "<a-k>", ":m .-2<cr>==", opts)

-- Visual Block --
-- Move text up and down
--Terminal --
keymap("x", "J", ":move '>+1<CR>gv-gv", opts)
keymap("x", "K", ":move '<-2<CR>gv-gv", opts)
keymap("x", "<A-j>", ":move '>+1<CR>gv-gv", opts)
keymap("x", "<A-k>", ":move '<-2<CR>gv-gv", opts)

--Better terminal navigation
keymap("t", "<C-h>", "<C-\\><C-N><C-w>h", term_opts)
keymap("t", "<C-j>", "<C-\\><C-N><C-w>j", term_opts)
keymap("t", "<C-k>", "<C-\\><C-N><C-w>k", term_opts)
keymap("t", "<C-l>", "<C-\\><C-N><C-w>l", term_opts)

-- Easily escape terminal mode back to normal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", {
	desc = "Exit terminal mode",
})

-- Autoformat
vim.keymap.set({ "n", "v" }, "<leader>mp", function()
	require("conform").format({
		lsp_fallback = true,
		async = false,
		timeout_ms = 500,
	})
end, { desc = "Format file or range (conform)" })

-- Neotree bindnings
vim.keymap.set("n", "<A-n>", ":Neotree toggle<CR>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<A-f>", ":Neotree reveal<CR>", { desc = "Reveal current file in tree" })

-- -- Map <leader>ca to trigger LSP code actions
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP Code Action" })

--Toggle Flashing warning underline
local diagnostics_underlined = true

-- Toggle diagnostic underlines, from a yellow background
vim.keymap.set("n", "<leader>du", function()
	diagnostics_underlined = not diagnostics_underlined

	vim.diagnostic.config({
		underline = diagnostics_underlined,
	})

	print("Diagnostic underlines: " .. (diagnostics_underlined and "ON" or "OFF"))
end, { desc = "Toggle diagnostic underlines" })

-- Php formatting
vim.keymap.set("n", "<leader>lf", function()
	require("conform").format()
end)

-- Linting
vim.keymap.set("n", "<leader>ll", function()
	require("lint").try_lint()
end, { desc = "Run lint" })

-- Diagnostics
local function toggle_diagnostic_loclist()
	-- Check if a location list window is already open
	for _, win in ipairs(vim.fn.getwininfo()) do
		if win.loclist == 1 then
			vim.cmd("lclose")
			return
		end
	end

	-- If closed, populate with current buffer diagnostics and open
	vim.diagnostic.setloclist({ open = true })
end

-- Map <leader>ld to toggle the diagnostic location list
vim.keymap.set("n", "<leader>ld", toggle_diagnostic_loclist, { desc = "Toggle diagnostic location list" })

-- Map <leader>lw to show the diagnostic in a floating window
vim.keymap.set("n", "<leader>lw", function()
	vim.diagnostic.open_float()
end)

-- Map <leader>rw to toggle the diagnostic location list
vim.keymap.set("n", "<leader>rw", function()
	-- Open a prompt in the command line for the user to type the width
	local input = vim.fn.input("Enter column width (default 80): ")
	local width = tonumber(input)

	-- Fall back to 80 if nothing was entered or input was invalid
	if not width or width <= 0 then
		width = 80
	end

	-- Apply the resize and soft-wrap settings
	vim.cmd("vertical resize " .. width)
	vim.opt_local.wrap = true
	vim.opt_local.linebreak = true
end, { desc = "Prompt for width and soft-wrap window" })

-- These keymaps cover the most common ways of working with an agent:
-- 1. Toggle the native Chat window
vim.keymap.set({ "n", "v" }, "<leader>cc", "<cmd>CodeCompanionChat Toggle<cr>", {
	noremap = true,
	silent = true,
	desc = "Toggle CodeCompanion Chat",
})

-- 2. Add visual selection or current buffer to the active Chat buffer
vim.keymap.set("v", "<LocalLeader>ca", "<cmd>CodeCompanionChat Add<cr>", {
	noremap = true,
	silent = true,
	desc = "Add selection to CodeCompanion Chat",
})

vim.keymap.set("n", "<LocalLeader>ca", function()
	require("codecompanion").chat({ params = "#{buffer}" })
end, {
	noremap = true,
	silent = true,
	desc = "Add current buffer to CodeCompanion Chat",
})

-- 3. Send current buffer's LSP diagnostics to Chat and auto-submit
vim.keymap.set("n", "<LocalLeader>cd", function()
	require("codecompanion").chat({
		params = "#{diagnostics} Can you fix these?",
		auto_submit = true,
	})
end, {
	noremap = true,
	silent = true,
	desc = "Send diagnostics to CodeCompanion Chat",
})

-- 4. Open CodeCompanion Actions palette (prompts, inline edits, explain, fix)
vim.keymap.set({ "n", "v" }, "<LocalLeader>cp", "<cmd>CodeCompanionActions<cr>", {
	noremap = true,
	silent = true,
	desc = "Open CodeCompanion Actions",
})

---- To write a prompt from any buffer:
vim.keymap.set({ "n", "v" }, "<LocalLeader>clp", function()
	return require("codecompanion").cli({ prompt = true })
end, { desc = "Prompt the CLI agent" })

---- Adding Context, to share the current buffer, or the visual selection, without writing a prompt:
vim.keymap.set({ "n", "v" }, "<LocalLeader>cla", function()
	return require("codecompanion").cli("#{this}", { focus = false })
end, { desc = "Add context to the CLI agent" })

---- Fixing LSP Diagnostics, to send the current buffer's diagnostics and ask the agent to fix them:
vim.keymap.set("n", "<LocalLeader>cld", function()
	return require("codecompanion").cli("#{diagnostics} Can you fix these?", { focus = false, submit = true })
end, { desc = "Send diagnostics to CLI agent" })

---- Toggle CodeCompanion Chat window instantly
vim.keymap.set({ "n", "v" }, "<leader>clc", function()
	-- Check if any active CodeCompanion chat buffers exist
	local found = false
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		local buf = vim.api.nvim_win_get_buf(win)
		local ft = vim.api.nvim_get_option_value("filetype", { buf = buf })
		if ft == "codecompanion" then
			-- If chat window is open, close it
			vim.api.nvim_win_close(win, true)
			found = true
			break
		end
	end

	--	-- If not open, launch the chat
	if not found then
		vim.cmd("CodeCompanionChat")
	end
end, {
	noremap = true,
	silent = true,
	desc = "Toggle CodeCompanion Chat",
})
-- Enable Copilot suggestions
vim.keymap.set("n", "<leader>cop", "<cmd>Copilot toggle<CR>", {
	desc = "Toggle Copilot suggestions",
})

--------------------------------------------------------------------------
-- Toggle Colorizer on and OFF
vim.keymap.set("n", "<LocalLeader>col", "<cmd>ColorizerAttachToBuffer<cr>")
vim.keymap.set("n", "<LocalLeader>cot", "<cmd>ColorizerToggle<cr>")
-- Toggle Colorizer between foreground and background mode
local colorizer_mode = "background"

vim.keymap.set("n", "<LocalLeader>com", function()
	colorizer_mode = colorizer_mode == "background" and "foreground" or "background"
	local bufnr = vim.api.nvim_get_current_buf()
	require("colorizer").detach_from_buffer(bufnr)
	require("colorizer").attach_to_buffer(bufnr, { mode = colorizer_mode })
	vim.notify("Colorizer: " .. colorizer_mode)
end, { desc = "Colorizer: toggle fg/bg mode" })

--------------------------------------------------------------------------
-- Toggle Colorizer on and OFF
vim.keymap.set("n", "<LocalLeader>col", "<cmd>ColorizerAttachToBuffer<cr>")
vim.keymap.set("n", "<LocalLeader>cot", "<cmd>ColorizerToggle<cr>")

-- Open url under cursor
vim.keymap.set("n", "gx", "<esc>:URLOpenUnderCursor<cr>")

-- Search for highlighted text in buffer
vim.keymap.set("v", "//", 'y/<C-R>"<CR>')

-- Make current file executable
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- === Incremental Save (:Wis) ===

local function incremental_save()
	--------------------------------------------------------------------------
	-- Remember the very first filename.
	--
	-- If we're currently editing:
	--   project_005.py
	--
	-- we still want the next save to become:
	--   project_006.py
	--
	-- not:
	--   project_005_001.py
	--------------------------------------------------------------------------
	local original = vim.b.wis_original

	if not original then
		original = vim.fn.expand("%:p")
		vim.b.wis_original = original
	end

	--------------------------------------------------------------------------
	-- Extract pieces of the path
	local dir = vim.fn.fnamemodify(original, ":h")

	-- Filename without directory
	local filename = vim.fn.fnamemodify(original, ":t")

	-- Split filename into:
	--
	--   foo.txt   -> foo + txt
	--   foo       -> foo + ""
	--------------------------------------------------------------------------
	local stem, ext = filename:match("^(.*)%.([^%.]+)$")

	if not stem then
		stem = filename
		ext = ""
	end

	--------------------------------------------------------------------------
	-- Remove existing incremental suffix from original filename.
	--
	-- Examples:
	--
	--   project_001 -> project
	--   project_123 -> project
	--   project     -> project
	--------------------------------------------------------------------------
	stem = stem:gsub("_(%d+)$", "")

	-- Find next available version number.
	local version = 1
	local newfile

	repeat
		if ext == "" then
			newfile = string.format("%s/%s_%03d", dir, stem, version)
		else
			newfile = string.format("%s/%s_%03d.%s", dir, stem, version, ext)
		end

		version = version + 1
	until vim.fn.filereadable(newfile) == 0

	-- Save current file first.
	vim.cmd("write")

	-- Save buffer under the new filename and switch to it.
	vim.cmd("saveas " .. vim.fn.fnameescape(newfile))

	-- Update tracked original so subsequent saves continue the sequence.
	vim.b.wis_original = original

	print("Incremental save → " .. newfile)
end

-- Create :Wis command

vim.api.nvim_create_user_command("Wis", incremental_save, {
	desc = "Incremental Save",
})

-- Keymap
-- <leader>w
vim.keymap.set("n", "<leader>w", incremental_save, {
	desc = "Incremental Save",
})

-- Jump to project root
vim.keymap.set("n", "<leader>pr", function()
	vim.cmd("cd " .. require("core.root").get())
	print("Root: " .. vim.loop.cwd())
end, {
	desc = "Project Root",
})

-- UndoTree
vim.keymap.set("n", "<leader>ut", vim.cmd.UndotreeToggle)
