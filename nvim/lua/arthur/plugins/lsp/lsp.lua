return {
  "hrsh7th/cmp-nvim-lsp",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    { "antosha417/nvim-lsp-file-operations", config = true },
    { "folke/lazydev.nvim", opts = {} },
  },
  config = function()
    local cmp_nvim_lsp = require("cmp_nvim_lsp")
    local capabilities = cmp_nvim_lsp.default_capabilities()

    vim.lsp.config("*", {
      capabilities = capabilities,
    })

    vim.lsp.config("nixd", {
      cmd = { "nixd" },
      filetypes = { "nix" },
      root_markers = { "flake.nix", ".git" },
      settings = {
        nixd = {
          formatting = {
            command = { "alejandra" },
          },
        },
      },
    })

    vim.lsp.enable("nixd")
  end,
}
