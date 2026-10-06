" eiwa.vim: English-to-Japanese translation UI.
" The plugin itself is installed by vpm (see config/vpm/plugins.json).
" OS-specific settings live in vim/eiwa/{windows,mac,linux}.vim.
if has('win32')
  let s:eiwa_platform = 'windows'
elseif has('mac')
  let s:eiwa_platform = 'mac'
else
  let s:eiwa_platform = 'linux'
endif

execute 'source ' . fnameescape(g:vpm_dotfiles_root . '/vim/eiwa/' . s:eiwa_platform . '.vim')
