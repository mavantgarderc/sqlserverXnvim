-- config/lua/plugins/sql-lsp.lua

return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
		},
		config = function()
			local ok_mason, mason = pcall(require, "mason")
			if ok_mason then
				mason.setup()
			end

			local ok_mason_lsp, mason_lspconfig = pcall(require, "mason-lspconfig")
			if ok_mason_lsp then
				mason_lspconfig.setup({
					ensure_installed = {
						"sqlls",
						"sqls",
						"postgres_lsp",
					},
					automatic_installation = true,
				})
			end

			local caps = vim.lsp.protocol.make_client_capabilities()
			require("sqlx.lsp.sql").setup(caps)
		end,
	},
}
