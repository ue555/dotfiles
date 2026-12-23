-- lean.nvim reads vim.g.lean_config when its plugin files load, which happens
-- after init.lua because nvpm appends plugin paths to 'runtimepath' during startup.
vim.g.lean_config = {
  mappings = true,
}

local elan_bin = vim.fn.expand("~/.elan/bin")
if vim.fn.isdirectory(elan_bin) == 1 then
  local path = vim.env.PATH or ""
  local entries = vim.split(path, ":", { plain = true })
  if not vim.list_contains(entries, elan_bin) then
    vim.env.PATH = elan_bin .. (path == "" and "" or ":" .. path)
  end
end
