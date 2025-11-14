#!/bin/bash

# =============================================================================
# Script para GS - Automação de Servidor Web
#
# Objetivo: Instalar e configurar um servidor web Apache com um
#           template HTML baixado da internet.
# Requisitos:
# 1. Interação com usuário (confirmação)
# 2. Documentação (comentários)
# 3. Feedback na tela (mensagens de status)
# 4. Automatização (instalação e publicação do site)
# =============================================================================

# --- Configuração de Cores (Opcional, mas melhora o feedback) ---
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
NC="\033[0m" # Sem Cor

# --- 1. Verificação de Superusuário (Root) ---
# O script precisa de privilégios de root para instalar pacotes e gerenciar serviços.
if [[ $EUID -ne 0 ]]; then
   echo -e "${YELLOW}Atenção:${NC} Este script precisa ser executado como root (ou com sudo)."
   echo "Exemplo: sudo ./instala_servidor_web.sh"
   exit 1
fi

# --- 2. Interação com o Usuário (Requisito 1) ---
echo "----------------------------------------------------"
echo "Este script irá instalar e configurar o servidor web Apache."
echo "Ele irá baixar e publicar um template HTML como página padrão."
echo "----------------------------------------------------"
read -p "Deseja continuar a execução? [s/n]: " CONFIRMA

if [[ "$CONFIRMA" != "s" && "$CONFIRMA" != "S" ]]; then
    echo "Execução cancelada pelo usuário."
    exit 0
fi

# --- 3. Detecção do Sistema e Instalação (Requisitos 3 e 4) ---
echo -e "\n${GREEN}Iniciando a instalação...${NC}"

# Variáveis
PKG_MANAGER=""
APACHE_PKG=""
APACHE_SERVICE=""
WEB_DIR="/var/www/html" # Diretório padrão para ambos
TEMPLATE_URL="https://templatemo.com/tm-zip-files-2020/templatemo_600_prism_flux.zip"
TMP_ZIP_FILE="/tmp/template.zip"

# Detecta o gerenciador de pacotes
if command -v apt &> /dev/null; then
    echo "Sistema baseado em Debian (apt) detectado."
    PKG_MANAGER="apt"
    APACHE_PKG="apache2"
    APACHE_SERVICE="apache2"
    PACKAGES_NEEDED="apache2 wget unzip"
    
    echo "Atualizando lista de pacotes (apt update)..."
    $PKG_MANAGER update -y
    
elif command -v dnf &> /dev/null; then
    echo "Sistema baseado em Red Hat (dnf) detectado."
    PKG_MANAGER="dnf"
    APACHE_PKG="httpd"
    APACHE_SERVICE="httpd"
    PACKAGES_NEEDED="httpd wget unzip"

elif command -v yum &> /dev/null; then
    echo "Sistema baseado em Red Hat (yum) detectado."
    PKG_MANAGER="yum"
    APACHE_PKG="httpd"
    APACHE_SERVICE="httpd"
    PACKAGES_NEEDED="httpd wget unzip"
    
else
    echo "Erro: Gerenciador de pacotes não suportado (nem apt, dnf ou yum foi encontrado)."
    exit 1
fi

# Instala o Apache e as ferramentas necessárias (wget, unzip)
echo "Instalando pacotes necessários: $PACKAGES_NEEDED..."
$PKG_MANAGER install -y $PACKAGES_NEEDED

# --- 4. Configuração do Serviço Apache ---
echo "Habilitando e iniciando o serviço $APACHE_SERVICE..."
systemctl enable --now $APACHE_SERVICE # Habilita e inicia o serviço de uma só vez

# --- 5. Download e Publicação do Template (Requisito 4) ---
echo "Baixando o template HTML de $TEMPLATE_URL..."
wget -O $TMP_ZIP_FILE $TEMPLATE_URL

if [ $? -ne 0 ]; then
    echo "Erro: Falha ao baixar o template HTML."
    exit 1
fi

echo "Publicando o template no diretório $WEB_DIR..."

# Limpa o diretório padrão para garantir que nosso site seja o único
echo "(Limpando conteúdo antigo de $WEB_DIR...)"
rm -rf ${WEB_DIR}/*

# Descompacta o template
echo "(Descompactando $TMP_ZIP_FILE em $WEB_DIR...)"
unzip $TMP_ZIP_FILE -d $WEB_DIR/

# O template do 'templatemo' cria um subdiretório.
# Vamos mover os arquivos para a raiz do site.
SUBDIR_NAME="templatemo_600_prism_flux" # Nome do diretório dentro do ZIP
echo "(Movendo arquivos do subdiretório para a raiz...)"
mv ${WEB_DIR}/${SUBDIR_NAME}/* ${WEB_DIR}/

# Limpa o subdiretório vazio e o arquivo .zip
echo "(Limpando arquivos temporários...)"
rmdir ${WEB_DIR}/${SUBDIR_NAME}
rm $TMP_ZIP_FILE

# --- 6. Conclusão ---
echo -e "\n${GREEN}--- Processo Concluído com Sucesso! ---${NC}"
echo "O servidor web Apache está instalado e o template foi publicado."
echo "Para testar, abra um navegador e acesse o endereço IP desta máquina."
echo "----------------------------------------------------"

exit 0