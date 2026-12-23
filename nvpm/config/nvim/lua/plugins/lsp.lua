local mason_ok, mason = pcall(require, "mason")
local mason_lsp_ok, mason_lspconfig = pcall(require, "mason-lspconfig")
if not mason_ok or not mason_lsp_ok then
  return
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
local cmp_lsp_ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_lsp_ok then
  capabilities = cmp_lsp.default_capabilities(capabilities)
end

vim.lsp.config("*", {
  capabilities = capabilities,
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file("", true),
      },
    },
  },
})

local vue = require("config.vue")
local ts_ls_root_dir = vim.lsp.config.ts_ls.root_dir

vim.lsp.config("vue_ls", {
  cmd = function(dispatchers, config)
    local cmd = vue.language_server_cmd(config and config.root_dir)
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,
  before_init = function(params, config)
    vue.configure_server(params, config.root_dir)
  end,
})

vim.lsp.config("ts_ls", {
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
    "vue",
  },
  root_dir = function(bufnr, on_dir)
    if vue.skip_tsserver(bufnr) then
      return
    end
    ts_ls_root_dir(bufnr, on_dir)
  end,
  before_init = function(params, config)
    vue.attach_typescript_plugin(params, config.root_dir)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "vue",
  group = vim.api.nvim_create_augroup("dotfiles-vue", { clear = true }),
  callback = function(args)
    vue.check_typescript(args.buf)
  end,
})

mason.setup({})
local servers = {
  "bashls",
  "gopls",
  "lua_ls",
  "pyright",
  "rust_analyzer",
  "ts_ls",
  "vue_ls",
}

mason_lspconfig.setup({
  ensure_installed = vim.env.NVPM_SETUP == "1" and {} or servers,
  automatic_enable = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("dotfiles-lsp", { clear = true }),
  callback = function(args)
    local function map(lhs, rhs, description)
      vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = description })
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gr", vim.lsp.buf.references, "Find references")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    if vim.bo[args.buf].filetype == "lean" then
      map("K", "<Cmd>LeanHover<CR>", "Lean hover")
    else
      map("K", vim.lsp.buf.hover, "Hover documentation")
    end
    map("[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, "Previous diagnostic")
    map("]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, "Next diagnostic")
    map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>la", vim.lsp.buf.code_action, "Code action")
    map("<leader>lf", function()
      local conform_ok, conform = pcall(require, "conform")
      if conform_ok then
        conform.format({ bufnr = args.buf, async = true, lsp_format = "fallback" })
      else
        vim.lsp.buf.format({ bufnr = args.buf, async = true })
      end
    end, "Format buffer")
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  float = { border = "rounded", source = true },
  signs = true,
  underline = true,
  virtual_text = true,
})
