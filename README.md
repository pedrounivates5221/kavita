# Kavita Docker Setup

Este diretório contém os arquivos necessários para executar o Kavita usando Docker.

## Arquivos Inclusos

- `Dockerfile` - Dockerfile customizado baseado na imagem oficial do Kavita
- `docker-compose.yml` - Configuração do Docker Compose para fácil gerenciamento
- `.env.example` - Exemplo de arquivo de variáveis de ambiente
- `.dockerignore` - Arquivos a serem ignorados durante o build

## Início Rápido

### 1. Preparar o ambiente

```bash
# Clonar ou baixar os arquivos para um diretório
mkdir kavita-docker && cd kavita-docker

# Criar diretórios para suas bibliotecas de mídia
mkdir -p manga books comics

# Criar diretórios para dados do Kavita
mkdir -p kavita-config kavita-data kavita-logs kavita-cache
```

### 2. Configurar as bibliotecas

Edite o arquivo `docker-compose.yml` e ajuste os caminhos dos volumes para suas bibliotecas de mídia:

```yaml
volumes:
  # Suas bibliotecas de mídia (ajuste os caminhos)
  - /seu/caminho/para/manga:/manga:ro
  - /seu/caminho/para/books:/books:ro
  - /seu/caminho/para/comics:/comics:ro
```

### 3. Executar o Kavita

```bash
# Usando Docker Compose (recomendado)
docker-compose up -d

# Ou usando apenas Docker
docker build -t kavita-local .
docker run -d \
  --name kavita \
  -p 5000:5000 \
  -v ./kavita-config:/kavita/config \
  -v ./kavita-data:/kavita/data \
  -v ./manga:/manga:ro \
  -v ./books:/books:ro \
  -e TZ=America/Sao_Paulo \
  kavita-local
```

### 4. Acessar o Kavita

Abra seu navegador e acesse: http://localhost:5000

## Configuração Avançada

### Variáveis de Ambiente

- `TZ` - Timezone (padrão: America/Sao_Paulo)
- `PUID` - User ID (padrão: 1000)
- `PGID` - Group ID (padrão: 1000)

### Volumes Importantes

- `/kavita/config` - Configurações e banco de dados
- `/kavita/data` - Dados da aplicação
- `/kavita/logs` - Logs do sistema
- `/manga` - Biblioteca de mangás
- `/books` - Biblioteca de livros
- `/comics` - Biblioteca de quadrinhos

### Portas

- `5000` - Interface web do Kavita

## Comandos Úteis

```bash
# Ver logs
docker-compose logs -f kavita

# Parar o serviço
docker-compose down

# Atualizar
docker-compose pull
docker-compose up -d

# Backup da configuração
tar -czf kavita-backup-$(date +%Y%m%d).tar.gz kavita-config/ kavita-data/

# Entrar no container
docker-compose exec kavita bash
```

## Estrutura de Diretórios Sugerida

```
kavita-docker/
├── docker-compose.yml
├── Dockerfile
├── .env
├── kavita-config/          # Configurações do Kavita
├── kavita-data/            # Dados da aplicação
├── kavita-logs/            # Logs
├── kavita-cache/           # Cache (opcional)
├── manga/                  # Seus mangás
├── books/                  # Seus livros
└── comics/                 # Seus quadrinhos
```

## Solução de Problemas

### Permissões

Se você encontrar problemas de permissão:

```bash
# Ajustar permissões dos diretórios
sudo chown -R 1000:1000 kavita-config/ kavita-data/ kavita-logs/
```

### Logs

Para verificar os logs:

```bash
# Logs do Docker Compose
docker-compose logs kavita

# Logs dentro do container
docker-compose exec kavita tail -f /kavita/logs/kavita.log
```

### Reset

Para fazer um reset completo:

```bash
docker-compose down
sudo rm -rf kavita-config/ kavita-data/ kavita-logs/
docker-compose up -d
```

## Suporte

- [Documentação Oficial do Kavita](https://wiki.kavitareader.com/)
- [GitHub do Kavita](https://github.com/Kareadita/Kavita)
- [Discord](https://discord.gg/b52wT37kt7)

## Notas Importantes

- Na primeira execução, o Kavita criará um usuário administrador. Verifique os logs para obter as credenciais.
- Certifique-se de que seus arquivos de mídia estão nos formatos suportados: CBR, CBZ, PDF, EPUB, etc.
- Para acesso externo, configure adequadamente o firewall e considere usar um proxy reverso como Nginx.
