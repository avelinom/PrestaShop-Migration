# Ejecutar Scripts en Azure Cloud Shell

Azure Cloud Shell es ideal para ejecutar estos scripts porque:
- ✅ Ya está autenticado con tu cuenta de Azure
- ✅ Azure CLI preinstalado y configurado
- ✅ Acceso directo a recursos de Azure
- ✅ No requiere instalación local

---

## 🚀 Opción 1: Subir Scripts a Cloud Shell

### Paso 1: Abrir Cloud Shell
1. Ve a https://portal.azure.com
2. Click en el icono `>_` (Cloud Shell) en la barra superior
3. Selecciona **Bash** (recomendado) o PowerShell

### Paso 2: Subir Scripts
1. En Cloud Shell, click en el icono de **Upload/Download files** (☁️)
2. Selecciona **Upload**
3. Sube los 3 scripts desde tu máquina local:
   - `scripts/download-prestashop-artifacts.sh`
   - `scripts/analyze-prestashop-disks.sh`
   - `scripts/extract-prestashop-code.sh`

### Paso 3: Dar Permisos de Ejecución
```bash
chmod +x download-prestashop-artifacts.sh
chmod +x analyze-prestashop-disks.sh
chmod +x extract-prestashop-code.sh
```

### Paso 4: Ejecutar Scripts
```bash
# 1. Analizar discos primero (más rápido)
./analyze-prestashop-disks.sh

# 2. Descargar código
./download-prestashop-artifacts.sh

# 3. Extraer y analizar código
./extract-prestashop-code.sh
```

---

## 🚀 Opción 2: Crear Scripts Directamente en Cloud Shell

### Crear Script de Descarga
```bash
cat > download-prestashop-artifacts.sh << 'EOF'
#!/bin/bash
# Script para descargar artefactos de PrestaShop desde Azure Blob Storage
set -e

STORAGE_ACCOUNT="hamoonlinebackup"
CONTAINER_NAME="artifacts"
BLOB_NAME="code.zip"
OUTPUT_DIR="./prestashop-migration"
OUTPUT_FILE="${OUTPUT_DIR}/${BLOB_NAME}"

mkdir -p "${OUTPUT_DIR}"

echo "Descargando ${BLOB_NAME}..."
az storage blob download \
    --account-name "${STORAGE_ACCOUNT}" \
    --container-name "${CONTAINER_NAME}" \
    --name "${BLOB_NAME}" \
    --file "${OUTPUT_FILE}" \
    --auth-mode login \
    --no-progress

if [ -f "${OUTPUT_FILE}" ]; then
    FILE_SIZE=$(du -h "${OUTPUT_FILE}" | cut -f1)
    echo "✅ Descarga completada: ${OUTPUT_FILE} (${FILE_SIZE})"
else
    echo "❌ Error en la descarga"
    exit 1
fi
EOF

chmod +x download-prestashop-artifacts.sh
```

### Crear Script de Análisis de Discos
```bash
cat > analyze-prestashop-disks.sh << 'EOF'
#!/bin/bash
# Script para analizar discos de PrestaShop en Azure
set -e

RESOURCE_GROUP="rg-prestashop"
QA_DISK="srv-prestashop-qa-osdisk"
UAT_DISK="srv-prestashop-uat"

echo "Analizando discos PrestaShop..."
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📀 Disco QA: ${QA_DISK}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
az disk show \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${QA_DISK}" \
    --query "{Name:name, Size:diskSizeGb, SKU:sku.name, State:diskState, Owner:managedBy}" \
    --output table

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📀 Disco UAT: ${UAT_DISK}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
az disk show \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${UAT_DISK}" \
    --query "{Name:name, Size:diskSizeGb, SKU:sku.name, State:diskState, Owner:managedBy}" \
    --output table

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Todos los discos en ${RESOURCE_GROUP}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
az disk list \
    --resource-group "${RESOURCE_GROUP}" \
    --query "[].{Name:name, Size:diskSizeGb, SKU:sku.name, State:diskState, Owner:managedBy}" \
    --output table
EOF

chmod +x analyze-prestashop-disks.sh
```

---

## ⚠️ Consideraciones Importantes para Cloud Shell

### 1. Espacio de Almacenamiento
- Cloud Shell tiene **5 GB de almacenamiento persistente**
- El archivo `code.zip` es de **1.45 GiB**
- Después de extraer, necesitarás ~3-4 GB adicionales
- **Recomendación**: Descarga directamente a Azure Storage o descarga el ZIP y extráelo localmente

### 2. Tiempo de Sesión
- Cloud Shell se desconecta después de 20 minutos de inactividad
- Para descargas largas, considera usar `nohup` o ejecutar en background

### 3. Descarga Directa a Azure Storage (Recomendado)
En lugar de descargar a Cloud Shell, puedes:
- Descargar directamente a un contenedor de Storage
- O usar `azcopy` para transferencias más rápidas

---

## 🎯 Método Recomendado: Descarga Directa a Storage

```bash
# Crear un contenedor temporal para la descarga
az storage container create \
    --account-name hamoonlinebackup \
    --name prestashop-downloads \
    --auth-mode login

# Copiar blob a otro contenedor (o descargar directamente)
az storage blob download \
    --account-name hamoonlinebackup \
    --container-name artifacts \
    --name code.zip \
    --file ./code.zip \
    --auth-mode login

# O mejor: generar URL SAS para descarga directa
az storage blob generate-sas \
    --account-name hamoonlinebackup \
    --container-name artifacts \
    --name code.zip \
    --permissions r \
    --expiry $(date -u -d '1 hour' +%Y-%m-%dT%H:%MZ) \
    --auth-mode login \
    --output tsv
```

---

## 📥 Alternativa: Descargar desde Portal

Si Cloud Shell tiene limitaciones de espacio:

1. **Generar URL SAS** en Cloud Shell:
```bash
az storage blob generate-sas \
    --account-name hamoonlinebackup \
    --container-name artifacts \
    --name code.zip \
    --permissions r \
    --expiry $(date -u -d '24 hours' +%Y-%m-%dT%H:%MZ) \
    --auth-mode login \
    --output tsv
```

2. **Usar la URL** para descargar desde tu máquina local o desde Azure Portal directamente

---

## 🔧 Comandos Útiles en Cloud Shell

```bash
# Ver espacio disponible
df -h ~

# Ver archivos descargados
ls -lh prestashop-migration/

# Verificar autenticación
az account show

# Cambiar subscription si es necesario
az account set --subscription "6d131fc2-223a-4fca-b61a-6534f9d98745"

# Verificar acceso a storage
az storage account show --name hamoonlinebackup
```

---

## ✅ Ventajas de Cloud Shell

1. **Sin instalación**: Azure CLI ya está disponible
2. **Autenticación automática**: Ya estás logueado
3. **Acceso directo**: Sin problemas de firewall
4. **Múltiples sesiones**: Puedes tener varias pestañas abiertas

---

## 📝 Notas Finales

- Los scripts funcionan igual en Cloud Shell que localmente
- Solo necesitas ajustar las rutas si usas almacenamiento persistente
- Para archivos grandes, considera descargar directamente desde Portal o usar `azcopy`








