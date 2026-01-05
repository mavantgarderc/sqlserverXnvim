# SQL LSP and formatting cheats

Optional LSP layer (`sqlls`, `sqls`, `postgres_lsp`) plus format helpers.

## LSP setup

Ensure Mason has installed the servers:

```vim
:Mason
```

Look for:

- `sqlls`
- `sqls`
- `postgres_lsp`

Your `sql-lsp` plugin config calls:

```lua
require("sqlx.lsp.sql").setup(caps)
```

## Using SqlFormat

Format current buffer via LSP:

```vim
:SqlFormat
```

Map it:

```lua
vim.keymap.set("n", "<leader>qf", "<cmd>SqlFormat<cr>", { desc = "Format SQL via LSP" })
```

## Add connections to LSP

Add connection for `sqlls` (SQL Server LSP):

```vim
:SqlConnect sqlls '{"driver":"sqlserver","server":"localhost","port":1433,"database":"Ecommerce","user":"sa","password":"YourStrong!Passw0rd"}'
```

Add connection for `sqls`:

```vim
:SqlConnect sqls '{"driver":"mysql","dataSourceName":"user:pass@tcp(localhost:3306)/dbname"}'
```

Neovim will:

- Append to `settings.sql.connections` or `settings.sqls.connections`.
- Restart the server.

## Formatting shortcuts (non‑LSP)

Inside SQL buffers:

```text
<localleader>f
```

- First tries `sqlfluff fix --stdin`.
- If that fails, tries `sqlformat --reindent ...`.
- If neither is available, prints a warning.

Install:

```bash
# sqlfluff
pipx install sqlfluff

# or sqlformat (via sqlparse)
pip install sqlparse
```
