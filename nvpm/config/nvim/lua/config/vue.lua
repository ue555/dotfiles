-- Vue SFC (.vue) support helpers.
--
-- Three setups are selected automatically from what the project provides:
--
--   * Vue 3          : the Mason managed `@vue/language-server` v3 in "hybrid mode",
--                      where `vue_ls` owns template/style and `ts_ls` owns TypeScript
--                      through the `@vue/typescript-plugin` tsserver plugin.
--   * Vue 2          : a project pinned `@vue/language-server@~3.0.0` (the last line
--                      supporting `vueCompilerOptions.target: 2`), also hybrid mode.
--                      Needs TypeScript 5.0+ in the project.
--   * Vue 2 + old TS : a project pinned `@vue/language-server@2.2.12` run in full mode
--                      (`vue.hybridMode = false`). It type checks `.vue` itself with a
--                      modern TypeScript, so projects on TypeScript 3.x/4.x keep working.
--                      `ts_ls` stays away from `.vue` buffers in this setup.

local M = {}

local uv = vim.uv or vim.loop

local function is_dir(path)
  if not path then
    return false
  end
  local stat = uv.fs_stat(path)
  return stat ~= nil and stat.type == "directory"
end

local function is_executable(path)
  return path ~= nil and vim.fn.executable(path) == 1
end

local function mason_package_dir()
  return vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "vue-language-server")
end

--- @param dir string npm package directory
--- @return string|nil version
local function package_version(dir)
  local package_json = vim.fs.joinpath(dir, "package.json")
  if vim.fn.filereadable(package_json) ~= 1 then
    return nil
  end

  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(package_json), "\n"))
  if not ok or type(decoded) ~= "table" or type(decoded.version) ~= "string" then
    return nil
  end

  return decoded.version
end

--- @param dir string npm package directory
--- @return number|nil major version
local function package_major(dir)
  local version = package_version(dir)
  return version and tonumber(version:match("^(%d+)")) or nil
end

--- @param root_dir string|nil
--- @return string|nil directory of a project pinned Vue language server
local function project_server_dir(root_dir)
  if not root_dir then
    return nil
  end
  local dir = vim.fs.joinpath(root_dir, "node_modules", "@vue", "language-server")
  return is_dir(dir) and dir or nil
end

--- Whether the project pins a v2 server, which is driven in full mode.
--- @param root_dir string|nil
--- @return boolean
function M.is_full_mode(root_dir)
  local dir = project_server_dir(root_dir)
  return dir ~= nil and package_major(dir) == 2
end

--- TypeScript `lib` directory to hand to the Vue language server.
---
--- The server needs TypeScript 5.0+ for itself; `ts.server.protocol` is types-only
--- before that and the v3 server crashes on startup. Type checking of the project
--- keeps using the project TypeScript through tsserver, so this stays transparent.
--- @param root_dir string|nil
--- @param always boolean|nil return a path even when the project TypeScript is usable
--- @return string|nil
function M.tsdk(root_dir, always)
  if root_dir then
    local project = vim.fs.joinpath(root_dir, "node_modules", "typescript")
    local major = package_major(project)
    if major and major >= 5 then
      return always and vim.fs.joinpath(project, "lib") or nil
    end
    if major == nil and not always then
      return nil
    end
  end

  local bundled = vim.fs.joinpath(mason_package_dir(), "node_modules", "typescript", "lib")
  if vim.fn.filereadable(vim.fs.joinpath(bundled, "typescript.js")) == 1 then
    return bundled
  end

  return nil
end

--- Command used to start the Vue language server for the given project root.
--- @param root_dir string|nil
--- @return string[]
function M.language_server_cmd(root_dir)
  local cmd

  if root_dir then
    local local_bin = vim.fs.joinpath(root_dir, "node_modules", ".bin", "vue-language-server")
    if is_executable(local_bin) then
      cmd = { local_bin, "--stdio" }
    end
  end

  if not cmd then
    local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "vue-language-server")
    cmd = { is_executable(mason_bin) and mason_bin or "vue-language-server", "--stdio" }
  end

  -- The v2 server takes its TypeScript from the initialization options instead.
  if not M.is_full_mode(root_dir) then
    local tsdk = M.tsdk(root_dir)
    if tsdk then
      table.insert(cmd, "--tsdk=" .. tsdk)
    end
  end

  return cmd
end

--- Adds the initialization options the v2 server needs for full mode.
--- @param params lsp.InitializeParams
--- @param root_dir string|nil
function M.configure_server(params, root_dir)
  if not M.is_full_mode(root_dir) then
    return
  end

  params.initializationOptions = vim.tbl_deep_extend("force", params.initializationOptions or {}, {
    typescript = { tsdk = M.tsdk(root_dir, true) },
    vue = { hybridMode = false },
  })
end

--- Directory that both `@vue/language-server` and `@vue/typescript-plugin` resolve from.
--- @param root_dir string|nil
--- @return string|nil
function M.typescript_plugin_location(root_dir)
  if M.is_full_mode(root_dir) then
    return nil
  end

  local candidates = {}

  if root_dir then
    table.insert(candidates, vim.fs.joinpath(root_dir, "node_modules"))
  end
  table.insert(candidates, vim.fs.joinpath(mason_package_dir(), "node_modules"))

  for _, node_modules in ipairs(candidates) do
    local server = vim.fs.joinpath(node_modules, "@vue", "language-server")
    local plugin = vim.fs.joinpath(node_modules, "@vue", "typescript-plugin")
    if is_dir(server) and is_dir(plugin) then
      return server
    end
  end

  return nil
end

--- Adds `@vue/typescript-plugin` to the tsserver initialization options.
--- @param params lsp.InitializeParams
--- @param root_dir string|nil
function M.attach_typescript_plugin(params, root_dir)
  local location = M.typescript_plugin_location(root_dir)
  if not location then
    return
  end

  local options = params.initializationOptions or {}
  local plugins = options.plugins or {}

  for _, plugin in ipairs(plugins) do
    if plugin.name == "@vue/typescript-plugin" then
      return
    end
  end

  table.insert(plugins, {
    name = "@vue/typescript-plugin",
    location = location,
    languages = { "vue" },
    configNamespace = "typescript",
  })

  options.plugins = plugins
  params.initializationOptions = options
end

--- Whether `ts_ls` should stay away from this buffer.
--- In full mode the Vue server handles `.vue` on its own.
--- @param bufnr integer
--- @return boolean
function M.skip_tsserver(bufnr)
  if vim.bo[bufnr].filetype ~= "vue" then
    return false
  end
  return M.is_full_mode(vim.fs.root(bufnr, { "package.json" }))
end

local warned = {}

--- Warns once per project when the TypeScript version is too old for `.vue` type support.
--- @param bufnr integer
function M.check_typescript(bufnr)
  local root = vim.fs.root(bufnr, { "package.json" })
  if not root or warned[root] or M.is_full_mode(root) then
    return
  end
  warned[root] = true

  local version = package_version(vim.fs.joinpath(root, "node_modules", "typescript"))
  if not version then
    return
  end

  local major, minor = version:match("^(%d+)%.(%d+)")
  major, minor = tonumber(major), tonumber(minor)
  if not major then
    return
  end

  -- A project-local server means the pinned Vue 2 setup, which needs TypeScript 5.0+.
  local pinned = project_server_dir(root) ~= nil
  if major >= 5 or (not pinned and major == 4 and minor >= 9) then
    return
  end

  vim.notify(
    ("Vue: TypeScript %s is too old for `.vue` type support (%s+ required). "):format(
      version,
      pinned and "5.0" or "4.9"
    ) .. "Pin `@vue/language-server@2.2.12` in the project to keep it working.",
    vim.log.levels.WARN
  )
end

return M
