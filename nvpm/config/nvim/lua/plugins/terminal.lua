local ok, nvpm_terminal = pcall(require, "nvpm_terminal")
if not ok then
  return
end

nvpm_terminal.setup({
  width = 0.8,
  height = 0.7,
  border = "rounded",
  title = " Terminal ",
})

vim.keymap.set(
  "n",
  "<leader>t",
  "<Plug>(nvpm-terminal-toggle)",
  { desc = "Toggle terminal", remap = true }
)
