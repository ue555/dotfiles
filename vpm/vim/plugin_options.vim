let g:vpm_tree_width = 35
let g:vpm_tree_position = 'left'
let g:vpm_tree_show_hidden = 1
let g:vpm_tree_max_depth = -1
let g:vpm_tree_sort_by = 'name'
let g:vpm_tree_include_git = 1
let g:vpm_tree_auto_close = 1
let g:vpm_tree_ignore_patterns = ['.git', 'node_modules', 'dist', 'target']
let g:vpm_tree_bin = expand('~/.local/bin/vpm-tree')

let g:ale_linters = { 'vim': [] }
let g:lsp_diagnostics_enabled = 1
let g:asyncomplete_auto_popup = 1
let g:asyncomplete_auto_completeopt = 0
