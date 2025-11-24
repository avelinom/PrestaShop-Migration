#!/bin/bash

# Script para extraer y analizar el código fuente de PrestaShop
# Ejecutar después de descargar code.zip

set -e

echo "=========================================="
echo "Extracción y Análisis de Código PrestaShop"
echo "=========================================="

# Configuración
MIGRATION_DIR="$(pwd)/prestashop-migration"
ZIP_FILE="${MIGRATION_DIR}/code.zip"
EXTRACT_DIR="${MIGRATION_DIR}/source"

# Verificar que el archivo ZIP existe
if [ ! -f "${ZIP_FILE}" ]; then
    echo "❌ Archivo no encontrado: ${ZIP_FILE}"
    echo "   Ejecuta primero: ./scripts/download-prestashop-artifacts.sh"
    exit 1
fi

echo ""
echo "📦 Archivo: ${ZIP_FILE}"
FILE_SIZE=$(du -h "${ZIP_FILE}" | cut -f1)
echo "   Tamaño: ${FILE_SIZE}"
echo ""

# Verificar integridad del ZIP
echo "🔍 Verificando integridad del archivo ZIP..."
if ! unzip -t "${ZIP_FILE}" &> /dev/null; then
    echo "❌ El archivo ZIP está corrupto"
    exit 1
fi
echo "✅ Archivo ZIP válido"
echo ""

# Extraer contenido
echo "📂 Extrayendo contenido..."
echo "   Destino: ${EXTRACT_DIR}"
echo ""

# Crear directorio de extracción
mkdir -p "${EXTRACT_DIR}"

# Extraer (mostrar progreso)
unzip -q "${ZIP_FILE}" -d "${EXTRACT_DIR}"

echo "✅ Extracción completada"
echo ""

# Analizar estructura
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Estructura del Proyecto"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Contar archivos y directorios
TOTAL_FILES=$(find "${EXTRACT_DIR}" -type f | wc -l | tr -d ' ')
TOTAL_DIRS=$(find "${EXTRACT_DIR}" -type d | wc -l | tr -d ' ')

echo "   Archivos totales: ${TOTAL_FILES}"
echo "   Directorios: ${TOTAL_DIRS}"
echo ""

# Mostrar estructura de nivel superior
echo "📁 Directorios principales:"
ls -la "${EXTRACT_DIR}" | head -20
echo ""

# Buscar archivos de configuración comunes
echo "🔍 Buscando archivos de configuración..."
echo ""

# PrestaShop específico
if [ -f "${EXTRACT_DIR}/app/config/parameters.php" ] || [ -f "${EXTRACT_DIR}/config/defines.inc.php" ]; then
    echo "✅ Archivos de configuración PrestaShop encontrados"
    find "${EXTRACT_DIR}" -name "parameters.php" -o -name "defines.inc.php" -o -name "settings.inc.php" | head -5
else
    echo "⚠️  No se encontraron archivos de configuración PrestaShop estándar"
fi

# Composer
if [ -f "${EXTRACT_DIR}/composer.json" ]; then
    echo "✅ composer.json encontrado"
    echo "   Versión PHP requerida:"
    grep -A 5 '"php"' "${EXTRACT_DIR}/composer.json" | head -3 || echo "   (no especificado)"
fi

# package.json (si es proyecto Node.js)
if [ -f "${EXTRACT_DIR}/package.json" ]; then
    echo "✅ package.json encontrado"
fi

# .env o archivos de entorno
ENV_FILES=$(find "${EXTRACT_DIR}" -name ".env*" -o -name "*.env" | head -5)
if [ -n "${ENV_FILES}" ]; then
    echo "✅ Archivos de entorno encontrados:"
    echo "${ENV_FILES}" | while read -r env_file; do
        echo "   - ${env_file}"
    done
fi

echo ""

# Buscar base de datos
echo "🔍 Buscando información de base de datos..."
DB_FILES=$(find "${EXTRACT_DIR}" -name "*.sql" -o -name "*database*" -type f | head -10)
if [ -n "${DB_FILES}" ]; then
    echo "✅ Archivos relacionados con base de datos:"
    echo "${DB_FILES}" | while read -r db_file; do
        echo "   - ${db_file}"
    done
else
    echo "   No se encontraron archivos SQL"
fi

echo ""

# Buscar documentación
echo "🔍 Buscando documentación..."
DOC_FILES=$(find "${EXTRACT_DIR}" -name "README*" -o -name "*.md" -o -name "INSTALL*" | head -10)
if [ -n "${DOC_FILES}" ]; then
    echo "✅ Archivos de documentación:"
    echo "${DOC_FILES}" | while read -r doc_file; do
        echo "   - ${doc_file}"
    done
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 Resumen"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "✅ Código extraído en: ${EXTRACT_DIR}"
echo ""
echo "📝 Próximos pasos:"
echo "   1. Revisar estructura: ls -la ${EXTRACT_DIR}"
echo "   2. Identificar tipo de aplicación (PrestaShop, custom, etc.)"
echo "   3. Revisar archivos de configuración"
echo "   4. Identificar dependencias (composer.json, package.json)"
echo "   5. Preparar ambientes QA y UAT"
echo ""

