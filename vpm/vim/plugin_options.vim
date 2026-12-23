let g:vpm_tree_width = 35
let g:vpm_tree_position = 'left'
let g:vpm_tree_show_hidden = 1
let g:vpm_tree_max_depth = -1
let g:vpm_tree_sort_by = 'name'
let g:vpm_tree_include_git = 1
let g:vpm_tree_auto_close = 0
let g:vpm_tree_ignore_patterns = ['.git', 'node_modules', 'dist', 'target']
let g:vpm_tree_bin = expand('~/.local/bin/vpm-tree')

let g:ale_linters = {
      \ 'vim': [],
      \ 'go': ['golangci-lint'],
      \ 'rust': ['cargo'],
      \ 'lean': [],
      \ }

" lean.vim reads g:lean_config when the plugin loads, before packloadall finishes.
let g:lean_config = {
      \ 'mappings': v:true,
      \ 'completion': { 'autotrigger': v:true },
      \ }
let g:ale_fixers = { 'go': ['goimports', 'gofumpt'] }
let g:ale_rust_cargo_use_clippy = 1

let g:lsp_server_list = [
      \ #{filetypes: ['vim'], name: 'vim9ls', cmd: function('vim9ls#Command')},
      \ ]
if executable('gopls')
  call add(g:lsp_server_list, #{
        \ filetypes: ['go'],
        \ name: 'gopls',
        \ cmd: ['gopls'],
        \ rootPatterns: ['go.work', 'go.mod', '.git'],
        \ })
endif
if executable('rust-analyzer')
  call add(g:lsp_server_list, #{
        \ filetypes: ['rust'],
        \ name: 'rust-analyzer',
        \ cmd: ['rust-analyzer'],
        \ rootPatterns: ['Cargo.toml', '.git'],
        \ initializationOptions: { 'checkOnSave': v:false },
        \ })
endif
