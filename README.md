# entrypoint-models
repository to storage a entrypoint-models

## Muse Glimmer on Vast.ai

To run the entrypoint from Vast.ai's **Run on Startup** field, use:

```bash
curl -fsSL "https://raw.githubusercontent.com/daniloti2005/entrypoint-models/301b233b4a45b251c6782cecce705803371ac820/muse-entrypoint.sh" -o /tmp/muse-entrypoint.sh &&
chmod +x /tmp/muse-entrypoint.sh &&
/tmp/muse-entrypoint.sh
```

The instance must already have `llama-server` installed (at `/llama.cpp/bin/llama-server` or on `PATH`). On its first start, `llama-server` downloads the model from Hugging Face; the cache and logs are stored under `/workspace`.
