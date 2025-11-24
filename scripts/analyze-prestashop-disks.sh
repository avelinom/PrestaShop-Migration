#!/bin/bash

# Script para analizar y gestionar discos de PrestaShop en Azure
# Requiere: Azure CLI instalado y autenticado

set -e

echo "=========================================="
echo "Análisis de Discos PrestaShop Azure"
echo "=========================================="

# Configuración
RESOURCE_GROUP="rg-prestashop"
LOCATION="centralus"
QA_DISK="srv-prestashop-qa-osdisk"
UAT_DISK="srv-prestashop-uat"

echo ""
echo "📋 Configuración:"
echo "   Resource Group: ${RESOURCE_GROUP}"
echo "   Location: ${LOCATION}"
echo "   QA Disk: ${QA_DISK}"
echo "   UAT Disk: ${UAT_DISK}"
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

# Verificar Resource Group
echo "🔍 Verificando Resource Group..."
if ! az group show --name "${RESOURCE_GROUP}" &> /dev/null; then
    echo "❌ Resource Group '${RESOURCE_GROUP}' no encontrado"
    exit 1
fi
echo "✅ Resource Group encontrado"
echo ""

# Función para analizar un disco
analyze_disk() {
    local DISK_NAME=$1
    local ENV_NAME=$2
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📀 Disco: ${DISK_NAME} (${ENV_NAME})"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if az disk show --resource-group "${RESOURCE_GROUP}" --name "${DISK_NAME}" &> /dev/null; then
        # Obtener información del disco
        DISK_INFO=$(az disk show \
            --resource-group "${RESOURCE_GROUP}" \
            --name "${DISK_NAME}" \
            --output json)
        
        # Extraer información relevante
        SIZE_GB=$(echo "${DISK_INFO}" | jq -r '.diskSizeGb // .properties.diskSizeGB // "N/A"')
        SKU=$(echo "${DISK_INFO}" | jq -r '.sku.name // .properties.sku.name // "N/A"')
        STATE=$(echo "${DISK_INFO}" | jq -r '.diskState // .properties.diskState // "N/A"')
        OWNER=$(echo "${DISK_INFO}" | jq -r '.managedBy // .properties.managedBy // "N/A"')
        LOCATION=$(echo "${DISK_INFO}" | jq -r '.location // "N/A"')
        
        echo "   Tamaño: ${SIZE_GB} GiB"
        echo "   SKU: ${SKU}"
        echo "   Estado: ${STATE}"
        echo "   Ubicación: ${LOCATION}"
        echo "   Propietario (VM): ${OWNER}"
        echo ""
        
        # Verificar si está asociado a una VM
        if [ "${OWNER}" != "null" ] && [ "${OWNER}" != "N/A" ]; then
            echo "   ⚠️  Este disco está asociado a una VM"
            echo "   VM: ${OWNER}"
        else
            echo "   ✅ Disco disponible (sin VM asociada)"
        fi
        
        # Verificar si hay snapshots
        SNAPSHOTS=$(az snapshot list \
            --resource-group "${RESOURCE_GROUP}" \
            --query "[?sourceUniqueId=='$(echo "${DISK_INFO}" | jq -r '.uniqueId')'].name" \
            --output tsv)
        
        if [ -n "${SNAPSHOTS}" ]; then
            echo "   📸 Snapshots encontrados:"
            echo "${SNAPSHOTS}" | while read -r snap; do
                echo "      - ${snap}"
            done
        else
            echo "   📸 No hay snapshots de este disco"
        fi
        
    else
        echo "   ❌ Disco no encontrado"
    fi
    echo ""
}

# Analizar discos QA y UAT
analyze_disk "${QA_DISK}" "QA"
analyze_disk "${UAT_DISK}" "UAT"

# Listar todos los discos relacionados con PrestaShop
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Todos los discos en ${RESOURCE_GROUP}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
az disk list \
    --resource-group "${RESOURCE_GROUP}" \
    --query "[].{Name:name, Size:diskSizeGb, SKU:sku.name, State:diskState, Owner:managedBy}" \
    --output table

echo ""
echo "💡 Opciones disponibles:"
echo ""
echo "1. Crear snapshot de un disco:"
echo "   az snapshot create \\"
echo "     --resource-group ${RESOURCE_GROUP} \\"
echo "     --name snapshot-${QA_DISK}-$(date +%Y%m%d) \\"
echo "     --source ${QA_DISK}"
echo ""
echo "2. Crear VM y asociar disco:"
echo "   az vm create \\"
echo "     --resource-group ${RESOURCE_GROUP} \\"
echo "     --name srv-prestashop-qa \\"
echo "     --attach-os-disk ${QA_DISK} \\"
echo "     --os-type Linux \\"
echo "     --location ${LOCATION}"
echo ""
echo "3. Exportar disco como VHD (requiere acceso temporal):"
echo "   az disk grant-access \\"
echo "     --resource-group ${RESOURCE_GROUP} \\"
echo "     --name ${QA_DISK} \\"
echo "     --duration-in-seconds 3600 \\"
echo "     --access-level Read"
echo ""

