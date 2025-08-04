#!/bin/bash

# Script para inicializar o Kavita com Docker
# Uso: ./start.sh [build|up|down|logs|restart]

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para exibir ajuda
show_help() {
    echo -e "${BLUE}Uso: $0 [comando]${NC}"
    echo ""
    echo "Comandos disponíveis:"
    echo -e "  ${GREEN}build${NC}    - Fazer build da imagem Docker"
    echo -e "  ${GREEN}up${NC}       - Iniciar o Kavita (detached)"
    echo -e "  ${GREEN}start${NC}    - Iniciar o Kavita (interactive)"
    echo -e "  ${GREEN}down${NC}     - Parar e remover containers"
    echo -e "  ${GREEN}restart${NC}  - Reiniciar o serviço"
    echo -e "  ${GREEN}logs${NC}     - Mostrar logs do container"
    echo -e "  ${GREEN}shell${NC}    - Abrir shell no container"
    echo -e "  ${GREEN}status${NC}   - Mostrar status dos containers"
    echo -e "  ${GREEN}setup${NC}    - Configuração inicial (criar diretórios)"
    echo ""
}

# Função para setup inicial
setup_directories() {
    echo -e "${YELLOW}Criando diretórios necessários...${NC}"
    
    directories=(
        "kavita-config"
        "kavita-data" 
        "kavita-logs"
        "kavita-cache"
        "manga"
        "books"
        "comics"
    )
    
    for dir in "${directories[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            echo -e "${GREEN}✓${NC} Criado: $dir"
        else
            echo -e "${BLUE}✓${NC} Já existe: $dir"
        fi
    done
    
    # Configurar permissões
    echo -e "${YELLOW}Configurando permissões...${NC}"
    chmod 755 kavita-config kavita-data kavita-logs kavita-cache
    
    echo -e "${GREEN}Setup concluído!${NC}"
    echo ""
    echo -e "${YELLOW}Próximos passos:${NC}"
    echo "1. Copie seus mangás para a pasta ./manga/"
    echo "2. Copie seus livros para a pasta ./books/"
    echo "3. Copie seus quadrinhos para a pasta ./comics/"
    echo "4. Execute: $0 up"
}

# Detectar comando do Docker Compose
DOCKER_COMPOSE_CMD=""
if command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE_CMD="docker-compose"
elif command -v docker &> /dev/null && docker compose version &> /dev/null; then
    DOCKER_COMPOSE_CMD="docker compose"
else
    echo -e "${RED}Erro: Docker ou Docker Compose não encontrado!${NC}"
    echo "Instale o Docker primeiro: https://docs.docker.com/get-docker/"
    exit 1
fi

echo -e "${BLUE}Usando comando: ${DOCKER_COMPOSE_CMD}${NC}"

# Verificar se docker-compose.yml existe
if [ ! -f "docker-compose.yml" ]; then
    echo -e "${RED}Erro: docker-compose.yml não encontrado!${NC}"
    echo "Execute este script no diretório que contém o docker-compose.yml"
    exit 1
fi

# Processar comando
case "${1:-help}" in
    "build")
        echo -e "${BLUE}Fazendo build da imagem Kavita...${NC}"
        $DOCKER_COMPOSE_CMD build --no-cache
        echo -e "${GREEN}Build concluído!${NC}"
        ;;
    
    "up")
        echo -e "${BLUE}Iniciando Kavita...${NC}"
        $DOCKER_COMPOSE_CMD up -d
        echo -e "${GREEN}Kavita iniciado!${NC}"
        echo "Acesse: http://localhost:5000"
        ;;
    
    "start")
        echo -e "${BLUE}Iniciando Kavita (modo interativo)...${NC}"
        $DOCKER_COMPOSE_CMD up
        ;;
    
    "down")
        echo -e "${YELLOW}Parando Kavita...${NC}"
        $DOCKER_COMPOSE_CMD down
        echo -e "${GREEN}Kavita parado!${NC}"
        ;;
    
    "restart")
        echo -e "${YELLOW}Reiniciando Kavita...${NC}"
        $DOCKER_COMPOSE_CMD restart
        echo -e "${GREEN}Kavita reiniciado!${NC}"
        ;;
    
    "logs")
        echo -e "${BLUE}Logs do Kavita:${NC}"
        $DOCKER_COMPOSE_CMD logs -f kavita
        ;;
    
    "shell")
        echo -e "${BLUE}Abrindo shell no container...${NC}"
        $DOCKER_COMPOSE_CMD exec kavita /bin/bash
        ;;
    
    "status")
        echo -e "${BLUE}Status dos containers:${NC}"
        $DOCKER_COMPOSE_CMD ps
        ;;
    
    "setup")
        setup_directories
        ;;
    
    "help"|"-h"|"--help")
        show_help
        ;;
    
    *)
        echo -e "${RED}Comando inválido: $1${NC}"
        echo ""
        show_help
        exit 1
        ;;
esac
