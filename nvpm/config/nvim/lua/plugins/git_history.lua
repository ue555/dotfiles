local ok, git_history = pcall(require, "git_history")
if not ok then
  return
end

git_history.setup({
  default_view = "commits",
  window = {
    width = 0.9,
    height = 0.85,
    list_width = 0.42,
    border = "rounded",
  },
  log = {
    max_count = 100,
  },
  checkout = {
    confirm = true,
    allow_dirty = false,
  },
  branch = {
    show_remote = true,
    allow_dirty = false,
    allow_delete = true,
  },
})

vim.keymap.set("n", "<leader>gh", "<cmd>GitHistory<cr>", { desc = "Git history" })
vim.keymap.set(
  "n",
  "<leader>gH",
  "<cmd>GitHistoryFile<cr>",
  { desc = "Current file Git history" }
)
vim.keymap.set("n", "<leader>gB", "<cmd>GitBranches<cr>", { desc = "Git branches" })
