# Troubleshooting (sqlserverXnvim)

## No connections found

Symptoms:

- `<leader>dc` says “No database connections configured”.
- DBUI is empty.

Check:

1. `.env` loaded?

   ```vim
   :echo $DB_MSSQL_LOCAL
   ```

If empty:

- Put `.env` in:
  - Project root, or
  - `~/.config/nvim/.env`
- Run `:Dotenv` manually.

2. `vim.g.dbs` populated?

   ```vim
   :lua print(vim.inspect(vim.g.dbs))
   ```

   If `nil` or `{}`, map env vars to `vim.g.dbs` as in cheats `02-sqlserver-urls-and-env.md`.

## Queries do nothing

Symptoms:

- Press `<leader>ss` and see no results.

Checks:

1. Is there a current DB?

   ```vim
   :echo b:db
   :echo g:db
   ```

   If both are empty:

   ```text
   <leader>dc
   ```

   Pick a DB from the list.

2. Is Dadbod installed and loaded?

   ```vim
   :scriptnames | grep dadbod
   ```

   or:

   ```vim
   :DBUI
   ```

   If command not found, check your plugin manager setup.

## TLS / certificate errors

Symptoms:

- Dadbod / driver complains about SSL or certificates.

Try:

- Ensure URL has:

  ```text
  encrypt=true&trustServerCertificate=true
  ```

  in dev/local scenarios.

For production:

- Configure a proper certificate in SQL Server (see `sqlserverXlinux` TLS docs).
- Use `encrypt=true&trustServerCertificate=false`.

## LSP not attaching

Symptoms:

- `:SqlFormat` doesn’t work.
- `:LspInfo` shows no SQL client attached.

Checks:

1. Mason:

   ```vim
   :Mason
   ```

   Ensure `sqlls` (for SQL Server) is installed.

2. `nvim-lspconfig` loaded correctly:
   - `sql-lsp.lua` must be imported by lazy.nvim.
   - Check `:scriptnames` and `:LspInfo`.

3. Filetype:
   - For `sqlls`: filetype must be `sql` or `tsql`.

## Formatting issues

- If `SqlFormat` does nothing:
  - Ensure LSP is attached and supports formatting.
  - Check `:LspInfo` and look for `sqlls` / `sqls`.

- If `<localleader>f` fails:
  - Ensure `sqlfluff` or `sqlformat` is installed and in `$PATH`.

````

---

## 4. Config: `config/init.example.lua`

```lua
-- sqlserverXnvim/config/init.example.lua
-- Minimal Neovim entrypoint using sqlserverXnvim modules.
-- Copy/merge this into your actual ~/.config/nvim/init.lua as needed.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  { import = "plugins" },
})
````

---

## 5. Config: `config/lua/sqlx/dadbod.lua`

(As given above.)

```lua
-- config/lua/sqlx/dadbod.lua
local M = {}

function M.setup()
  vim.g.db_ui_use_nerd_fonts = 1
  vim.g.db_ui_show_database_icon = 1
  vim.g.db_ui_force_echo_notifications = 1
  vim.g.db_ui_win_position = "left"
  vim.g.db_ui_winwidth = 40
  vim.g.db_ui_save_location = vim.fn.stdpath("config") .. "/db_ui"
  vim.g.db_ui_auto_execute_table_helpers = 1
  vim.g.db_ui_execute_on_save = 0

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

  local ok, keymaps = pcall(require, "sqlx.keymaps.dadbod")
  if ok and type(keymaps.setup) == "function" then
    pcall(keymaps.setup, map, with_db)
  else
    vim.notify("sqlx.keymaps.dadbod not found or failed to load", vim.log.levels.WARN)
  end

  local dotenv_path = vim.fn.getcwd() .. "/.env"
  local config_env = vim.fn.stdpath("config") .. "/.env"
  if vim.fn.filereadable(dotenv_path) == 1 then
    vim.cmd("silent! Dotenv " .. dotenv_path)
  elseif vim.fn.filereadable(config_env) == 1 then
    vim.cmd("silent! Dotenv " .. config_env)
  else
    vim.notify("No .env file found in cwd or config dir", vim.log.levels.WARN)
  end

  -- Example: map env vars to g:dbs (you can customize this)
  vim.g.dbs = vim.g.dbs or {}
  if vim.env.DB_MSSQL_LOCAL then
    vim.g.dbs["mssql-local"] = vim.env.DB_MSSQL_LOCAL
  end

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
```

---

## 6. Config: `config/lua/sqlx/keymaps/dadbod.lua`

(As given earlier; copy that version.)

---

## 7. Config: `config/lua/sqlx/lsp/sql.lua`

(As given earlier; copy that version.)

---

## 8. Plugin specs

### `config/lua/plugins/sql-dadbod.lua`

```lua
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
```

### `config/lua/plugins/sql-lsp.lua`

```lua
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
```
