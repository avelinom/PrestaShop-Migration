#!/bin/bash

# Script para migrar repositorio Git desde archivo ZIP extraído
# Basado en la guía incluida en code.zip

set -e

echo "=========================================="
echo "Migración de Repositorio Git - PrestaShop"
echo "=========================================="

# Configuración
MIGRATION_DIR="./prestashop-migration"
ZIP_FILE="${MIGRATION_DIR}/code.zip"
EXTRACT_DIR="${MIGRATION_DIR}/extracted"
REPO_DIR=""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Función para imprimir mensajes
info() {
    echo -e "${GREEN}✅ $1${NC}"
}

warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# Paso 1: Verificar que el archivo ZIP existe
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Paso 1: Verificar archivo ZIP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ ! -f "${ZIP_FILE}" ]; then
    error "Archivo no encontrado: ${ZIP_FILE}"
    echo ""
    echo "Ejecuta primero: ./download-prestashop-artifacts-cloudshell.sh"
    exit 1
fi

info "Archivo ZIP encontrado: ${ZIP_FILE}"
FILE_SIZE=$(du -h "${ZIP_FILE}" | cut -f1)
echo "   Tamaño: ${FILE_SIZE}"
echo ""

# Paso 2: Descomprimir
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Paso 2: Descomprimir archivo"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ ! -d "${EXTRACT_DIR}" ]; then
    mkdir -p "${EXTRACT_DIR}"
    info "Creando directorio de extracción: ${EXTRACT_DIR}"
fi

echo "Extrayendo archivo ZIP..."
unzip -q "${ZIP_FILE}" -d "${EXTRACT_DIR}"

# Buscar si hay otro ZIP dentro (como HAMO2025.git.zip)
NESTED_ZIP=$(find "${EXTRACT_DIR}" -name "*.git.zip" -o -name "*.zip" | grep -v "${ZIP_FILE}" | head -1)

if [ -n "${NESTED_ZIP}" ]; then
    info "Encontrado ZIP anidado: $(basename "${NESTED_ZIP}")"
    echo "   Extrayendo ZIP anidado..."
    unzip -q "${NESTED_ZIP}" -d "${EXTRACT_DIR}"
    info "ZIP anidado extraído"
    echo ""
fi

# Buscar directorio del repositorio Git
REPO_DIR=$(find "${EXTRACT_DIR}" -type d -name "*.git" | head -1)

if [ -z "${REPO_DIR}" ]; then
    # Si no encuentra .git, buscar directorio con estructura de repo (HEAD, objects, refs)
    REPO_DIR=$(find "${EXTRACT_DIR}" -type f -name "HEAD" -exec dirname {} \; | head -1)
fi

if [ -z "${REPO_DIR}" ]; then
    # Buscar directorios que puedan ser repositorios
    REPO_DIR=$(find "${EXTRACT_DIR}" -type d \( -name "objects" -o -name "refs" \) -exec dirname {} \; | head -1)
fi

if [ -z "${REPO_DIR}" ]; then
    # Listar directorios extraídos para ayudar al usuario
    error "No se encontró directorio de repositorio Git automáticamente"
    echo ""
    echo "Contenido extraído en ${EXTRACT_DIR}:"
    ls -la "${EXTRACT_DIR}"
    echo ""
    echo "Buscando posibles repositorios..."
    find "${EXTRACT_DIR}" -type d -name "*.git" 2>/dev/null
    find "${EXTRACT_DIR}" -type f -name "HEAD" 2>/dev/null | head -5
    echo ""
    warn "Por favor, ingresa la RUTA LOCAL del directorio del repositorio Git"
    echo "   (NO la URL de Azure, sino la ruta en tu máquina/Cloud Shell)"
    echo "   Ejemplo: ./prestashop-migration/extracted/HAMO2025.git"
    echo ""
    read -p "Ruta del directorio del repositorio Git: " REPO_DIR
fi

# Verificar que la ruta no sea una URL
if [[ "${REPO_DIR}" == http* ]] || [[ "${REPO_DIR}" == https* ]]; then
    error "Has ingresado una URL, pero necesitas la RUTA LOCAL del directorio"
    echo ""
    echo "   URL ingresada: ${REPO_DIR}"
    echo ""
    echo "   Necesitas encontrar el directorio local del repositorio Git extraído."
    echo "   Ejecuta estos comandos para encontrarlo:"
    echo ""
    echo "   cd ${EXTRACT_DIR}"
    echo "   find . -name 'HEAD' -o -name 'objects' -type d"
    echo ""
    echo "   Luego ejecuta el script nuevamente con la ruta correcta."
    exit 1
fi

if [ ! -d "${REPO_DIR}" ]; then
    error "Directorio no válido: ${REPO_DIR}"
    echo ""
    echo "Verifica que la ruta sea correcta. Ejecuta:"
    echo "   ls -la ${REPO_DIR}"
    exit 1
fi

info "Repositorio encontrado en: ${REPO_DIR}"
echo ""

# Paso 3: Verificar que es un repositorio Git
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Paso 3: Verificar repositorio Git"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd "${REPO_DIR}"

if [ ! -f "HEAD" ] && [ ! -d ".git" ]; then
    error "No es un repositorio Git válido"
    echo "   El directorio debe contener: HEAD, config, objects, refs"
    exit 1
fi

info "Repositorio Git válido"
echo ""

# Mostrar información del repositorio
echo "📊 Información del repositorio:"
echo ""

# Ramas
echo "   Ramas:"
git branch -a 2>/dev/null | head -10 || echo "   (no se pueden listar ramas)"
echo ""

# Últimos commits
echo "   Últimos commits:"
git log --oneline --all 2>/dev/null | head -5 || echo "   (no se pueden listar commits)"
echo ""

# Tags
TAG_COUNT=$(git tag 2>/dev/null | wc -l | tr -d ' ')
echo "   Tags: ${TAG_COUNT}"
echo ""

# Paso 4: Solicitar URL del repositorio destino
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Paso 4: Configurar repositorio destino"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

echo "📋 Gestores soportados:"
echo ""
echo "  🎯 Azure Repos (Recomendado - ya estás en Azure):"
echo "     https://dev.azure.com/{Organizacion}/{Proyecto}/_git/{Repositorio}"
echo ""
echo "  - GitHub: https://github.com/usuario/repo.git"
echo "  - GitLab: https://gitlab.com/usuario/repo.git"
echo "  - Gitea: https://gitea.com/usuario/repo.git"
echo ""

# Obtener información de Azure para sugerir URL
AZ_ORG=$(az devops project list --organization https://dev.azure.com 2>/dev/null | jq -r '.value[0].organizationName // empty' 2>/dev/null || echo "")
AZ_PROJECT=$(az devops project list --organization https://dev.azure.com 2>/dev/null | jq -r '.value[0].name // empty' 2>/dev/null || echo "")

if [ -n "${AZ_ORG}" ] && [ -n "${AZ_PROJECT}" ]; then
    DEFAULT_URL="https://dev.azure.com/${AZ_ORG}/${AZ_PROJECT}/_git/prestashop"
    echo "💡 Sugerencia basada en tu organización Azure:"
    echo "   ${DEFAULT_URL}"
    echo ""
    read -p "¿Usar esta URL? (s/n, o ingresa otra URL): " USER_INPUT
    
    if [[ $USER_INPUT =~ ^[Ss]$ ]] || [ -z "$USER_INPUT" ]; then
        REPO_URL="${DEFAULT_URL}"
        info "Usando URL sugerida: ${REPO_URL}"
    else
        REPO_URL="${USER_INPUT}"
    fi
else
    echo "💡 Ejemplo Azure Repos:"
    echo "   https://dev.azure.com/hamoonline/PrestaShop/_git/prestashop"
    echo ""
    read -p "Ingresa la URL del repositorio destino (debe estar vacío): " REPO_URL
fi

# Limpiar URL: eliminar espacios, saltos de línea y caracteres extra
REPO_URL=$(echo "${REPO_URL}" | tr -d '\n\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | sed 's/[[:space:]]\+/ /g' | cut -d' ' -f1)

if [ -z "${REPO_URL}" ]; then
    error "URL no puede estar vacía"
    exit 1
fi

# Verificar formato de URL
if [[ ! "${REPO_URL}" =~ ^https?:// ]]; then
    error "URL inválida. Debe comenzar con http:// o https://"
    echo "   URL ingresada: ${REPO_URL}"
    exit 1
fi

info "URL procesada: ${REPO_URL}"

echo ""
warn "IMPORTANTE: El repositorio destino debe estar 100% vacío"
echo "   - Sin inicializar"
echo "   - Sin README"
echo "   - Sin .gitignore"
echo ""

read -p "¿El repositorio destino está vacío? (s/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Ss]$ ]]; then
    error "El repositorio destino debe estar vacío para usar --mirror"
    echo ""
    echo "Opciones:"
    echo "  1. Crear un nuevo repositorio vacío"
    echo "  2. Usar push manual de ramas específicas"
    exit 1
fi

# Paso 5: Push al repositorio destino
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Paso 5: Migrar repositorio"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Limpiar URL antes de mostrar
REPO_URL_CLEAN=$(echo "${REPO_URL}" | tr -d '\n\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | sed 's/[[:space:]]\+.*$//')

info "Iniciando migración con --mirror"
echo "   Origen: ${REPO_DIR}"
echo "   Destino: ${REPO_URL_CLEAN}"
echo ""
warn "Esto puede tardar varios minutos dependiendo del tamaño del repositorio"
echo ""

# Verificar si ya existe remote origin
if git remote get-url origin &>/dev/null; then
    warn "Ya existe un remote 'origin'"
    CURRENT_ORIGIN=$(git remote get-url origin)
    echo "   Actual: ${CURRENT_ORIGIN}"
    read -p "¿Reemplazar con nuevo repositorio? (s/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        git remote remove origin
        info "Remote 'origin' removido"
    else
        read -p "¿Usar otro nombre para el remote? (Enter para 'new-origin'): " REMOTE_NAME
        REMOTE_NAME=${REMOTE_NAME:-new-origin}
        git remote add "${REMOTE_NAME}" "${REPO_URL}"
        info "Remote '${REMOTE_NAME}' agregado"
        REPO_URL="${REMOTE_NAME}"
    fi
fi

# Limpiar URL nuevamente antes de usar
REPO_URL_CLEAN=$(echo "${REPO_URL}" | tr -d '\n\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | sed 's/[[:space:]]\+.*$//')

# Intentar push directo primero
echo ""
echo "Intentando push directo..."
echo "   URL: ${REPO_URL_CLEAN}"
if git push --mirror "${REPO_URL_CLEAN}" 2>&1; then
    info "✅ Migración completada exitosamente!"
else
    warn "Push directo falló, intentando con remote..."
    
    # Agregar como remote si no existe
    if ! git remote get-url origin &>/dev/null; then
        git remote add origin "${REPO_URL_CLEAN}"
        info "Remote 'origin' agregado con URL: ${REPO_URL_CLEAN}"
    else
        # Actualizar remote si existe
        git remote set-url origin "${REPO_URL_CLEAN}"
        info "Remote 'origin' actualizado con URL: ${REPO_URL_CLEAN}"
    fi
    
    # Intentar push con remote
    echo ""
    echo "Intentando push con remote 'origin'..."
    echo "   URL: ${REPO_URL_CLEAN}"
    if git push --mirror origin 2>&1; then
        info "✅ Migración completada exitosamente!"
    else
        error "Error en la migración"
        echo ""
        echo "Posibles causas:"
        echo "  - Repositorio destino no está vacío"
        echo "  - Problemas de autenticación"
        echo "  - Permisos insuficientes"
        echo "  - Problemas de red"
        echo ""
        echo "Verifica:"
        echo "  1. Que el repositorio destino esté vacío"
        echo "  2. Tus credenciales de acceso"
        echo "  3. Tus permisos en el repositorio destino"
        exit 1
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Migración Completada"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Verifica en el navegador que:"
echo "  ✅ Todas las ramas están presentes"
echo "  ✅ Todos los commits están presentes"
echo "  ✅ Todos los tags están presentes"
echo "  ✅ Historial completo preservado"
echo ""
echo "Repositorio: ${REPO_URL_CLEAN}"
echo ""

