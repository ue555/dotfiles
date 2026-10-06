-- eiwa.nvim: English-to-Japanese translation UI.
-- OS-specific settings live in lua/plugins/eiwa/{windows,mac,linux}.lua.
local ok, eiwa = pcall(require, "eiwa")
if not ok then
  vim.notify("eiwa.nvim was not found in the nvpm runtimepath", vim.log.levels.WARN)
  return
end

local platform
if vim.fn.has("win32") == 1 then
  platform = "windows"
elseif vim.fn.has("mac") == 1 then
  platform = "mac"
else
  platform = "linux"
end

eiwa.setup(require("plugins.eiwa." .. platform))
