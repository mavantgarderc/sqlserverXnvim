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
	{ import = "plugins" }, -- loads config/lua/plugins/*.lua
})
