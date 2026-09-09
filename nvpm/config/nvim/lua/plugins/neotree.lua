vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local ok, neotree = pcall(require, "neo-tree")
if not ok then
  return
end

neotree.setup({
  close_if_last_window = true,
  popup_border_style = "rounded",
  enable_git_status = true,
  enable_diagnostics = true,
  filesystem = {
    bind_to_cwd = false,
    follow_current_file = {
      enabled = true,
      leave_dirs_open = false,
    },
    use_libuv_file_watcher = true,
    filtered_items = {
      visible = false,
      hide_dotfiles = false,
      hide_gitignored = true,
      never_show = { ".DS_Store" },
    },
  },
  window = {
    position = "left",
    width = 34,
    mappings = {
      ["H"] = "toggle_hidden",
      ["<C-s>"] = "open_split",
      ["<C-v>"] = "open_vsplit",
      ["<C-t>"] = "open_tabnew",
    },
  },
})

vim.keymap.set(
  "n",
  "<leader>e",
  "<cmd>Neotree toggle reveal<cr>",
  { desc = "Toggle file explorer" }
)
