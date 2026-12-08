local oil = require("oil")

oil.setup()

local function root()
	return require("core.root").get()
end

-- Existing behavior
vim.keymap.set("n", "-", oil.open, { desc = "Open parent directory" })

-- Open project root
vim.keymap.set("n", "<leader>e", function()
	oil.open(root())
end, { desc = "Open project root" })

-- Change cwd to project root
vim.keymap.set("n", "<leader>pr", function()
	local r = root()

	vim.cmd("cd " .. vim.fn.fnameescape(r))
	print("Project root: " .. r)
end, { desc = "Change to project root" })
