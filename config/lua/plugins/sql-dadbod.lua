-- config/lua/plugins/sql-dadbod.lua

return {
	{
		"tpope/vim-dadbod",
		lazy = true,
		cmd = "DB",
		ft = "sql",
	},
	{
		"kristijanhusak/vim-dadbod-ui",
		dependencies = {
			"tpope/vim-dadbod",
			"kristijanhusak/vim-dadbod-completion",
			"tpope/vim-dotenv",
		},
		cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
		config = function()
			require("sqlx.dadbod").setup()
		end,
	},
	{
		"kristijanhusak/vim-dadbod-completion",
		dependencies = { "tpope/vim-dadbod" },
		ft = { "sql", "mysql", "plsql", "sqlite", "postgresql", "psql" },
	},
}
