return {
	"MarcHamamji/runner.nvim",
	dependencies = {
		"nvim-telescope/telescope.nvim",
		"nvim-lua/plenary.nvim",
	},
	keys = {
		{ "<leader><Space>", desc = "Run file" },
	},
	config = function()
		vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
		vim.api.nvim_set_hl(0, "FloatBorder", { bg = "none" })
		vim.env.PATH = vim.env.PATH .. ":" .. vim.fn.expand("~/.bun/bin")

		local runner = require("runner")
		local helpers = require("runner.handlers.helpers")
		local utils = require("arthur.core.utils")

		runner.setup({
			position = "right",
			width = 25,
		})

		-- LaTeX
		runner.set_handler("tex", function(bufnr)
			helpers.shell_handler("pdflatex --output-directory=out " .. vim.fn.expand("%"))(bufnr)
		end)

		-- C
		runner.set_handler("c", function(bufnr)
			local filename = vim.fn.expand("%:t:r")
			local output = "out/" .. filename
			local cmd = string.format("mkdir -p out && gcc %s -o %s && ./%s", vim.fn.expand("%"), output, output)
			helpers.shell_handler(cmd)(bufnr)
		end)

		-- Go
		runner.set_handler("go", function(bufnr)
			helpers.shell_handler("go run " .. vim.fn.expand("%"))(bufnr)
		end)

		-- JS
		runner.set_handler("javascript", function(bufnr)
			helpers.shell_handler("node " .. vim.fn.expand("%"))(bufnr)
		end)

		-- C++
		runner.set_handler("cpp", function(bufnr)
			local filename = vim.fn.expand("%:t:r")
			local output = "out/" .. filename
			local cmd = string.format("mkdir -p out && g++ %s -o %s && ./%s", vim.fn.expand("%"), output, output)
			helpers.shell_handler(cmd)(bufnr)
		end)

		-- TS
		runner.set_handler("typescript", function(bufnr)
			helpers.shell_handler("bun run " .. vim.fn.expand("%"))(bufnr)
		end)

		-- Bash
		runner.set_handler({ "sh", "bash" }, function(bufnr)
			helpers.shell_handler("bash " .. vim.fn.expand("%"))(bufnr)
		end)

		-- Keymap
		utils.map("n", "<leader><Space>", function()
			local win = vim.api.nvim_get_current_win()
			runner.run()
			vim.api.nvim_set_current_win(win)
		end, { desc = "Runner" })
	end,
}
