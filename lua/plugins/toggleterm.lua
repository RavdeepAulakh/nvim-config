return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      direction = "horizontal",
      size = 14,
      start_in_insert = true,
      persist_size = true,
    },
    config = function(_, opts)
      require("toggleterm").setup(opts)
      local terms = require("toggleterm.terminal")

      local function kill_current_terminal()
        if vim.bo.buftype ~= "terminal" then
          vim.notify("Current buffer is not a terminal", vim.log.levels.WARN)
          return
        end

        local job = vim.b.terminal_job_id
        if type(job) == "number" and job > 0 then
          pcall(vim.fn.jobstop, job)
        end
        vim.cmd("bd!")
      end

      local function cycle_terminal(step)
        local all = terms.get_all()
        if #all == 0 then
          vim.cmd("1ToggleTerm")
          return
        end

        local open_terms = vim.tbl_filter(function(term)
          return term:is_open()
        end, all)
        local candidates = #open_terms > 0 and open_terms or all

        local current = terms.get_focused_id() or vim.b.toggle_number or candidates[1].id
        local idx = 1
        for i, term in ipairs(candidates) do
          if term.id == current then
            idx = i
            break
          end
        end

        local next_idx = ((idx - 1 + step) % #candidates) + 1
        local target = candidates[next_idx]
        if target:is_open() then
          target:focus()
        else
          target:open()
        end
      end

      vim.keymap.set("n", "<leader>tt", "<cmd>ToggleTerm direction=horizontal<CR>", {
        desc = "Toggle terminal",
      })
      vim.keymap.set("n", "<leader>tn", function()
        cycle_terminal(1)
      end, {
        desc = "Next terminal",
      })
      vim.keymap.set("n", "<leader>tp", function()
        cycle_terminal(-1)
      end, {
        desc = "Previous terminal",
      })
      vim.keymap.set("n", "<leader>tk", kill_current_terminal, {
        desc = "Kill terminal job",
      })
      vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], {
        desc = "Exit terminal mode",
      })
      vim.keymap.set("t", "<leader>tn", function()
        vim.cmd("stopinsert")
        cycle_terminal(1)
      end, {
        desc = "Next terminal",
      })
      vim.keymap.set("t", "<leader>tp", function()
        vim.cmd("stopinsert")
        cycle_terminal(-1)
      end, {
        desc = "Previous terminal",
      })
      vim.keymap.set("t", "<leader>tk", function()
        vim.cmd("stopinsert")
        kill_current_terminal()
      end, {
        desc = "Kill terminal job",
      })
    end,
  },
}
