# entrypoint-models
repository to storage a entrypoint-models

## Muse Glimmer na Vast.ai

No campo **On Startup Script**, use a URL raw abaixo se o campo aceitar uma URL de script:

```text
https://raw.githubusercontent.com/daniloti2005/entrypoint-models/13b4af068d92ee3fff47f46d5bae1f629765640f/muse-entrypoint.sh
```

Se o campo aceitar comandos shell em vez de uma URL, use:

```bash
curl -fsSL "https://raw.githubusercontent.com/daniloti2005/entrypoint-models/13b4af068d92ee3fff47f46d5bae1f629765640f/muse-entrypoint.sh" -o /tmp/muse-entrypoint.sh &&
bash /tmp/muse-entrypoint.sh
```

O script baixa o binario CUDA 12.8 oficial do llama.cpp, instala `libcublas` se necessario e registra o servico `muse-glimmer` no Supervisor. Se o Supervisor ainda nao estiver iniciado, o script continua com o boot padrao da imagem Vast, preservando a inicializacao dos outros servicos. O modelo baixa os pesos do Hugging Face na primeira execucao; o cache fica em `/workspace/cache/huggingface`.

Nao use `entrypoint.sh && ...`: o boot padrao inicia o Supervisor e espera por ele, portanto nao retorna para executar comandos seguintes. O script remoto prepara o servico e depois delega a inicializacao para o boot padrao.

Verifique o servico pelo terminal da instancia:

```bash
supervisorctl status muse-glimmer
```
