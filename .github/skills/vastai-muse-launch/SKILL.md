---
name: vastai-muse-launch
description: Find the minimum viable current Vast.ai offer for this repository's Muse Glimmer model and launch it with the Vast CLI.
---

# Launch Muse Glimmer on Vast.ai

Use the Vast CLI already configured on the user's machine. Never request, print, or pass an API key in commands; the CLI reads its configured credential.

## Requirements from this repository

Read `muse-entrypoint.sh` before searching. Its current model configuration uses Muse Glimmer 1.5 30B Q4_K_M, a 65,536-token context, and all model layers on one GPU. Use a single GPU with at least 48 GB VRAM and a 32 GB disk as the minimum offer criteria. Do not silently lower these requirements if no offer is available.

The model server binds to `127.0.0.1:18080`. Keep the instance private and use SSH port forwarding; do not add public model ports, Jupyter, or unrelated template services for this minimal launch.

## Procedure

1. Check that `vastai` is installed and authenticated without exposing credential contents.
2. Search current, verified, rentable, on-demand offers with one GPU, at least 48 GB VRAM, and at least 32 GB available disk. Pass `--storage 32` so the quote includes the requested disk, and sort by total hourly cost:

   ```bash
   vastai search offers --storage 32 --limit 30 -o 'dph_total' --raw 'rentable=true verified=true num_gpus=1 gpu_ram>=48 disk_space>=32'
   ```

   Compare `dph_total`, `gpu_name`, `gpu_ram`, `reliability`, `driver_version`, and `compute_cap`; choose the least expensive eligible compatible offer. Confirm the GPU/driver can run the CUDA 12.8 build used by the entrypoint. If the CLI does not expose total cost or compatibility information, report that uncertainty instead of guessing.
3. Before renting, show the selected offer ID, GPU, VRAM, reliability, and estimated hourly price to the user. If the price is unavailable or the selected offer is not clearly the least expensive compatible match, ask the user before creating it.
4. Create only the selected offer with the minimal command shape below. Replace `OFFER_ID` with the selected numeric offer ID:

   ```bash
   vastai create instance OFFER_ID \
     --image 'vastai/base-image:@vastai-automatic-tag' \
     --disk 32 \
     --ssh --direct \
     --onstart-cmd 'curl -fsSL "https://raw.githubusercontent.com/daniloti2005/entrypoint-models/13470c78f902e4917c85953c0ea261155faf7252/muse-entrypoint.sh" -o /tmp/muse-entrypoint.sh && bash /tmp/muse-entrypoint.sh' \
     --cancel-unavail
   ```

   Do not prepend `entrypoint.sh`: the image's native entrypoint runs automatically, and the Muse script preserves the default boot sequence. Do not add `--jupyter` or port mappings to this minimum configuration.
5. Record the created instance ID from the CLI response. Check it with `vastai show instance ID`, then inspect `vastai logs ID --tail 300` until the model reports that it is loaded and the server is listening. Do not stop or destroy the instance before this readiness condition is met.
6. The entrypoint retries a failed `llama-server` start with capped exponential backoff while Supervisor keeps the service alive. Keep monitoring and report the instance ID, selected GPU, hourly price, current status, and that access requires an SSH tunnel to `127.0.0.1:18080` once ready. If retries continue, report the log evidence and remind the user that hourly charges continue; do not stop, destroy, or rent another offer unless the user directs it.
