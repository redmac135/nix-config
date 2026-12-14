-- VIM KEYMAPS --

-- Format
local conform = require("conform")
vim.keymap.set("n", "<leader>fm", function()
	conform.format({ lsp_fallback = true })
end, { desc = "Format Document", noremap = true, silent = true })

-- Clear search highlight
vim.keymap.set("n", "<Esc>", ":nohlsearch<CR><Esc>", { desc = "Clear search highlight", noremap = true, silent = true })

-- Show code actions
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action", noremap = true })

-- Show line diagnostics in a popup
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics", noremap = true })

-- Go to definition
vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, { desc = "Go to Definition", noremap = true })

-- Find references
vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, { desc = "Find References", noremap = true })

-- Jump to type definition
vim.keymap.set("n", "<leader>gt", vim.lsp.buf.type_definition, { desc = "Type Definition", noremap = true })

-- Standard LSP navigation, buffer-local so native gd/gr work without a server
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local function map(lhs, fn, desc)
			vim.keymap.set("n", lhs, fn, { buffer = args.buf, desc = desc })
		end
		map("gd", vim.lsp.buf.definition, "Go to Definition")
		map("gD", vim.lsp.buf.declaration, "Go to Declaration")
		map("gr", vim.lsp.buf.references, "Find References")
		map("gI", vim.lsp.buf.implementation, "Go to Implementation")
		map("gy", vim.lsp.buf.type_definition, "Go to Type Definition")
	end,
})

-- Rename symbol
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol", noremap = true })

-- OIL KEYMAPS --
vim.keymap.set("n", "<C-N>", ":Oil<CR>") -- Open Oil

-- MINI KEYMAPS --
local comment = require("mini.comment")

-- Normal mode: toggle current line
vim.keymap.set("n", "<leader>/", function()
	comment.toggle_lines(vim.fn.line("."), vim.fn.line("."))
end, { desc = "Toggle comment (line)" })

-- Visual mode: toggle selection
vim.keymap.set("x", "<leader>/", function()
	local start_line = vim.fn.line("v")
	local end_line = vim.fn.line(".")
	-- Ensure start <= end
	if start_line > end_line then
		start_line, end_line = end_line, start_line
	end
	comment.toggle_lines(start_line, end_line)
end, { desc = "Toggle comment (selection)" })

-- CMP KEYMAPS --
-- (Handled in cmp.lua)

-- COPILOT KEYMAPS --
local copilot_suggestion = require("copilot.suggestion")
vim.keymap.set("i", "<M-l>", function()
	local cmp = require("cmp")
	local entry = cmp.visible() and cmp.get_selected_entry()
	if entry and entry.source.name == "copilot" then
		cmp.confirm({ select = false })
	elseif not cmp.visible() then
		copilot_suggestion.accept()
	end
end, { desc = "Accept Copilot suggestion" })
vim.keymap.set("i", "<M-]>", copilot_suggestion.next, { desc = "Next Copilot suggestion" })
vim.keymap.set("i", "<M-[>", copilot_suggestion.prev, { desc = "Previous Copilot suggestion" })
vim.keymap.set("i", "<C-]>", copilot_suggestion.dismiss, { desc = "Dismiss Copilot suggestion" })

-- SNACKS LAZYGIT KEYMAPS --
vim.keymap.set("n", "<leader>lg", function()
	Snacks.lazygit.open()
end, { desc = "Open Lazygit", noremap = true, silent = true })

-- SNACKS PICKER KEYMAPS --
vim.keymap.set("n", "<leader>ff", function()
	Snacks.picker.files()
end, { desc = "Pick Find Files" })
vim.keymap.set("n", "<leader>fh", function()
	Snacks.picker.help()
end, { desc = "Pick Help Tags" })
vim.keymap.set("n", "<leader>fw", function()
	Snacks.picker.grep()
end, { desc = "Pick Live Grep" })
vim.keymap.set("n", "<leader>fb", function()
	Snacks.picker.buffers()
end, { desc = "Pick Buffers" })
vim.keymap.set("n", "<leader>fd", function()
	Snacks.picker.diagnostics()
end, { desc = "Pick Diagnostics" })
vim.keymap.set("n", "<leader>fc", function()
	Snacks.picker.commands()
end, { desc = "Pick Commands" })
vim.keymap.set("n", "<leader>fo", function()
	Snacks.picker.recent()
end, { desc = "Pick Recent Files" })
vim.keymap.set("n", "<leader>gs", function()
	Snacks.picker.git_status()
end, { desc = "Pick Git Status" })

-- SNACKS EXPLORER KEYMAPS --
vim.keymap.set("n", "<leader>e", function()
	Snacks.explorer.open()
end, { desc = "Open Snacks Explorer", noremap = true, silent = true })
