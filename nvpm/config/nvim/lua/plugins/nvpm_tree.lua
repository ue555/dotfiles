vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local ok, nvpm_tree = pcall(require, "nvpm-tree")
if not ok then
  return
end

nvpm_tree.setup({
  width = 34,
  position = "left",
  show_hidden = true,
  ignore_patterns = { ".git", "node_modules", ".DS_Store" },
  include_git = true,
  auto_close = false,
})

vim.keymap.set(
  "n",
  "<leader>e",
  "<cmd>NvpmTreeToggle<cr>",
  { desc = "Toggle file explorer" }
)

vim.keymap.set(
  "n",
  "<leader>ef",
  "<cmd>NvpmTreeFind<cr>",
  { desc = "Find current file in explorer" }
)
