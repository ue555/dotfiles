set nocompatible
set encoding=utf-8
set fileencoding=utf-8

set number
set relativenumber
set cursorline
set signcolumn=yes
set hidden

set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2
set smartindent

set ignorecase
set smartcase
set incsearch
set hlsearch
set scrolloff=8
set sidescrolloff=8
set splitbelow
set splitright
set nowrap

set undofile
set noswapfile
set updatetime=250
set timeoutlen=400
set completeopt=menu,menuone,noselect,popup

if has('termguicolors')
  set termguicolors
endif

" Windows console only: don't switch screen buffers on external commands,
" otherwise the old cmd prompt shows through (e.g. gitgutter's system()).
" Linux/Mac terminals and gVim are unaffected.
if has('win32') && !has('gui_running') && exists('+restorescreen')
  set norestorescreen
endif

if isdirectory(expand('~/.elan/bin')) && stridx($PATH, expand('~/.elan/bin')) < 0
  let $PATH = expand('~/.elan/bin') . ':' . $PATH
endif

if has('clipboard')
  " unnamedplus is only for X11/Wayland; on Windows/Mac it makes yank and
  " paste use different registers, so fall back to unnamed there.
  if has('unnamedplus')
    set clipboard=unnamedplus
  else
    set clipboard=unnamed
  endif
endif
