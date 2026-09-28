local ok, lint = pcall(require, "lint")
if not ok then
  return
end

lint.linters_by_ft = {
  go = { "golangcilint" },
  javascript = { "eslint_d" },
  javascriptreact = { "eslint_d" },
  typescript = { "eslint_d" },
  typescriptreact = { "eslint_d" },
  vue = { "eslint_d" },
}

-- nvim-lint resolves `./node_modules/.bin/eslint_d` against the editor cwd only,
-- so monorepos and buffers outside the cwd fall back to a global binary.
-- Resolve the project root from the buffer instead.
local eslint_config_files = {
  "eslint.config.js",
  "eslint.config.mjs",
  "eslint.config.cjs",
  "eslint.config.ts",
  "eslint.config.mts",
  "eslint.config.cts",
  ".eslintrc.js",
  ".eslintrc.cjs",
  ".eslintrc.yaml",
  ".eslintrc.yml",
  ".eslintrc.json",
  ".eslintrc",
  "package.json",
}

local function eslint_cwd(bufnr)
  if vim.bo[bufnr].buftype ~= "" or vim.api.nvim_buf_get_name(bufnr) == "" then
    return nil
  end

  local with_binary = vim.fs.root(bufnr, function(name, path)
    if name ~= "node_modules" then
      return false
    end
    return vim.fn.executable(vim.fs.joinpath(path, "node_modules", ".bin", "eslint_d")) == 1
  end)

  return with_binary or vim.fs.root(bufnr, eslint_config_files)
end

local function lint_buffer(bufnr)
  if bufnr ~= vim.api.nvim_get_current_buf() then
    return
  end

  local linters = lint.linters_by_ft[vim.bo[bufnr].filetype]
  if not linters then
    return
  end

  local others = {}
  for _, name in ipairs(linters) do
    if name == "eslint_d" then
      lint.try_lint(name, { cwd = eslint_cwd(bufnr) })
    else
      table.insert(others, name)
    end
  end

  if #others > 0 then
    lint.try_lint(others)
  end
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = vim.api.nvim_create_augroup("dotfiles-lint", { clear = true }),
  callback = function(args)
    lint_buffer(args.buf)
  end,
})
