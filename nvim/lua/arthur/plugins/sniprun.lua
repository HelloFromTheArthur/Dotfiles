return {
	"michaelb/sniprun",
	build = "sh install.sh",
	opts = {
		display = { "VirtualTextOk", "VirtualTextErr" },
	},
	keys = {
		{ "<leader>r", "<Plug>SnipRun", mode = { "n", "v" }, desc = "Run snippet inline" },
		{ "<leader>rc", "<Plug>SnipClose", mode = "n", desc = "Clear inline output" },
	},
}
