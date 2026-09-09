local ok, history_tree = pcall(require, "history-tree")
if not ok then
  return
end

history_tree.setup({
  max_entries = 20,
  width = 0.7,
  height = 0.5,
  border = "rounded",
})

vim.keymap.set(
  "n",
  "<leader>h",
  "<cmd>ShowFileHistoryPopup<cr>",
  { desc = "File history" }
)
