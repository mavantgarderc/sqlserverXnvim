-- config/lua/sqlx/dadbod.lua
-- Dadbod + UI + completion + .env integration.

local M = {}

function M.setup()
	-- DBUI defaults
	vim.g.db_ui_use_nerd_fonts = 1
	vim.g.db_ui_show_database_icon = 1
	vim.g.db_ui_force_echo_notifications = 1
	vim.g.db_ui_win_position = "left"
	vim.g.db_ui_winwidth = 40
	vim.g.db_ui_save_location = vim.fn.stdpath("config") .. "/db_ui"
	vim.g.db_ui_auto_execute_table_helpers = 1
	vim.g.db_ui_execute_on_save = 0

	-- Local helpers
	local function map(mode, lhs, rhs, opts)
		local options = { noremap = true, silent = true }
		if opts then
			options = vim.tbl_extend("force", options, opts)
		end
		vim.keymap.set(mode, lhs, rhs, options)
	end

	local function with_db(callback)
		local db = vim.b.db or vim.g.db
		if db then
			callback(db)
			return
		end

		local conns = vim.g.dbs or {}
		if vim.tbl_isempty(conns) then
			vim.notify("No database connections configured", vim.log.levels.WARN)
			return
		end

		vim.ui.select(vim.tbl_keys(conns), { prompt = "Select database:" }, function(choice)
			if choice and conns[choice] then
				callback(conns[choice])
			end
		end)
	end

	-- Keymaps module
	local ok, keymaps = pcall(require, "sqlx.keymaps.dadbod")
	if ok and type(keymaps.setup) == "function" then
		pcall(keymaps.setup, map, with_db)
	else
		vim.notify("sqlx.keymaps.dadbod not found or failed to load", vim.log.levels.WARN)
	end

	-- Load .env (project first, then config)
	local dotenv_path = vim.fn.getcwd() .. "/.env"
	local config_env = vim.fn.stdpath("config") .. "/.env"
	if vim.fn.filereadable(dotenv_path) == 1 then
		vim.cmd("silent! Dotenv " .. dotenv_path)
	elseif vim.fn.filereadable(config_env) == 1 then
		vim.cmd("silent! Dotenv " .. config_env)
	else
		vim.notify("No .env file found in cwd or config dir", vim.log.levels.WARN)
	end

	-- Example: map env vars to global DB connections
	vim.g.dbs = vim.g.dbs or {}
	if vim.env.DB_MSSQL_LOCAL then
		vim.g.dbs["mssql-local"] = vim.env.DB_MSSQL_LOCAL
	end

	-- Global helper to execute an arbitrary query against a named db
	_G.DadbodExecute = function(query, db_key)
		if not vim.g.dbs or not vim.g.dbs[db_key] or vim.g.dbs[db_key] == "" then
			local available = vim.g.dbs and table.concat(vim.tbl_keys(vim.g.dbs), ", ") or "none"
			vim.notify(
				string.format(
					"Database '%s' not found or empty URL.\nAvailable: %s\nCheck .env and reload with :Dotenv",
					db_key,
					available
				),
				vim.log.levels.ERROR
			)
			return
		end

		local db_url = vim.g.dbs[db_key]
		vim.cmd("botright 15split")
		local result_buf = vim.api.nvim_create_buf(false, true)
		vim.api.nvim_win_set_buf(0, result_buf)

		vim.bo[result_buf].filetype = "dbout"
		vim.bo[result_buf].buftype = "nofile"
		vim.bo[result_buf].bufhidden = "wipe"

		vim.api.nvim_buf_set_lines(result_buf, 0, -1, false, vim.split(query, "\n"))
		vim.fn.execute("%DB " .. vim.fn.fnameescape(db_url))
		vim.notify("Query executed on " .. db_key, vim.log.levels.INFO)
	end

	-- Completion integration
	vim.api.nvim_create_autocmd("FileType", {
		pattern = { "sql", "mysql", "plsql", "sqlite", "postgresql", "psql" },
		callback = function()
			local ok_cmp, cmp = pcall(require, "cmp")
			if ok_cmp then
				local cfg = cmp.get_config()
				local new_sources = vim.tbl_deep_extend("force", cfg.sources or {}, {
					{ name = "vim-dadbod-completion" },
				})
				cmp.setup.buffer({ sources = new_sources })
			else
				vim.bo.omnifunc = "vim_dadbod_completion#omni"
			end
		end,
	})
end

return M
