#!/bin/bash

# Script optimizado para Azure Cloud Shell
# Descarga artefactos de PrestaShop desde Azure Blob Storage

set -e

echo "=========================================="
echo "Descarga de Artefactos PrestaShop"
echo "Azure Cloud Shell - Optimizado"
echo "=========================================="

# Configuración
STORAGE_ACCOUNT="hamoonlinebackup"
CONTAINER_NAME="artifacts"
BLOB_NAME="code.zip"
RESOURCE_GROUP="rg-prestashop"
OUTPUT_DIR="./prestashop-migration"
OUTPUT_FILE="${OUTPUT_DIR}/${BLOB_NAME}"

# Verificar espacio disponible en Cloud Shell
AVAILABLE_SPACE_RAW=$(df -m ~ | awk 'NR==2 {print $4}')
AVAILABLE_SPACE_GB=$((AVAILABLE_SPACE_RAW / 1024))
echo ""
echo "📊 Espacio disponible en Cloud Shell: ~${AVAILABLE_SPACE_GB} GB"
echo "📦 Tamaño del archivo: ~1.45 GB"
echo ""

if [ "${AVAILABLE_SPACE_GB}" -lt 2 ]; then
    echo "⚠️  ADVERTENCIA: Espacio limitado en Cloud Shell"
    echo "   Considera descargar directamente desde Portal o usar azcopy"
    echo ""
    read -p "¿Continuar de todas formas? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        echo "Generando URL SAS para descarga externa..."
        SAS_URL=$(az storage blob generate-sas \
            --account-name "${STORAGE_ACCOUNT}" \
            --container-name "${CONTAINER_NAME}" \
            --name "${BLOB_NAME}" \
            --permissions r \
            --expiry $(date -u -d '24 hours' +%Y-%m-%dT%H:%MZ) \
            --auth-mode login \
            --output tsv)
        
        FULL_URL="https://${STORAGE_ACCOUNT}.blob.core.windows.net/${CONTAINER_NAME}/${BLOB_NAME}?${SAS_URL}"
        echo ""
        echo "✅ URL de descarga generada (válida por 24 horas):"
        echo "${FULL_URL}"
        echo ""
        echo "Usa esta URL para descargar desde tu máquina local o navegador"
        exit 0
    fi
fi

# Verificar autenticación
echo "🔐 Verificando autenticación..."
if ! az account show &> /dev/null; then
    echo "❌ No estás autenticado en Azure CLI"
    echo "   En Cloud Shell, la autenticación debería ser automática"
    exit 1
fi

CURRENT_ACCOUNT=$(az account show --query user.name -o tsv)
echo "✅ Autenticado como: ${CURRENT_ACCOUNT}"
echo ""

# Verificar subscription correcta
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
EXPECTED_SUB="6d131fc2-223a-4fca-b61a-6534f9d98745"

if [ "${SUBSCRIPTION_ID}" != "${EXPECTED_SUB}" ]; then
    echo "⚠️  Subscription actual: ${SUBSCRIPTION_ID}"
    echo "   Subscription esperada: ${EXPECTED_SUB}"
    echo "   Cambiando subscription..."
    az account set --subscription "${EXPECTED_SUB}"
    echo "✅ Subscription cambiada"
    echo ""
fi

# Verificar que el storage account existe
echo "🔍 Verificando Storage Account..."
if ! az storage account show --name "${STORAGE_ACCOUNT}" &> /dev/null; then
    echo "❌ Storage Account '${STORAGE_ACCOUNT}' no encontrado o sin acceso"
    exit 1
fi
echo "✅ Storage Account encontrado"
echo ""

# Crear directorio de salida
mkdir -p "${OUTPUT_DIR}"

# Descargar archivo
echo "📥 Descargando ${BLOB_NAME}..."
echo "   Esto puede tomar varios minutos (1.45 GB)..."
echo ""

# Intentar primero con auth-mode login, si falla usar key
echo "   Intentando descarga con autenticación Azure AD..."
if az storage blob download \
    --account-name "${STORAGE_ACCOUNT}" \
    --container-name "${CONTAINER_NAME}" \
    --name "${BLOB_NAME}" \
    --file "${OUTPUT_FILE}" \
    --auth-mode login 2>/dev/null; then
    echo "   ✅ Descarga exitosa con Azure AD"
else
    echo "   ⚠️  Azure AD falló, intentando con access key..."
    # Obtener access key del storage account
    STORAGE_KEY=$(az storage account keys list \
        --account-name "${STORAGE_ACCOUNT}" \
        --resource-group "${RESOURCE_GROUP}" \
        --query "[0].value" \
        --output tsv)
    
    if [ -z "${STORAGE_KEY}" ]; then
        echo "   ❌ No se pudo obtener access key"
        echo ""
        echo "   🔄 Generando URL SAS como alternativa..."
        # Generar URL SAS
        SAS_TOKEN=$(az storage blob generate-sas \
            --account-name "${STORAGE_ACCOUNT}" \
            --container-name "${CONTAINER_NAME}" \
            --name "${BLOB_NAME}" \
            --permissions r \
            --expiry $(date -u -d '24 hours' +%Y-%m-%dT%H:%MZ) \
            --account-key "${STORAGE_KEY}" \
            --output tsv 2>/dev/null || \
            az storage blob generate-sas \
            --account-name "${STORAGE_ACCOUNT}" \
            --container-name "${CONTAINER_NAME}" \
            --name "${BLOB_NAME}" \
            --permissions r \
            --expiry $(date -u -d '24 hours' +%Y-%m-%dT%H:%MZ) \
            --auth-mode login \
            --output tsv)
        
        if [ -n "${SAS_TOKEN}" ]; then
            FULL_URL="https://${STORAGE_ACCOUNT}.blob.core.windows.net/${CONTAINER_NAME}/${BLOB_NAME}?${SAS_TOKEN}"
            echo ""
            echo "   ✅ URL de descarga generada (válida por 24 horas):"
            echo "   ${FULL_URL}"
            echo ""
            echo "   Usa esta URL para descargar desde tu máquina local o navegador"
            echo "   O ejecuta: curl -o ${OUTPUT_FILE} '${FULL_URL}'"
            exit 0
        fi
    else
        # Intentar descarga con key
        az storage blob download \
            --account-name "${STORAGE_ACCOUNT}" \
            --container-name "${CONTAINER_NAME}" \
            --name "${BLOB_NAME}" \
            --file "${OUTPUT_FILE}" \
            --account-key "${STORAGE_KEY}" \
            --auth-mode key
        
        if [ $? -eq 0 ]; then
            echo "   ✅ Descarga exitosa con access key"
        else
            echo "   ❌ Error en la descarga"
            exit 1
        fi
    fi
fi

# Verificar descarga
if [ -f "${OUTPUT_FILE}" ]; then
    FILE_SIZE=$(du -h "${OUTPUT_FILE}" | cut -f1)
    echo ""
    echo "✅ Descarga completada exitosamente!"
    echo "   Archivo: ${OUTPUT_FILE}"
    echo "   Tamaño: ${FILE_SIZE}"
    echo ""
    
    # Verificar integridad básica
    if command -v unzip &> /dev/null; then
        if unzip -t "${OUTPUT_FILE}" &> /dev/null; then
            echo "✅ Archivo ZIP válido"
        else
            echo "⚠️  ADVERTENCIA: El archivo ZIP podría estar corrupto"
        fi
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

