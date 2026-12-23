---
name: vastai-destroy-instance
description: List the user's Vast.ai instances, ask which one to destroy, confirm the selection, and verify removal.
---

# Destroy a selected Vast.ai instance

Use the Vast CLI already configured on the user's machine. Never request, print, or pass an API key in commands; the CLI reads its configured credential.

## Procedure

1. List the user's instances with `vastai show instances --raw`. Display a concise choice for every instance, including its numeric ID, label if present, GPU, current status, and hourly cost if available. Include stopped or loading instances; do not assume the target is the newest instance or the one created by another skill.
2. If the list is empty, tell the user there are no instances to select and stop.
3. Explain that destroying an instance is irreversible and may remove its local disk. Use `ask_user` to present the listed instance IDs as selectable choices. Do not destroy anything until the user chooses one of those exact IDs.
4. Validate that the selected ID belongs to the list just displayed. Fetch `vastai show instance ID` and display the selected ID, GPU, status, and cost. Use `ask_user` for a separate yes/no confirmation naming the exact ID before destruction.
5. Only after explicit confirmation, run:

   ```bash
   vastai destroy instance ID --yes
   ```

   Replace `ID` only with the confirmed numeric ID. Do not destroy volumes, snapshots, or any other instance.
6. Verify with a fresh `vastai show instances --raw` that the selected ID is absent. Report the result. If the CLI reports an error or the instance remains listed, report that evidence and do not retry automatically.
