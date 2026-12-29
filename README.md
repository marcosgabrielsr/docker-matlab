# docker-matlab

Imagem Docker para usar o MATLAB R2026a no Linux, com Simulink e toolboxes de sistemas de controle, sem instalar o MATLAB diretamente no host.

## O que foi implementado

O [`Dockerfile`](Dockerfile) parte da imagem oficial [`mathworks/matlab:r2026a`](https://hub.docker.com/r/mathworks/matlab) e:

1. **Instala pacotes de sistema** via `apt-get`:

   | Pacote | Função |
   | --- | --- |
   | `wget` | Baixar o MPM |
   | `xvfb` | Servidor X virtual, sem monitor físico |
   | `fluxbox` | Gerenciador de janelas leve |
   | `x11vnc` | Acesso a uma tela X via VNC |
   | `dbus-x11` | Suporte a D-Bus para aplicações gráficas |

2. **Baixa o MPM** (MATLAB Package Manager), o instalador de linha de comando da MathWorks, em `/home/matlab`.
3. **Instala os produtos** em `/opt/matlab/R2026a`:
   - Simulink
   - Control System Toolbox
   - System Identification Toolbox
   - Simulink Control Design
4. **Volta para o usuário `matlab`**, para que o container não rode como root.

O Dockerfile não define `CMD` nem `ENTRYPOINT`: os modos de execução abaixo vêm da imagem oficial.

## Pré-requisitos

- Docker instalado
- Conexão com a internet e vários GB livres em disco para o build
- Licença do MATLAB válida que inclua os produtos acima e possa ser usada em containers

## Build

```bash
docker build -t docker-matlab .
```

## Uso

### No navegador

```bash
docker run -it --rm -p 127.0.0.1:8888:8888 --shm-size=512M docker-matlab -browser
```

Abra a URL exibida no terminal (por exemplo, `http://localhost:8888/index.html`) e entre com sua conta MathWorks.

### Desktop via VNC

```bash
docker run -it --rm -e PASSWORD=sua-senha \
  -p 127.0.0.1:5901:5901 -p 127.0.0.1:6080:6080 \
  --shm-size=512M docker-matlab -vnc
```

Acesse `http://localhost:6080` no navegador ou conecte um cliente VNC em `localhost:1`. Sem a variável `PASSWORD`, a senha padrão é `matlab`.

### Linha de comando

```bash
docker run -it --rm --shm-size=512M docker-matlab
```

### Executar um comando e sair

```bash
docker run --rm -e MLM_LICENSE_FILE=27000@servidor-de-licencas docker-matlab -batch "ver"
```

O comando `ver` lista os produtos instalados, o que serve para conferir a imagem.

## Licença do MATLAB

A imagem **não inclui licença**. Além do login com a conta MathWorks, há duas opções:

- **Servidor de licenças:** `-e MLM_LICENSE_FILE=27000@servidor-de-licencas`
- **Arquivo de licença:** `-v /caminho/license.lic:/licenses/license.lic -e MLM_LICENSE_FILE=/licenses/license.lic`

O `.gitignore` exclui arquivos `*.lic`, `*.dat` e `.env` para evitar que licenças e segredos sejam versionados. Arquivos de dados `.dat` também são ignorados por essa regra.

## Salvar seus arquivos

Com `--rm`, tudo o que estiver apenas dentro do container é perdido ao encerrá-lo. Para manter seus arquivos, monte uma pasta do host:

```bash
mkdir -p projetos
docker run -it --rm -p 127.0.0.1:8888:8888 --shm-size=512M \
  -v "$(pwd)/projetos:/home/matlab/projetos" docker-matlab -browser
```

Se houver erro de permissão ao gravar, verifique se o UID do usuário do container corresponde ao dono da pasta no host.

## Adicionar outras toolboxes

Inclua o produto na lista `--products` do Dockerfile, trocando espaços por `_` (por exemplo, `Signal_Processing_Toolbox`), e refaça o build.

## Licença do projeto

Os arquivos deste repositório seguem os termos em [`LICENSE`](LICENSE). O MATLAB e os demais produtos da MathWorks têm licença própria.
