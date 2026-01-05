# Dadbod basics (SQL Server + Neovim)

## Core commands

- Toggle DB UI:

  ```vim
  :DBUI
  ```

or keymap:

```text
<leader>dt
```

- Quick connect:

  ```text
  <leader>dc
  ```

- Add connection (DBUI):

  ```text
  <leader>da
  ```

## Running queries in `.sql` buffers

Within a SQL buffer:

- Execute current line:

  ```text
  <leader>ss
  ```

- Execute visual selection:

  ```text
  v... <leader>ss
  ```

- Execute entire buffer:

  ```text
  <leader>sf
  ```

- Save & execute entire buffer:

  ```text
  <leader>sx
  ```

`sqlx.keymaps.dadbod` wires these to `with_db()` and `:DB`.

## Localleader bindings (per SQL file)

- Run current line:

  ```text
  <localleader>r
  ```

- Run selection (visual):

  ```text
  v... <localleader>r
  ```

- Run entire buffer:

  ```text
  <localleader>R
  ```

- Format SQL:

  ```text
  <localleader>f
  ```

- Explain current query (SQLite‑oriented):

  ```text
  <localleader>e
  ```

## Testing connections

- Test simple query (`SELECT 1 AS test;`) on current DB:

  ```text
  <leader>dT
  ```

## Result buffers

- Dadbod typically opens results in a split as `dbout` filetype.
- Use normal motion/visual commands to inspect result sets.
