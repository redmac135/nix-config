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

-- Standard LSP navigation. Buffer-local so Neovim's native gd/gD/gr behaviour
-- is untouched in buffers without an attached language server.
local lsp_navigation = {
	{ "gd", "definition", "Go to Definition" },
	{ "gD", "declaration", "Go to Declaration" },
	{ "gr", "references", "Find References" },
	{ "gI", "implementation", "Go to Implementation" },
	{ "gy", "type_definition", "Go to Type Definition" },
}
local lsp_navigation_group = vim.api.nvim_create_augroup("lsp_navigation_keymaps", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
	group = lsp_navigation_group,
	callback = function(args)
		for _, map in ipairs(lsp_navigation) do
			vim.keymap.set("n", map[1], vim.lsp.buf[map[2]], { buffer = args.buf, desc = map[3] })
		end
	end,
})
vim.api.nvim_create_autocmd("LspDetach", {
	group = lsp_navigation_group,
	callback = function(args)
		local remaining = vim.tbl_filter(function(client)
			return client.id ~= args.data.client_id
		end, vim.lsp.get_clients({ bufnr = args.buf }))
		if #remaining == 0 then
			for _, map in ipairs(lsp_navigation) do
				pcall(vim.keymap.del, "n", map[1], { buffer = args.buf })
			end
		end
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
