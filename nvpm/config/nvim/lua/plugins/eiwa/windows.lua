-- Windows: the translation API runs on this PC with the NVIDIA GPU.
-- Start it with C:\Users\<user>\ai\eiwa\scripts\start_background_api.ps1.
return {
  api = {
    endpoint = os.getenv("EIWA_API_URL") or "http://127.0.0.1:8000/translate",
    timeout = 90,
    style = "source",
    glossary = {},
  },
}
