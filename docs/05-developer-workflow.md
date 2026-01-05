# Developer workflow (SQL Server + Neovim)

Typical daily flow combining `sqlserverXlinux` + `sqlserverXnvim`.

---

## 1. Bring up SQL Server

Install & start via `sqlserverXlinux`:

```bash
sudo systemctl enable --now mssql-server
systemctl status mssql-server

sqlcmd -S localhost -U SA -C -Q "SELECT @@VERSION;"
```

---

## 2. Configure `.env` and connections

In your project directory:

```env
DB_MSSQL_LOCAL=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=Ecommerce&encrypt=true&trustServerCertificate=true
```

Neovim will:

- Load `.env` via `vim-dotenv`.
- You can map it to `vim.g.dbs["mssql-local"]`.

---

## 3. Open Neovim and connect

```bash
cd /path/to/sql-project
nvim
```

In Neovim:

- Toggle DB UI:

  ```vim
  :DBUI
  ```

- Quick connect:

  ```text
  <leader>dc
  ```

  Choose `mssql-local` from the list (if configured).

---

## 4. Write and run SQL

Open or create a `.sql` file, e.g. `queries/ecommerce.sql`:

```sql
SELECT TOP (10) Id, Email, FullName, CreatedAt
FROM Customers
ORDER BY CreatedAt DESC;
```

Run:

- Line under cursor:

  ```text
  <leader>ss
  ```

- Visual selection:

  ```text
  v...  <leader>ss
  ```

- Entire buffer:

  ```text
  <leader>sf
  ```

Dadbod opens a result window with the rows.

---

## 5. Format and lint SQL

If you have LSPs and/or SQL formatters configured:

- LSP formatting:

  ```vim
  :SqlFormat
  ```

- Local formatter (`sqlfluff`/`sqlformat`):

  ```text
  <localleader>f
  ```

---

## 6. Remote / Docker instances

### 6.1 Remote via SSH

Assume remote SQL Server on `remote-host`:

```bash
ssh -L 1433:localhost:1433 user@remote-host
```

Then in `.env`:

```env
DB_MSSQL_REMOTE=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=Ecommerce&encrypt=true&trustServerCertificate=true
```

Now:

- `mssql-remote` can be another entry in `vim.g.dbs`.
- Use `<leader>dc` to switch between `mssql-local` and `mssql-remote`.

### 6.2 Docker

If you run:

```bash
docker run -e "ACCEPT_EULA=Y" \
  -e "MSSQL_SA_PASSWORD=YourStrong!Passw0rd" \
  -p 1433:1433 \
  --name sql2022 \
  -d mcr.microsoft.com/mssql/server:2022-latest
```

You can use the same URL:

```env
DB_MSSQL_DOCKER=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=master&encrypt=true&trustServerCertificate=true
```

---

## 7. Integrate with application workflows

Common patterns:

- From `.NET` code (see `nvimXdotnet`) and from `.sql` files (this repo) you share:
  - Same connection strings (e.g., via `.env` and your app’s config).
- Use SQL files in source control:
  - `sql/001-schema.sql`
  - `sql/010-views.sql`
  - `sql/020-reports.sql`
- Run them from Neovim via Dadbod while iterating on them.

---

## 8. Summary

- `sqlserverXlinux` → database engine and tools.
- `sqlserverXnvim` → Neovim as your SQL client:
  - Dadbod + UI for queries.
  - LSP and formatters for code quality.
- `.env` → glue between environments (local, Docker, remote via SSH).
