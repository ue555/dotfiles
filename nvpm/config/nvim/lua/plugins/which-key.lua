local ok, which_key = pcall(require, "which-key")
if not ok then
  return
end

which_key.setup({
  plugins = {
    presets = {
      -- Keep <C-w> as a plain window command; the which-key trigger delays it
      -- and makes window switching feel unresponsive.
      windows = false,
    },
  },
})
which_key.add({
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>l", group = "LSP" },
})
