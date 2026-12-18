require("arthur.core")
require("arthur.lazy")
require("arthur.lsp")
vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "yellow" })
vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "yellow" })
vim.api.nvim_set_hl(0, "TreesitterContextLineNumber", {
	fg = "yellow",
})

vim.api.nvim_set_hl(0, "TreesitterContextLineNumberBottom", {
	fg = "yellow",
})
vim.o.autoread = true

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
	pattern = "*",
	callback = function()
		if vim.fn.mode() ~= "c" then
			vim.cmd("checktime")
		end
	end,
})
