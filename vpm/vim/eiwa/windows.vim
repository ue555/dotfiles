" Windows: the translation API runs on this PC with the NVIDIA GPU.
" Start it with C:\Users\<user>\ai\eiwa\scripts\start_background_api.ps1.
let g:eiwa_config = {
      \ 'api': {
      \   'endpoint': empty($EIWA_API_URL) ? 'http://127.0.0.1:8000/translate' : $EIWA_API_URL,
      \   'timeout': 90,
      \   'style': 'source',
      \   'glossary': {},
      \ },
      \ }
