#!/bin/bash

# Script para descargar artefactos de PrestaShop desde Azure Blob Storage
# Requiere: Azure CLI instalado y autenticado

set -e

echo "=========================================="
echo "Descarga de Artefactos PrestaShop"
echo "=========================================="

# Configuración
STORAGE_ACCOUNT="hamoonlinebackup"
CONTAINER_NAME="artifacts"
BLOB_NAME="code.zip"
OUTPUT_DIR="$(pwd)/prestashop-migration"
OUTPUT_FILE="${OUTPUT_DIR}/${BLOB_NAME}"

# Crear directorio de salida
mkdir -p "${OUTPUT_DIR}"

echo ""
echo "📋 Configuración:"
echo "   Storage Account: ${STORAGE_ACCOUNT}"
echo "   Container: ${CONTAINER_NAME}"
echo "   Blob: ${BLOB_NAME}"
echo "   Output: ${OUTPUT_FILE}"
echo ""

# Verificar si Azure CLI está instalado
if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI no está instalado."
    echo "   Instalar con: brew install azure-cli"
    exit 1
fi

# Verificar autenticación
echo "🔐 Verificando autenticación..."
if ! az account show &> /dev/null; then
    echo "⚠️  No estás autenticado en Azure CLI"
    echo "   Ejecutando: az login"
    az login
fi

# Mostrar cuenta actual
CURRENT_ACCOUNT=$(az account show --query user.name -o tsv)
echo "✅ Autenticado como: ${CURRENT_ACCOUNT}"
echo ""

# Verificar que la cuenta sea la correcta
if [[ ! "${CURRENT_ACCOUNT}" == *"hamoonline"* ]] && [[ ! "${CURRENT_ACCOUNT}" == *"admin@hamoonline"* ]]; then
    echo "⚠️  ADVERTENCIA: La cuenta actual no parece ser admin@hamoonline.onmicrosoft.com"
    echo "   ¿Deseas continuar? (s/n)"
    read -r response
    if [[ ! "${response}" =~ ^[Ss]$ ]]; then
        echo "   Ejecuta: az login --username admin@hamoonline.onmicrosoft.com"
        exit 1
    fi
fi

# Verificar que el storage account existe
echo "🔍 Verificando Storage Account..."
if ! az storage account show --name "${STORAGE_ACCOUNT}" &> /dev/null; then
    echo "❌ Storage Account '${STORAGE_ACCOUNT}' no encontrado o sin acceso"
    exit 1
fi
echo "✅ Storage Account encontrado"

# Obtener connection string o usar autenticación con Azure AD
echo ""
echo "📥 Descargando ${BLOB_NAME}..."
echo "   Tamaño esperado: ~1.45 GiB"
echo "   Esto puede tomar varios minutos..."
echo ""

# Método 1: Usar Azure CLI con autenticación Azure AD (recomendado)
az storage blob download \
    --account-name "${STORAGE_ACCOUNT}" \
    --container-name "${CONTAINER_NAME}" \
    --name "${BLOB_NAME}" \
    --file "${OUTPUT_FILE}" \
    --auth-mode login \
    --no-progress

# Verificar descarga
if [ -f "${OUTPUT_FILE}" ]; then
    FILE_SIZE=$(du -h "${OUTPUT_FILE}" | cut -f1)
    echo ""
    echo "✅ Descarga completada exitosamente!"
    echo "   Archivo: ${OUTPUT_FILE}"
    echo "   Tamaño: ${FILE_SIZE}"
    echo ""
    
    # Verificar integridad básica
    if unzip -t "${OUTPUT_FILE}" &> /dev/null; then
        echo "✅ Archivo ZIP válido"
    else
        echo "⚠️  ADVERTENCIA: El archivo ZIP podría estar corrupto"
    fi
    
    echo ""
    echo "📂 Próximos pasos:"
    echo "   1. Extraer: unzip ${OUTPUT_FILE} -d ${OUTPUT_DIR}/source"
    echo "   2. Revisar estructura: ls -la ${OUTPUT_DIR}/source"
    echo "   3. Continuar con la migración según el plan"
else
    echo "❌ Error: La descarga falló"
    exit 1
fi

