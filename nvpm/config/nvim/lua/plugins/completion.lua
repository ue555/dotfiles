local cmp_ok, cmp = pcall(require, "cmp")
local luasnip_ok, luasnip = pcall(require, "luasnip")
if not cmp_ok or not luasnip_ok then
  return
end

pcall(function()
  require("luasnip.loaders.from_vscode").lazy_load()
end)

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  -- Sources like `buffer` don't set a real LSP kind, so nvim-cmp falls back
  -- to the generic "Text" label next to every candidate. Hide just that
  -- fallback label; real kinds (Function, Variable, Snippet, ...) still show.
  formatting = {
    format = function(_, vim_item)
      if vim_item.kind == "Text" then
        vim_item.kind = ""
      end
      return vim_item
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  }),
  -- `buffer` is in the same group as the rest, not a lower-priority fallback
  -- group. cmp's group cascading stops at the first group that returns any
  -- entries at all (see cmp/view.lua), so as a separate group `buffer` was
  -- being hidden completely any time nvim_lsp/luasnip/path returned even one
  -- unrelated item -- e.g. every time inside a `class="..."` attribute.
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "path" },
    { name = "buffer" },
  }),
})

-- Bootstrap Vue component and prop completion, only useful in SFCs.
if pcall(require, "cmp_bootstrap_vue") then
  cmp.setup.filetype("vue", {
    -- Same single-group reasoning as the global config above.
    sources = cmp.config.sources({
      { name = "nvim_lsp" },
      { name = "bootstrap-vue" },
      { name = "luasnip" },
      { name = "path" },
      { name = "buffer" },
    }),
  })
end
