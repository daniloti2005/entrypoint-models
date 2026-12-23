# entrypoint-models
repository to storage a entrypoint-models

## Muse Glimmer na Vast.ai

Pesquise ofertas RTX A6000 atuais com preço estimado para disco de 32 GB:

```bash
vastai search offers --storage 32 'gpu_name=RTX_A6000 num_gpus=1 rentable=true verified=true disk_space>=32'
```

Substitua `OFFER_ID` abaixo pelo ID numerico de uma oferta disponivel:

```bash
vastai create instance OFFER_ID \
  --image 'vastai/base-image:@vastai-automatic-tag' \
  --env '-p 1111:1111 -p 6006:6006 -p 8080:8080 -p 8384:8384 -p 10100:10100 -p 10200:10200 -p 72299:72299 -e OPEN_BUTTON_PORT="1111" -e JUPYTER_DIR="/" -e DATA_DIRECTORY="/workspace/" -e PORTAL_CONFIG="localhost:1111:11111:/:Instance Portal|localhost:8080:18080:/:Jupyter|localhost:8080:8080:/terminals/1:Jupyter Terminal|localhost:8384:18384:/:Syncthing|localhost:6006:16006:/:Tensorboard"' \
  --onstart-cmd 'curl -fsSL "https://raw.githubusercontent.com/daniloti2005/entrypoint-models/13470c78f902e4917c85953c0ea261155faf7252/muse-entrypoint.sh" -o /tmp/muse-entrypoint.sh && bash /tmp/muse-entrypoint.sh' \
  --disk 32 --jupyter --ssh --direct
```

O `entrypoint.sh` nativo da imagem executa automaticamente; nao o inclua no `--onstart-cmd`. O comando baixa e executa este script, que instala o binario CUDA 12.8 oficial do llama.cpp, instala `libcublas` se necessario e registra o servico `muse-glimmer` no Supervisor. Se o download ou a inicializacao do modelo falhar, o servico tenta novamente com espera progressiva ate o servidor subir. A instancia continua ativa durante as tentativas e pode gerar cobranca enquanto isso. Na primeira inicializacao bem-sucedida, o modelo baixa os pesos do Hugging Face para `/workspace/cache/huggingface`.

O token `OPEN_BUTTON_TOKEN` e gerado pela imagem; nao precisa ser passado no comando. Para verificar o servico na instancia:

```bash
supervisorctl status muse-glimmer
```

### Acessar a API pelo Windows

O script [connect-muse.ps1](./connect-muse.ps1) cria o tunel SSH com o modelo para acessar a API OpenAI-compatible da instancia localmente. Ele usa a chave privada em `$env:USERPROFILE\.ssh\vastai`, conecta ao host `99.100.45.28` pela porta SSH `40002` e encaminha a porta local `8080` para a porta `18080` da API na instancia.

Execute no PowerShell e mantenha a janela aberta enquanto usar o modelo:

```powershell
.\connect-muse.ps1
```

Configure seu cliente OpenAI-compatible com a URL base `http://localhost:8080/v1`. Para testar a conexao:

```powershell
curl.exe http://localhost:8080/v1/models
```

Para iniciar o GitHub Copilot CLI usando o modelo pelo tunel, abra outra janela do PowerShell e execute:

```powershell
.\setenv.ps1
```

O script define as variaveis de ambiente do provedor OpenAI-compatible e inicia `copilot`. Elas valem somente para esse processo e seus filhos.

Se `~/.copilot/providers.json` ja tiver provedores ou modelos configurados, esse arquivo tem precedencia sobre as variaveis de ambiente.

Para abrir tambem um terminal SSH interativo no servidor, use [connect-server.ps1](./connect-server.ps1). Ele cria o mesmo tunel da API e mantem a sessao SSH aberta; o tunel termina quando a sessao for encerrada:

```powershell
.\connect-server.ps1
```
