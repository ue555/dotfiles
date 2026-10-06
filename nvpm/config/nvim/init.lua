vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.nvpm")
require("config.options")
require("config.keymaps")
require("config.autocmds")

require("plugins.colorscheme")
require("plugins.nvpm_tree")
require("plugins.telescope")
require("plugins.treesitter")
require("plugins.gitsigns")
require("plugins.git_history")
require("plugins.history_tree")
require("plugins.terminal")
require("plugins.which-key")
require("plugins.lualine")
require("plugins.completion")
require("plugins.formatting")
require("plugins.linting")
require("plugins.lsp")

require("plugins.eiwa")
