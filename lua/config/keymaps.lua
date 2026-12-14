-- [[ Basic Keymaps ]]

-- Keymaps for better default experience
-- See `:help vim.keymap.set()`
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })
vim.keymap.set({ "v" }, "<leader>y", '"+y', { desc = "Copy to clipboard" })
-- A reference to paste into a coding agent: /abs/path:12, or /abs/path:12-20 for a selection.
local function copy_reference(buf, first, last)
	if first > last then
		first, last = last, first
	end
	local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":p")
	local ref = path .. ":" .. first .. (first ~= last and "-" .. last or "")
	vim.fn.setreg("+", ref)
	vim.notify("Copied " .. ref)
end

local function leave_visual()
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end

vim.keymap.set("n", "<leader>Y", function()
	copy_reference(0, vim.fn.line("."), vim.fn.line("."))
end, { desc = "Copy file:line reference to clipboard" })
vim.keymap.set("v", "<leader>Y", function()
	copy_reference(0, vim.fn.line("v"), vim.fn.line("."))
	leave_visual()
end, { desc = "Copy file:line reference to clipboard" })

-- Right click copies the same reference: the selection, or with none the clicked line.
vim.keymap.set("v", "<RightMouse>", function()
	copy_reference(0, vim.fn.line("v"), vim.fn.line("."))
	leave_visual()
end, { desc = "Copy file:line reference to clipboard" })
vim.keymap.set("n", "<RightMouse>", function()
	local mouse = vim.fn.getmousepos()
	-- line is 0 on a status line or border, and the file tree, terminals and the like are not files.
	if mouse.line == 0 or vim.bo[vim.api.nvim_win_get_buf(mouse.winid)].buftype ~= "" then
		return
	end
	copy_reference(vim.api.nvim_win_get_buf(mouse.winid), mouse.line, mouse.line)
end, { desc = "Copy file:line reference to clipboard" })

-- Diagnostic keymaps
vim.keymap.set("n", "<leader>k", function()
	vim.diagnostic.open_float({ focusable = true, scope = "cursor" })
end, { desc = "Open diagnostic float (focusable)" })

-- Shift blocks in visual mode
vim.keymap.set("v", "<", "<gv", { desc = "Shift block left" })
vim.keymap.set("v", ">", ">gv", { desc = "Shift block right" })

-- Buffer keymaps
vim.keymap.set("n", "<leader><enter>", "<cmd>BufferLineTogglePin<CR>", { desc = "Pin buffer" })
vim.keymap.set("n", "<leader><space>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader><backspace>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>x", "<cmd>bdelete<CR>", { desc = "Close buffer" })
vim.keymap.set("n", "<leader>\\", "<cmd>BufferLinePick<CR>", { desc = "Pick buffer" })
vim.keymap.set("n", "<leader><delete>", function()
	local groups = require("bufferline.groups")
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and not groups._is_pinned({ id = buf }) then
			vim.api.nvim_buf_delete(buf, {})
		end
	end
end, { desc = "Close unpinned buffers" })
