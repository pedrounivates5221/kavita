# Dockerfile para Kavita
# Baseado no Dockerfile oficial do Kavita com melhorias para desenvolvimento local

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 5000

# Instalar dependências do sistema
RUN apt-get update && \
    apt-get install -y \
    libicu-dev \
    libgdiplus \
    curl \
    tzdata \
    fonts-liberation \
    libc6-dev \
    libgcc-s1 \
    libgssapi-krb5-2 \
    libssl3 \
    libstdc++6 \
    zlib1g && \
    rm -rf /var/lib/apt/lists/*

# Configurar timezone
ENV TZ=America/Sao_Paulo
ENV DOTNET_RUNNING_IN_CONTAINER=true

# Criar diretórios necessários
RUN mkdir -p /kavita/config /kavita/data /kavita/logs /kavita/wwwroot

# Usar imagem oficial do Kavita como fonte dos binários
FROM jvmilazz0/kavita:latest AS kavita-source

# Imagem final
FROM base AS final
WORKDIR /kavita

# Copiar arquivos do Kavita da imagem oficial
COPY --from=kavita-source /kavita /kavita

# Criar script de entrada customizado
COPY <<EOF /entrypoint.sh
#!/bin/bash

# Criar diretórios se não existirem
mkdir -p /kavita/config /kavita/data /kavita/logs

# Configurar permissões
chmod -R 755 /kavita
chown -R 1000:1000 /kavita/config /kavita/data /kavita/logs

# Verificar se existe arquivo de configuração
if [ ! -f /kavita/config/appsettings.json ]; then
    echo "Criando arquivo de configuração inicial..."
    cat > /kavita/config/appsettings.json << 'CONFIG_EOF'
{
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=/kavita/config/kavita.db"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft": "Warning",
      "Microsoft.Hosting.Lifetime": "Information"
    }
  },
  "AllowedHosts": "*",
  "IpAddresses": "0.0.0.0",
  "Port": 5000
}
CONFIG_EOF
fi

echo "==================================="
echo "Iniciando Kavita Server"
echo "URL: http://localhost:5000"
echo "Configuração: /kavita/config"
echo "Dados: /kavita/data"
echo "==================================="

# Executar Kavita
cd /kavita
exec ./Kavita
EOF

RUN chmod +x /entrypoint.sh

# Health check
HEALTHCHECK --interval=30s --timeout=15s --start-period=30s --retries=3 \
    CMD curl -f http://localhost:5000/api/health || exit 1

# Volumes
VOLUME ["/kavita/config", "/kavita/data", "/manga", "/books"]

# Usuário não-root para segurança
RUN groupadd -r kavita && useradd -r -g kavita kavita
RUN chown -R kavita:kavita /kavita
USER kavita

ENTRYPOINT ["/entrypoint.sh"]
