let g:gruvbox_contrast_dark = 'medium'
set background=dark
try
  colorscheme gruvbox
catch /^Vim\%((\a\+)\)\=:E185/
  echohl WarningMsg
  echom 'vpm: gruvbox is not installed; run `vpmctl install`'
  echohl None
endtry

let g:airline_theme = 'gruvbox'
let g:airline_powerline_fonts = 1
let g:airline#extensions#tabline#enabled = 1

nnoremap <silent> <leader>e :VpmTreeToggle<CR>
nnoremap <silent> <leader>ef :VpmTreeFind<CR>
nnoremap <silent> <leader>h :ShowFileHistoryPopup<CR>

let g:ctrlp_map = '<leader>ff'
let g:ctrlp_cmd = 'CtrlP'
let g:ctrlp_working_path_mode = 'ra'
let g:ctrlp_custom_ignore = {
      \ 'dir': '\v[\/](\.git|node_modules|target|dist)$',
      \ 'file': '\v\.(o|so|dll|class)$',
      \ }
nnoremap <silent> <leader>fb :CtrlPBuffer<CR>

nnoremap <silent> <leader>gs :Git<CR>
nnoremap <silent> <leader>gb :Git blame<CR>

call git_navigator#Setup({
      \ 'max_count': 100,
      \ 'show_remote': v:true,
      \ 'confirm_navigation': v:true,
      \ 'allow_dirty': v:false,
      \ 'allow_delete': v:true,
      \ 'width': 0.9,
      \ 'height': 0.85,
      \ 'list_width': 0.42,
      \ })
nnoremap <silent> <leader>gh :GitHistory<CR>
nnoremap <silent> <leader>gH :GitHistoryFile<CR>
nnoremap <silent> <leader>gB :GitBranches<CR>

let g:gitgutter_map_keys = 0
nnoremap <silent> ]c :GitGutterNextHunk<CR>
nnoremap <silent> [c :GitGutterPrevHunk<CR>
nnoremap <silent> <leader>gp :GitGutterPreviewHunk<CR>

let g:ale_sign_error = 'E'
let g:ale_sign_warning = 'W'
let g:ale_echo_msg_format = '[%linter%] %s [%severity%]'
let g:ale_fix_on_save = 0
nnoremap <silent> <leader>an :ALENextWrap<CR>
nnoremap <silent> <leader>ap :ALEPreviousWrap<CR>
nnoremap <silent> <leader>af :ALEFix<CR>

function! s:format_vim_script() abort
  let l:view = winsaveview()
  silent keepjumps normal! gg=G
  call winrestview(l:view)
endfunction

function! s:configure_lsp_buffer() abort
  if index(['vim', 'go', 'rust'], &filetype) < 0
    return
  endif

  setlocal complete^=o
  if exists('+autocomplete')
    setlocal autocomplete
  endif
  setlocal completeopt+=popup
  if exists('+tagfunc')
    setlocal tagfunc=lsp#TagFunc
  endif

  nnoremap <buffer> <silent> gd :LspDefinition<CR>
  nnoremap <buffer> <silent> gr :LspReferences<CR>
  if &filetype !=# 'vim'
    nnoremap <buffer> <silent> K :LspHover<CR>
  endif
  nmap <buffer> <silent> [d <Plug>(lsp-diag-prev)
  nmap <buffer> <silent> ]d <Plug>(lsp-diag-next)
  nnoremap <buffer> <silent> <leader>lr :LspRename<CR>
  if &filetype ==# 'vim'
    nnoremap <buffer> <silent> <leader>lf :call <SID>format_vim_script()<CR>
  elseif &filetype ==# 'go'
    nnoremap <buffer> <silent> <leader>lf :ALEFix<CR>
  else
    nnoremap <buffer> <silent> <leader>lf :LspFormat<CR>
  endif

  inoremap <buffer> <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <buffer> <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  inoremap <buffer> <expr> <CR> pumvisible() ? "\<C-e>" : "\<CR>"
  inoremap <buffer> <C-@> <C-x><C-o>
endfunction

augroup dotfiles_vim_lsp
  autocmd!
  autocmd User LspAttached call <SID>configure_lsp_buffer()
augroup END

if isdirectory(expand('~/.vim/pack/vpm/start/lean.vim'))
  execute 'source ' . fnameescape(g:vpm_dotfiles_root . '/vim/lean.vim')
endif
