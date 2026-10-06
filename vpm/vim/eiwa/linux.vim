" Linux: the translation API is Windows-only for now. Point EIWA_API_URL at
" the Windows PC, or forward the port over SSH:
"   ssh -L 8000:127.0.0.1:8000 <windows-host>
let g:eiwa_config = {
      \ 'api': {
      \   'endpoint': empty($EIWA_API_URL) ? 'http://127.0.0.1:8000/translate' : $EIWA_API_URL,
      \   'timeout': 120,
      \   'style': 'source',
      \   'glossary': {},
      \ },
      \ }
