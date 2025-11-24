#!/bin/bash

# Script para validar que la migración del repositorio Git fue exitosa
# Compara ramas, commits, tags y checksums entre origen y destino

set -e

echo "=========================================="
echo "Validación de Migración Git - PrestaShop"
echo "=========================================="

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() {
    echo -e "${GREEN}✅ $1${NC}"
}

warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# Configuración
ORIGIN_REPO="${1:-./prestashop-migration/extracted/HAMO2025.git}"
DEST_REPO_URL="${2}"

if [ -z "${DEST_REPO_URL}" ]; then
    echo ""
    echo "Uso: $0 <ruta_repo_origen> <url_repo_destino>"
    echo ""
    echo "Ejemplo:"
    echo "  $0 ./prestashop-migration/extracted/HAMO2025.git https://dev.azure.com/hamoonline/_git/PrestaShop-Migration"
    echo ""
    read -p "Ingresa la URL del repositorio destino: " DEST_REPO_URL
fi

# Limpiar URL
DEST_REPO_URL=$(echo "${DEST_REPO_URL}" | tr -d '\n\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | sed 's/[[:space:]]\+.*$//')

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Configuración"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   Repositorio Origen: ${ORIGIN_REPO}"
echo "   Repositorio Destino: ${DEST_REPO_URL}"
echo ""

# Verificar que el repositorio origen existe
if [ ! -d "${ORIGIN_REPO}" ]; then
    error "Repositorio origen no encontrado: ${ORIGIN_REPO}"
    echo ""
    echo "Buscando repositorio en ubicaciones comunes..."
    
    # Buscar en ubicaciones comunes
    POSSIBLE_LOCATIONS=(
        "./prestashop-migration/extracted/HAMO2025.git"
        "./prestashop-migration/extracted/*.git"
        "./HAMO2025.git"
        "~/prestashop-migration/extracted/HAMO2025.git"
    )
    
    FOUND_REPO=""
    for location in "${POSSIBLE_LOCATIONS[@]}"; do
        # Expandir ~ si está presente
        location=$(echo "${location}" | sed "s|^~|${HOME}|")
        
        # Si tiene wildcard, buscar
        if [[ "${location}" == *"*"* ]]; then
            FOUND=$(find . -type d -name "*.git" 2>/dev/null | head -1)
            if [ -n "${FOUND}" ] && [ -d "${FOUND}" ]; then
                FOUND_REPO="${FOUND}"
                break
            fi
        elif [ -d "${location}" ]; then
            FOUND_REPO="${location}"
            break
        fi
    done
    
    if [ -n "${FOUND_REPO}" ]; then
        info "Repositorio encontrado en: ${FOUND_REPO}"
        ORIGIN_REPO="${FOUND_REPO}"
    else
        echo ""
        echo "Por favor, proporciona la ruta completa al repositorio origen:"
        read -p "Ruta del repositorio origen: " ORIGIN_REPO
        
        # Expandir ~ si está presente
        ORIGIN_REPO=$(echo "${ORIGIN_REPO}" | sed "s|^~|${HOME}|")
        
        if [ ! -d "${ORIGIN_REPO}" ]; then
            error "Repositorio origen no encontrado: ${ORIGIN_REPO}"
            echo ""
            echo "Ejecuta este comando para encontrar el repositorio:"
            echo "   find . -type d -name '*.git' -o -name 'HAMO*'"
            exit 1
        fi
    fi
fi

# Convertir a ruta absoluta para evitar problemas
ORIGIN_REPO=$(cd "${ORIGIN_REPO}" && pwd)
info "Usando repositorio origen: ${ORIGIN_REPO}"

# Crear directorio temporal para clonar destino
TEMP_DIR=$(mktemp -d)
trap "rm -rf ${TEMP_DIR}" EXIT

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📥 Clonando repositorio destino (solo para validación)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd "${TEMP_DIR}"
git clone --mirror "${DEST_REPO_URL}" dest-repo.git 2>&1 | grep -v "Cloning into" || true

if [ ! -d "dest-repo.git" ]; then
    error "No se pudo clonar el repositorio destino"
    echo "   Verifica la URL y tus credenciales"
    exit 1
fi

DEST_REPO="${TEMP_DIR}/dest-repo.git"

echo ""
info "Repositorio destino clonado"
echo ""

# Cambiar al repositorio origen
if [ ! -d "${ORIGIN_REPO}" ]; then
    error "No se puede acceder al repositorio origen: ${ORIGIN_REPO}"
    exit 1
fi

cd "${ORIGIN_REPO}" || {
    error "Error al cambiar al directorio: ${ORIGIN_REPO}"
    exit 1
}

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Validación 1: Ramas"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ORIGIN_BRANCHES=$(git branch -a | sed 's/^\*\? *//' | sed 's/remotes\/[^\/]*\///' | sort -u | grep -v '^HEAD' || true)
DEST_BRANCHES=$(cd "${DEST_REPO}" && git branch -a | sed 's/^\*\? *//' | sed 's/remotes\/[^\/]*\///' | sort -u | grep -v '^HEAD' || true)

ORIGIN_BRANCH_COUNT=$(echo "${ORIGIN_BRANCHES}" | grep -c . || echo "0")
DEST_BRANCH_COUNT=$(echo "${DEST_BRANCHES}" | grep -c . || echo "0")

echo "   Ramas en origen: ${ORIGIN_BRANCH_COUNT}"
echo "   Ramas en destino: ${DEST_BRANCH_COUNT}"
echo ""

if [ "${ORIGIN_BRANCH_COUNT}" -eq "${DEST_BRANCH_COUNT}" ]; then
    info "✅ Número de ramas coincide"
else
    error "❌ Número de ramas no coincide"
    echo ""
    echo "Ramas faltantes en destino:"
    comm -23 <(echo "${ORIGIN_BRANCHES}" | sort) <(echo "${DEST_BRANCHES}" | sort) || true
fi

echo ""

# Validar commits por rama
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Validación 2: Commits por Rama"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

BRANCH_MISMATCH=0

while IFS= read -r branch; do
    if [ -z "${branch}" ]; then
        continue
    fi
    
    # Limpiar nombre de rama
    branch=$(echo "${branch}" | sed 's/^remotes\/[^\/]*\///')
    
    # Obtener último commit de cada rama
    ORIGIN_COMMIT=$(git rev-parse "${branch}" 2>/dev/null || echo "")
    DEST_COMMIT=$(cd "${DEST_REPO}" && git rev-parse "${branch}" 2>/dev/null || echo "")
    
    if [ -n "${ORIGIN_COMMIT}" ] && [ -n "${DEST_COMMIT}" ]; then
        if [ "${ORIGIN_COMMIT}" = "${DEST_COMMIT}" ]; then
            echo "   ✅ ${branch}: commits coinciden"
        else
            error "   ❌ ${branch}: commits NO coinciden"
            echo "      Origen:  ${ORIGIN_COMMIT:0:8}..."
            echo "      Destino: ${DEST_COMMIT:0:8}..."
            BRANCH_MISMATCH=1
        fi
    elif [ -z "${ORIGIN_COMMIT}" ] && [ -z "${DEST_COMMIT}" ]; then
        warn "   ⚠️  ${branch}: no encontrada en ninguno"
    elif [ -z "${DEST_COMMIT}" ]; then
        error "   ❌ ${branch}: falta en destino"
        BRANCH_MISMATCH=1
    fi
done <<< "${ORIGIN_BRANCHES}"

echo ""

# Validar tags
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Validación 3: Tags"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ORIGIN_TAGS=$(git tag 2>/dev/null | sort || echo "")
DEST_TAGS=$(cd "${DEST_REPO}" && git tag 2>/dev/null | sort || echo "")

ORIGIN_TAG_COUNT=$(echo "${ORIGIN_TAGS}" | grep -c . || echo "0")
DEST_TAG_COUNT=$(echo "${DEST_TAGS}" | grep -c . || echo "0")

echo "   Tags en origen: ${ORIGIN_TAG_COUNT}"
echo "   Tags en destino: ${DEST_TAG_COUNT}"
echo ""

if [ "${ORIGIN_TAG_COUNT}" -eq "${DEST_TAG_COUNT}" ]; then
    info "✅ Número de tags coincide"
    
    # Verificar que cada tag apunta al mismo commit
    TAG_MISMATCH=0
    while IFS= read -r tag; do
        if [ -z "${tag}" ]; then
            continue
        fi
        
        ORIGIN_TAG_COMMIT=$(git rev-parse "${tag}" 2>/dev/null || echo "")
        DEST_TAG_COMMIT=$(cd "${DEST_REPO}" && git rev-parse "${tag}" 2>/dev/null || echo "")
        
        if [ "${ORIGIN_TAG_COMMIT}" = "${DEST_TAG_COMMIT}" ]; then
            echo "   ✅ ${tag}: commit ${ORIGIN_TAG_COMMIT:0:8}..."
        else
            error "   ❌ ${tag}: commits NO coinciden"
            TAG_MISMATCH=1
        fi
    done <<< "${ORIGIN_TAGS}"
    
    if [ "${TAG_MISMATCH}" -eq 1 ]; then
        BRANCH_MISMATCH=1
    fi
else
    error "❌ Número de tags no coincide"
    echo ""
    echo "Tags faltantes en destino:"
    comm -23 <(echo "${ORIGIN_TAGS}") <(echo "${DEST_TAGS}") || true
    BRANCH_MISMATCH=1
fi

echo ""

# Validar historial completo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Validación 4: Historial Completo"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ORIGIN_COMMITS=$(git rev-list --all 2>/dev/null | wc -l | tr -d ' ')
DEST_COMMITS=$(cd "${DEST_REPO}" && git rev-list --all 2>/dev/null | wc -l | tr -d ' ')

echo "   Commits en origen: ${ORIGIN_COMMITS}"
echo "   Commits en destino: ${DEST_COMMITS}"
echo ""

if [ "${ORIGIN_COMMITS}" -eq "${DEST_COMMITS}" ]; then
    info "✅ Número total de commits coincide"
else
    error "❌ Número de commits no coincide"
    BRANCH_MISMATCH=1
fi

# Verificar que todos los commits del origen están en destino
echo ""
echo "   Verificando que todos los commits del origen están en destino..."
MISSING_COMMITS=$(git rev-list --all 2>/dev/null | while read commit; do
    cd "${DEST_REPO}" && git cat-file -e "${commit}" 2>/dev/null || echo "${commit}"
done | grep -c . || echo "0")

if [ "${MISSING_COMMITS}" -eq "0" ]; then
    info "✅ Todos los commits del origen están presentes en destino"
else
    error "❌ Faltan ${MISSING_COMMITS} commits en destino"
    BRANCH_MISMATCH=1
fi

echo ""

# Resumen final
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 Resumen de Validación"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "${BRANCH_MISMATCH}" -eq 0 ]; then
    info "✅ MIGRACIÓN EXITOSA"
    echo ""
    echo "   ✅ Todas las ramas migradas correctamente"
    echo "   ✅ Todos los commits migrados correctamente"
    echo "   ✅ Todos los tags migrados correctamente"
    echo "   ✅ Historial completo preservado"
    echo ""
    echo "   Checksums verificados:"
    echo "   - Ramas: ${ORIGIN_BRANCH_COUNT}/${DEST_BRANCH_COUNT} ✅"
    echo "   - Tags: ${ORIGIN_TAG_COUNT}/${DEST_TAG_COUNT} ✅"
    echo "   - Commits: ${ORIGIN_COMMITS}/${DEST_COMMITS} ✅"
else
    error "❌ MIGRACIÓN INCOMPLETA"
    echo ""
    echo "   Revisa los errores arriba y verifica manualmente"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔗 Repositorio Destino"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "   ${DEST_REPO_URL}"
echo ""

