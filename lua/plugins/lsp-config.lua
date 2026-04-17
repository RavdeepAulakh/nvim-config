return {
  {
    "williamboman/mason.nvim",
    lazy = false,
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = false,
    opts = {
      automatic_installation = true,
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    config = function()
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if has_cmp then
        capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
      end
      local servers = { "ts_ls", "solargraph", "html", "lua_ls" }

      if vim.lsp.config and vim.lsp.enable then
        for _, server in ipairs(servers) do
          pcall(vim.lsp.config, server, {
            capabilities = capabilities,
          })
          pcall(vim.lsp.enable, server)
        end
      else
        local lspconfig = require("lspconfig")
        for _, server in ipairs(servers) do
          local ok, lsp_server = pcall(function()
            return lspconfig[server]
          end)
          if ok and lsp_server then
            lsp_server.setup({
              capabilities = capabilities,
            })
          end
        end
      end

      vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
      vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, {})
      vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, {})
      vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, {})
    end,
  },
}
