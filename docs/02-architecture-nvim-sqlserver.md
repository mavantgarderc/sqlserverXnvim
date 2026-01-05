# Architecture: Neovim + SQL Server

How the pieces fit together for SQL Server workflows in Neovim.

---

## 1. Core components

- **SQL Server**:
  - Installed and managed via `sqlserverXlinux`.
  - Typically listening on `localhost:1433` (or over SSH tunnels / Docker).

- **vim-dadbod**:
  - Executes queries (`:DB`) in the current buffer/selection.
  - Handles DB URLs like `sqlserver://...`.

- **vim-dadbod-ui**:
  - Sidebar UI for browsing connections, databases, tables.
  - Runs helper queries and shows history.

- **vim-dadbod-completion**:
  - Completion source for `nvim-cmp` or `omnifunc` in SQL buffers.

- **vim-dotenv**:
  - Loads `.env` files to set environment variables.
  - Used to populate connection URLs (e.g. `DB_MSSQL_LOCAL`).

- **Optional SQL LSPs**:
  - `sqlls` – SQL Server / T‑SQL language server.
  - `sqls` – generic SQL language server.
  - `postgres_lsp` – Postgres language server.

---

## 2. Configuration flow

1. `.env` is loaded by `vim-dotenv` in `sqlx.dadbod.setup()`:
   - Looks for:
     - `./.env` (project)
     - `~/.config/nvim/.env` (or `stdpath("config")/.env`)

2. `vim.g.dbs` holds named connections:

   ```lua
   vim.g.dbs = {
     ["mssql-local"] = vim.env.DB_MSSQL_LOCAL,
   }
   ```

3. Dadbod uses `vim.b.db` or `vim.g.db` as the current connection when executing.

4. Keymaps call `with_db(function(db) ... end)` to:
   - Pick current DB, or
   - Prompt you to choose from `vim.g.dbs`.

5. SQL LSPs (`sqlls`, `sqls`) can be configured to know about connections too via:

   ```vim
   :SqlConnect sqlls '{"driver":"sqlserver", ...}'
   ```

---

## 3. Local vs remote

- **Local SQL Server**:
  - Installed on the same Linux box as Neovim.
  - Connection string: `sqlserver://sa:...@localhost:1433?...`

- **Remote SQL Server via SSH tunnel**:
  - Tunnel `localhost:1433` to remote via:

    ```bash
    ssh -L 1433:localhost:1433 user@remote-host
    ```

  - Use same `sqlserver://...@localhost:1433` URL in `.env`.

- **Docker‑hosted SQL Server**:
  - `docker run -p 1433:1433 ...`
  - Use `localhost:1433` similarly.

Neovim / Dadbod doesn’t care where the server actually lives, as long as the URL works.

---

## 4. LSP vs Dadbod

- **Dadbod**:
  - Executes queries and shows results.
  - Handles multiple DBs, UI, introspection.

- **LSP (`sqlls`, `sqls`)**:
  - Syntax checking / linting.
  - Formatting (`SqlFormat`).
  - Some limited “go to definition” / schemas, depending on server config.

You can use:

- Dadbod for “run this SQL now”.
- LSP for “keep my SQL code clean and consistent”.
