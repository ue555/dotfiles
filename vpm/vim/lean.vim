vim9script

# lean.vim owns the Lean language server. This file adds the shared editor
# keymaps and a format command that uses the server's textDocument/formatting
# request when the installed Lean toolchain provides it.

if !exists('g:loaded_lean_vim9') || exists('g:lean_vim9_unsupported')
  finish
endif

import autoload 'lean/lsp.vim' as lsp
import autoload 'lean/util.vim' as util

def FormatError(error: any): string
  if type(error) == v:t_dict
    var message = get(error, 'message', 'Lean formatting failed')
    var code = get(error, 'code', 0)
    if code == -32601 || message =~? 'method not found' || message =~? 'not supported'
      return 'Lean formatting needs Lean 4.38 or later'
    endif
    return message
  endif
  return 'Lean formatting failed'
enddef

def OnFormat(bufnr: number, tick: number, result: any, error: any)
  if type(error) == v:t_dict
    util.Notify(FormatError(error), 'ErrorMsg')
    return
  endif
  if result == v:null
    util.Notify('Lean could not format this file')
    return
  endif
  if type(result) != v:t_list
    util.Notify('Lean returned an invalid format result', 'ErrorMsg')
    return
  endif
  if !bufloaded(bufnr) || getbufvar(bufnr, 'changedtick', -1) != tick
    util.Notify('buffer changed before Lean formatting finished; format it again')
    return
  endif
  if empty(result)
    return
  endif
  if !util.ApplyTextEdits(util.UriFromBuf(bufnr), result)
    util.Notify('could not apply Lean format edits', 'ErrorMsg')
  endif
enddef

def Format()
  if &filetype !=# 'lean'
    return
  endif
  var bufnr = bufnr()
  var tick = b:changedtick
  lsp.Flush(bufnr)
  lsp.Request(bufnr, 'textDocument/formatting', {
    textDocument: {uri: util.UriFromBuf(bufnr)},
    options: {
      tabSize: shiftwidth(),
      insertSpaces: &expandtab,
    },
  }, (result, error) => OnFormat(bufnr, tick, result, error))
enddef

command! LeanFormat Format()

def ConfigureBuffer()
  if &filetype !=# 'lean' || !exists(':LeanDefinition')
    return
  endif

  setlocal complete^=o
  if exists('+autocomplete')
    setlocal autocomplete
  endif

  nnoremap <buffer> <silent> gd <Cmd>LeanDefinition<CR>
  nnoremap <buffer> <silent> gD <Cmd>LeanDeclaration<CR>
  nnoremap <buffer> <silent> gr <Cmd>LeanReferences<CR>
  nnoremap <buffer> <silent> <leader>lr <Cmd>LeanRename<CR>
  nnoremap <buffer> <silent> <leader>la <Cmd>LeanCodeAction<CR>
  nnoremap <buffer> <silent> <leader>lf <Cmd>LeanFormat<CR>

  inoremap <buffer> <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <buffer> <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  inoremap <buffer> <expr> <CR> pumvisible() ? "\<C-y>" : "\<CR>"
  inoremap <buffer> <C-@> <C-x><C-o>
  inoremap <buffer> <C-Space> <C-x><C-o>
enddef

augroup dotfiles_lean
  autocmd!
  autocmd FileType lean ConfigureBuffer()
augroup END

defcompile
