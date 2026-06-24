-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("n", "1", "0")
vim.keymap.set("v", "1", "0")
vim.keymap.set("n", "0", "$")
vim.keymap.set("v", "0", "$")
vim.keymap.set("n", "bd", "::bd<cr>")
