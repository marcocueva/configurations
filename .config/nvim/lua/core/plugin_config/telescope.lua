require("telescope").setup({
	defaults = {
		file_ignore_patterns = {
			"node%_modules/.*",
			"^.git/",
			"%.venv/.*",
			"target/.*",
			"__pycache__",
			"build/.*",
		},
		preview = {
			treesitter = false,
		},
	},
})

local builtin = require("telescope.builtin")

local function root()
	return require("core.root").get()
end

-- Project-aware file search
vim.keymap.set("n", "<C-p>", function()
	builtin.find_files({
		cwd = root(),
	})
end, { desc = "Find files (project root)" })

vim.keymap.set("n", "<leader>ff", function()
	builtin.find_files({
		cwd = root(),
	})
end, { desc = "Find files (project root)" })

vim.keymap.set("n", "<leader>ffg", builtin.find_files, { desc = "Telescope find files GLOBALLY" })
-- Project-aware grep
vim.keymap.set("n", "<Space>fg", function()
	builtin.live_grep({
		cwd = root(),
	})
end, { desc = "Live grep (project root)" })

-- Keep these unchanged
vim.keymap.set("n", "<Space><Space>", builtin.oldfiles, { desc = "Telescope old files" })

vim.keymap.set("n", "<Space>fh", builtin.help_tags, { desc = "Telescope help tags" })

-- Debug command
vim.api.nvim_create_user_command("Root", function()
	print(root())
end, {})
