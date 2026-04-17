return {
	"nvimtools/none-ls.nvim",
	config = function()
		local null_ls = require("null-ls")
		local sources = {}

		local function add_builtin(group, name)
			local ok, builtin = pcall(function()
				return null_ls.builtins[group][name]
			end)
			if ok and builtin then
				table.insert(sources, builtin)
			end
		end

		add_builtin("formatting", "stylua")
		add_builtin("diagnostics", "rubocop")
		add_builtin("formatting", "rubocop")
		add_builtin("formatting", "prettier")
		add_builtin("formatting", "isort")
		add_builtin("formatting", "black")

		null_ls.setup({
			sources = sources,
		})

		vim.keymap.set("n", "<leader>gf", vim.lsp.buf.format, {})
	end,
}
