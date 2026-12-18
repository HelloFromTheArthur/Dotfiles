return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	event = { "BufReadPre", "BufNewFile" },
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter").setup({})

		local parsers = {
			"json",
			"javascript",
			"typescript",
			"tsx",
			"yaml",
			"html",
			"css",
			"prisma",
			"markdown",
			"markdown_inline",
			"svelte",
			"graphql",
			"bash",
			"lua",
			"vim",
			"vimdoc",
			"query",
			"go",
			"gomod",
			"gowork",
			"c",
			"cpp",
			"java",
			"python",
			"dockerfile",
			"gitignore",
		}

		require("nvim-treesitter").install(parsers)

		vim.treesitter.language.register("bash", "zsh")
	end,
}
