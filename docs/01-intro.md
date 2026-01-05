# Intro: SQL Server + Neovim

`sqlserverXnvim` shows how to use **Neovim** as your SQL client for **SQL Server on Linux**, with a strong focus on:

- Running SQL Server locally via `sqlserverXlinux`
- Connecting from Neovim via **vim-dadbod** + **vim-dadbod-ui**
- Using `.env` files to manage connection URLs
- Optional SQL **LSP** integration for linting and formatting

This repo is a Neovim‑centric companion to:

- https://github.com/mavantgarderc/sqlserverXlinux

It assumes:

- You are comfortable with basic Neovim use.
- SQL Server is already running on your Linux machine (or reachable remotely).
- You want a keyboard‑driven SQL workflow alongside your code (e.g. with `nvimXdotnet`).
