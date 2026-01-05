# SQL Server URLs and `.env` setup

How to write SQL Server URLs for vim-dadbod and feed them via `.env`.

## Basic SQL Server URL format

For **vim-dadbod**, SQL Server URLs look like:

```text
sqlserver://user:password@host:port?database=DbName&encrypt=true&trustServerCertificate=true
```

Examples:

- Local SQL Server (dev):

  ```env
  DB_MSSQL_LOCAL=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=master&encrypt=true&trustServerCertificate=true
  ```

- Specific app DB:

  ```env
  DB_MSSQL_APP=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=Ecommerce&encrypt=true&trustServerCertificate=true
  ```

## Enabling TLS

- `encrypt=true` → use TLS.
- `trustServerCertificate=true` → trust self‑signed cert (OK for dev/local).

For production:

- Prefer `trustServerCertificate=false` plus a proper certificate (see `sqlserverXlinux` TLS docs).

## Multiple environments

Example `.env`:

```env
DB_MSSQL_LOCAL=sqlserver://sa:LocalPass@localhost:1433?database=Ecommerce&encrypt=true&trustServerCertificate=true
DB_MSSQL_DEV=sqlserver://sa:DevP@ss@dev-db:1433?database=EcommerceDev&encrypt=true&trustServerCertificate=true
DB_MSSQL_PROD=sqlserver://appuser:StrongProdPass@prod-db:1433?database=Ecommerce&encrypt=true
```

Then in Neovim:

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

Pick connection:

```text
<leader>dc
```

## SSH tunnels

For remote SQL Server behind SSH:

```bash
ssh -L 1433:localhost:1433 user@remote-host
```

Then in `.env`:

```env
DB_MSSQL_REMOTE=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=Ecommerce&encrypt=true&trustServerCertificate=true
```

Dadbod still connects to `localhost:1433`; the tunnel forwards to `remote-host`.

## Docker containers

If you run:

```bash
docker run -e "ACCEPT_EULA=Y" \
  -e "MSSQL_SA_PASSWORD=YourStrong!Passw0rd" \
  -p 1433:1433 \
  --name sql2022 \
  -d mcr.microsoft.com/mssql/server:2022-latest
```

The URL is the same as local dev:

```env
DB_MSSQL_DOCKER=sqlserver://sa:YourStrong!Passw0rd@localhost:1433?database=master&encrypt=true&trustServerCertificate=true
```
