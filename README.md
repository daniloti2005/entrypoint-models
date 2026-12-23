# entrypoint-models
repository to storage a entrypoint-models

## Muse Glimmer na Vast.ai

No template NVIDIA CUDA, mantenha **On Startup Script** como `entrypoint.sh`. Configure esta variavel de ambiente para o provisioning instalar o llama.cpp CUDA e registrar o modelo no Supervisor:

```text
PROVISIONING_SCRIPT=https://raw.githubusercontent.com/daniloti2005/entrypoint-models/feat/muse-entrypoint/muse-entrypoint.sh
```

O provisioning roda uma vez no primeiro boot. Ele baixa o binario CUDA 12.8 oficial do llama.cpp, instala `libcublas` se necessario e cria o servico `muse-glimmer` no Supervisor. O Supervisor inicia o modelo; na primeira inicializacao, os pesos sao baixados do Hugging Face para o cache em `/workspace/cache/huggingface`.

Verifique o servico pelo terminal da instancia:

```bash
supervisorctl status muse-glimmer
```

Configure `PROVISIONING_SCRIPT` antes do primeiro boot da instancia. O template marca o provisioning como concluido depois da execucao bem-sucedida.
