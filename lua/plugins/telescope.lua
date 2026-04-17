return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-ui-select.nvim",
    },
    config = function()
      local ok_configs = pcall(require, "nvim-treesitter.configs")
      if not ok_configs then
        package.preload["nvim-treesitter.configs"] = function()
          return {
            is_enabled = function()
              return false
            end,
            get_module = function()
              return { additional_vim_regex_highlighting = false }
            end,
          }
        end
      end

      local ok_parsers, ts_parsers = pcall(require, "nvim-treesitter.parsers")
      if ok_parsers then
        if type(ts_parsers.ft_to_lang) ~= "function" then
          ts_parsers.ft_to_lang = function(ft)
            if vim.treesitter and vim.treesitter.language and vim.treesitter.language.get_lang then
              return vim.treesitter.language.get_lang(ft) or ft
            end
            return ft
          end
        end

        if type(ts_parsers.get_parser) ~= "function" then
          ts_parsers.get_parser = function(bufnr, lang)
            return vim.treesitter.get_parser(bufnr, lang)
          end
        end
      end

      local telescope = require("telescope")
      local builtin = require("telescope.builtin")

      telescope.setup({
        defaults = {
          file_ignore_patterns = {
            "node_modules",
            "env",
          },
          preview = {
            treesitter = false,
          },
        },
        extensions = {
          ["ui-select"] = require("telescope.themes").get_dropdown({}),
        },
      })

      telescope.load_extension("ui-select")
      vim.keymap.set("n", "<C-p>", builtin.find_files, { desc = "Telescope find files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
      vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = "Telescope grep word under cursor" })
    end,
  },
}
