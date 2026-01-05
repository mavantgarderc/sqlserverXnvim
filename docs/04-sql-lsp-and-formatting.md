# SQL LSP and formatting

Optional layer for linting and formatting SQL in Neovim.

---

## 1. LSPs used

`sqlx.lsp.sql` configures:

- `postgres_lsp` – Postgres SQL + PL/pgSQL.
- `sqlls` – SQL Server / T‑SQL language server.
- `sqls` – generic SQL server.

Each is optional and will only be set up if:

- The server exists in `nvim-lspconfig`, and
- The binary is installed (e.g. via Mason).

---

## 2. Plugin setup (lazy.nvim)

`config/lua/plugins/sql-lsp.lua`:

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

---

## 3. Formatting with LSP

`sqlx.lsp.sql` defines:

```vim
:SqlFormat
```

which runs:

```lua
vim.lsp.buf.format({
  async = true,
  filter = function(client)
    return client.name == "sqlls" or client.name == "sqls" or client.name == "postgres_lsp"
  end,
})
```

Usage:

```vim
:SqlFormat
```

You can map it, for example:

```lua
vim.keymap.set("n", "<leader>qf", "<cmd>SqlFormat<cr>", { desc = "Format SQL via LSP" })
```

---

## 4. Adding LSP connections at runtime

`sqlx.lsp.sql` also defines:

```vim
:SqlConnect <sqls|sqlls> <connection_json>
```

Example for `sqlls` with SQL Server:

```vim
:SqlConnect sqlls '{"driver":"sqlserver","server":"localhost","port":1433,"database":"master","user":"sa","password":"YourStrong!Passw0rd"}'
```

What this does:

- Decodes the JSON.
- Appends the entry to:
  - `client.config.settings.sql.connections` for `sqlls`, or
  - `client.config.settings.sqls.connections` for `sqls`.

- Restarts the corresponding LSP via:

  ```vim
  :LspRestart sqlls
  ```

Note: Dadbod still handles executing queries; LSP connections are mostly for:

- Better schema awareness.
- Linting against specific dialect/DB.

---

## 5. Combine with `sqlfluff` / `sqlformat`

Inside your Dadbod keymaps:

- `<localleader>f` tries `sqlfluff fix --stdin` first, then `sqlformat` as a fallback.

Recommended:

- For T‑SQL, you may rely more on `sqlls` or external formatters.
- For other dialects, configure `sqlfluff` with the correct dialect in `.sqlfluff`:

  ```ini
  [sqlfluff]
  dialect = tsql
  ```

Then format:

```vim
<localleader>f
```

---

## 6. When to use LSP vs Dadbod

- Use **LSP** when:
  - You’re writing long‑lived `.sql` files in a repo.
  - You want diagnostics / formatting inline.

- Use **Dadbod** when:
  - You want to quickly run ad‑hoc queries.
  - You’re browsing schemas, tables, and history.

```

```
