return {
	"ray-x/lsp_signature.nvim",
	event = "InsertEnter",
	opts = {
		bind = true,
		floating_window = true, -- show popup above the line as you type
		hint_enable = true, -- show virtual text hint next to the line
		hint_prefix = "🐼 ",
		handler_opts = {
			border = "rounded",
		},
		toggle_key = "<C-k>", -- press Ctrl+k in insert/normal mode to toggle signature popup
	},
}
