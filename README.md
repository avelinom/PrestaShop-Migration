# Migración PrestaShop - HECHO A MANO ONLINE

Proyecto de migración de ambientes QA y UAT de PrestaShop desde Azure.

## 📁 Estructura

```
PrestaShop-Migration/
├── README.md                          # Este archivo
├── MIGRACION_PRESTASHOP_AZURE.md      # Plan detallado de migración
├── MIGRACION_PRESTASHOP_RESUMEN.md    # Resumen ejecutivo
├── MIGRACION_REPOSITORIO_GIT.md       # Guía de migración de repositorio Git
├── CLOUDSHELL_INSTRUCTIONS.md         # Instrucciones para Azure Cloud Shell
└── scripts/
    ├── download-prestashop-artifacts.sh           # Descarga código desde Azure
    ├── download-prestashop-artifacts-cloudshell.sh # Versión optimizada Cloud Shell
    ├── download-prestashop-sas-url.sh             # Genera URL SAS para descarga
    ├── analyze-prestashop-disks.sh                # Analiza discos en Azure
    ├── extract-prestashop-code.sh                 # Extrae y analiza código
    ├── migrate-git-repository.sh                  # Migra repositorio Git completo
    └── validate-migration.sh                      # Valida que la migración fue exitosa
```

## 🚀 Inicio Rápido

### Opción A: Ejecutar en Azure Cloud Shell (Recomendado)

1. **Abrir Azure Cloud Shell**:
   - Ve a https://portal.azure.com
   - Click en el icono `>_` (Cloud Shell) en la barra superior
   - Selecciona **Bash**

2. **Subir scripts** o crear directamente (ver `CLOUDSHELL_INSTRUCTIONS.md`)

3. **Ejecutar scripts**:
   ```bash
   # Descargar código
   ./download-prestashop-artifacts-cloudshell.sh
   
   # Analizar discos
   ./analyze-prestashop-disks.sh
   
   # Migrar repositorio Git (si code.zip contiene un repo Git)
   ./migrate-git-repository.sh
   ```

### Opción B: Ejecutar Localmente

1. **Instalar Azure CLI** (si no está instalado):
   ```bash
   brew install azure-cli
   ```

2. **Autenticarse en Azure**:
   ```bash
   az login --username admin@hamoonline.onmicrosoft.com
   ```

3. **Ejecutar scripts en orden**:
   ```bash
   cd /Users/amiguelez/GitHub/PrestaShop-Migration
   ./scripts/download-prestashop-artifacts.sh
   ./scripts/analyze-prestashop-disks.sh
   ./scripts/extract-prestashop-code.sh
   ```

## 📋 Información del Proyecto

- **Cliente**: HECHO A MANO ONLINE (hamoonline.onmicrosoft.com)
- **Resource Group**: `rg-prestashop`
- **Storage Account**: `hamoonlinebackup`
- **Región**: Central US
- **Repositorio recomendado**: Azure Repos (ver `CREAR_REPOSITORIO_AZURE.md`)

## 📚 Documentación

- **`MIGRACION_PRESTASHOP_RESUMEN.md`** - Resumen ejecutivo
- **`MIGRACION_PRESTASHOP_AZURE.md`** - Plan completo de migración
- **`MIGRACION_REPOSITORIO_GIT.md`** - Guía de migración de repositorio Git
- **`VALIDACION_MIGRACION.md`** - Guía para validar que la migración fue exitosa
- **`CREAR_REPOSITORIO_AZURE.md`** - Guía paso a paso para crear repo en Azure Repos
- **`ACCESO_AZURE_DEVOPS.md`** - Solución de problemas de acceso a Azure DevOps
- **`CLOUDSHELL_INSTRUCTIONS.md`** - Instrucciones para usar Azure Cloud Shell

