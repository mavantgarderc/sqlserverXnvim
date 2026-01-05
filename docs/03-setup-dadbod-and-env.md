# Setup: Dadbod + .env for SQL Server

Connect Neovim to SQL Server using vim-dadbod and `.env` files.

---

## 1. Plugins via lazy.nvim

In `config/lua/plugins/sql-dadbod.lua`:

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

`sqlx.dadbod.setup()` will:

- Configure DBUI defaults.
- Load `.env`.
- Configure keymaps via `sqlx.keymaps.dadbod`.
- Integrate completion with `nvim-cmp` or `omnifunc`.

---

## 2. `.env` for SQL Server connections

Example `.env` for local SQL Server from `sqlserverXlinux`:

```env
DB_MSSQL_LOCAL=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=master&encrypt=true&trustServerCertificate=true
```

You can also store multiple connections:

```env
DB_MSSQL_DEV=sqlserver://sa:YourStrong!Passw0rd@dev-db:1433?database=AppDev&encrypt=true&trustServerCertificate=true
DB_MSSQL_PROD=sqlserver://appuser:AppP@ssw0rd!@prod-db:1433?database=App&encrypt=true
```

In your Neovim config, map env vars to `vim.g.dbs`:

```lua
vim.g.dbs = vim.g.dbs or {}

if vim.env.DB_MSSQL_LOCAL then
  vim.g.dbs["mssql-local"] = vim.env.DB_MSSQL_LOCAL
end

if vim.env.DB_MSSQL_DEV then
  vim.g.dbs["mssql-dev"] = vim.env.DB_MSSQL_DEV
end

if vim.env.DB_MSSQL_PROD then
  vim.g.dbs["mssql-prod"] = vim.env.DB_MSSQL_PROD
end
```

You can add that either inside `sqlx.dadbod.setup()` or a separate config file.

---

## 3. Loading `.env`

`sqlx.dadbod.setup()` does:

- Try `./.env` (project root).
- Else try `stdpath("config") .. "/.env"` (e.g. `~/.config/nvim/.env`).
- Run `:Dotenv` on whichever exists.

Check:

```vim
:echo $DB_MSSQL_LOCAL
```

---

## 4. Using Dadbod

### 4.1 Toggle the UI

```vim
:DBUI
```

Or with keymap:

```text
<leader>dt
```

### 4.2 Choose a connection

```text
<leader>dc
```

- Prompts with connections from `vim.g.dbs` (e.g. `mssql-local`, `mssql-dev`).
- Sets `vim.g.db` to the selected URL.

### 4.3 Execute queries

In a `.sql` buffer:

- Execute current line: `<leader>ss` or `<localleader>r`
- Execute selection (visual mode): `<leader>ss` or `<localleader>r`
- Execute entire buffer: `<leader>sf` or `<localleader>R`

Dadbod will open a result window (`dbout`) with the query output.

---

## 5. Example: minimal setup snippet

Example usage in your `init.lua`:

```lua
-- In addition to lazy.nvim setup importing plugins/sql-dadbod.lua
vim.g.dbs = vim.g.dbs or {}

if vim.env.DB_MSSQL_LOCAL then
  vim.g.dbs["mssql-local"] = vim.env.DB_MSSQL_LOCAL
end

-- Now in Neovim:
--   :DBUI        -> browse
--   <leader>dc   -> pick "mssql-local"
--   <leader>ss   -> run query line
```
