local ok, conform = pcall(require, "conform")
if not ok then
  return
end

local supported_filetypes = {
  go = true,
  lua = true,
  typescript = true,
  typescriptreact = true,
  vue = true,
}

conform.setup({
  formatters_by_ft = {
    go = { "goimports", "gofumpt" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    vue = { "prettier" },
  },
  format_on_save = function(bufnr)
    if not supported_filetypes[vim.bo[bufnr].filetype] then
      return nil
    end

    return {
      timeout_ms = 3000,
      lsp_format = "fallback",
    }
  end,
})
