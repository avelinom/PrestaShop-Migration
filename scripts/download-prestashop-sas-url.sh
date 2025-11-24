#!/bin/bash

# Script para generar URL SAS de descarga (no requiere permisos de Blob Data)
# Útil cuando no tienes roles de Storage Blob Data

set -e

echo "=========================================="
echo "Generar URL de Descarga PrestaShop"
echo "=========================================="

# Configuración
STORAGE_ACCOUNT="hamoonlinebackup"
CONTAINER_NAME="artifacts"
BLOB_NAME="code.zip"
RESOURCE_GROUP="rg-prestashop"
EXPIRY_HOURS=24

echo ""
echo "🔑 Generando URL SAS para descarga..."
echo "   Storage Account: ${STORAGE_ACCOUNT}"
echo "   Blob: ${BLOB_NAME}"
echo "   Expira en: ${EXPIRY_HOURS} horas"
echo ""

# Verificar autenticación
if ! az account show &> /dev/null; then
    echo "❌ No estás autenticado en Azure CLI"
    exit 1
fi

# Obtener access key del storage account
echo "📥 Obteniendo access key del Storage Account..."
STORAGE_KEY=$(az storage account keys list \
    --account-name "${STORAGE_ACCOUNT}" \
    --resource-group "${RESOURCE_GROUP}" \
    --query "[0].value" \
    --output tsv)

if [ -z "${STORAGE_KEY}" ]; then
    echo "❌ No se pudo obtener access key"
    echo "   Verifica que tengas permisos en el Storage Account"
    exit 1
fi

echo "✅ Access key obtenido"
echo ""

# Calcular fecha de expiración
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    EXPIRY=$(date -u -v+${EXPIRY_HOURS}H +%Y-%m-%dT%H:%MZ)
else
    # Linux
    EXPIRY=$(date -u -d "${EXPIRY_HOURS} hours" +%Y-%m-%dT%H:%MZ)
fi

# Generar SAS token
echo "🔐 Generando token SAS..."
SAS_TOKEN=$(az storage blob generate-sas \
    --account-name "${STORAGE_ACCOUNT}" \
    --container-name "${CONTAINER_NAME}" \
    --name "${BLOB_NAME}" \
    --permissions r \
    --expiry "${EXPIRY}" \
    --account-key "${STORAGE_KEY}" \
    --output tsv)

if [ -z "${SAS_TOKEN}" ]; then
    echo "❌ Error al generar token SAS"
    exit 1
fi

# Construir URL completa
FULL_URL="https://${STORAGE_ACCOUNT}.blob.core.windows.net/${CONTAINER_NAME}/${BLOB_NAME}?${SAS_TOKEN}"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ URL de Descarga Generada"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "URL (válida por ${EXPIRY_HOURS} horas):"
echo "${FULL_URL}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📥 Opciones de Descarga:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. Descargar en Cloud Shell:"
echo "   curl -o code.zip '${FULL_URL}'"
echo ""
echo "2. Descargar desde tu máquina local:"
echo "   curl -o code.zip '${FULL_URL}'"
echo ""
echo "3. Abrir en navegador (click derecho > Guardar como):"
echo "   ${FULL_URL}"
echo ""
echo "4. Usar wget:"
echo "   wget -O code.zip '${FULL_URL}'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "⚠️  IMPORTANTE:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "   - Esta URL expira en ${EXPIRY_HOURS} horas"
echo "   - No compartas esta URL públicamente"
echo "   - Guarda el archivo descargado en un lugar seguro"
echo ""








