-- macOS: the translation API needs an NVIDIA GPU, so it cannot run here.
-- Point EIWA_API_URL at the Windows PC, or forward the port over SSH:
--   ssh -L 8000:127.0.0.1:8000 <windows-host>
return {
  api = {
    endpoint = os.getenv("EIWA_API_URL") or "http://127.0.0.1:8000/translate",
    timeout = 120,
    style = "source",
    glossary = {},
  },
}
