return {
	{
		"ibhagwan/fzf-lua",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},

		config = function()
			local fzf = require("fzf-lua")

			fzf.register_ui_select()

			fzf.setup({
				winopts = {
					height = 0.85,
					width = 0.85,
					border = "rounded",
					winblend = 0,
					backdrop = 100,

					preview = {
						layout = "flex",
						flip_columns = 120,
						hidden = true,
						default = "bat_native",
						winblend = 0,
					},
				},

				files = {
					fd_opts = "--type f --hidden --strip-cwd-prefix --exclude .git --exclude node_modules --exclude .venv",
				},

				grep = {
					rg_glob = true,
					glob_flag = "--iglob",
					glob_separator = "%s%-%-",
					rg_opts = table.concat({
						"--sort-files",
						"--hidden",
						"--column",
						"--line-number",
						"--no-heading",
						"--color=always",
						"--smart-case",
						"-g '!{.git,node_modules,.venv}/*'",
					}, " "),
				},

				ui_select = {
					winopts = {
						preview = {
							hidden = "hidden",
						},
					},
				},

				lsp = {
					jump1 = true,
					ignore_current_line = true,
				},

				fzf_opts = {
					["--cycle"] = true,
				},
			})

			vim.api.nvim_set_hl(0, "FzfLuaNormal", { link = "Normal" })
			vim.api.nvim_set_hl(0, "FzfLuaBorder", { link = "FloatBorder" })
			vim.api.nvim_set_hl(0, "FzfLuaBackdrop", { bg = "NONE" })

			-- Telescope-style keymaps
			vim.keymap.set("n", "<leader>ff", fzf.files, {
				desc = "Find files",
			})

			vim.keymap.set("n", "<leader>fr", fzf.oldfiles, {
				desc = "Recent files",
			})

			vim.keymap.set("n", "<leader>fs", fzf.live_grep, {
				desc = "Find string in cwd",
			})

			vim.keymap.set("n", "<leader>fc", fzf.grep_cword, {
				desc = "Find word under cursor",
			})

			vim.keymap.set("n", "<leader>fk", fzf.keymaps, {
				desc = "Find keymaps",
			})

			vim.keymap.set("n", "<leader>fb", fzf.buffers, {
				desc = "Find buffers",
			})

			vim.keymap.set("n", "<leader>fn", function()
				fzf.files({
					cwd = vim.fn.stdpath("config"),
				})
			end, {
				desc = "Find Neovim files",
			})
		end,
	},
}
