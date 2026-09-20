local ok, tokyonight = pcall(require, "tokyonight")
if not ok then
  return
end

tokyonight.setup({
  style = "moon",
  transparent = false,
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
  },
})

-- tokyonight's default CursorLine (#2f334d) is too close to the normal
-- background (#222436) in the "moon" style, making the current line hard to
-- spot. Re-apply a more visible shade whenever the colorscheme (re)loads.
--
-- Cursor is forced white; options.lua's `guicursor` gives Normal/Visual a
-- block and Insert a bar, both in this same color.
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "tokyonight*",
  callback = function()
    vim.api.nvim_set_hl(0, "CursorLine", { bg = "#3b4261" })
    vim.api.nvim_set_hl(0, "Cursor", { bg = "#ffffff" })
  end,
})

vim.cmd.colorscheme("tokyonight")
