# Migración PrestaShop desde Azure - Plan de Ejecución

**Fecha**: Noviembre 2025  
**Proyecto**: PrestaShop - Ambientes QA y UAT  
**Cliente**: HECHO A MANO ONLINE (hamoonline.onmicrosoft.com)

---

## 📋 Información de Acceso

### Credenciales Azure
- **Usuario Admin**: `admin@hamoonline.onmicrosoft.com`
- **Subscription ID**: `6d131fc2-223a-4fca-b61a-6534f9d98745`
- **Resource Group**: `rg-prestashop`
- **Storage Account**: `hamoonlinebackup`
- **Región**: Central US

### Enlaces de Acceso
1. **Blob Storage - Contenedor artifacts**:
   ```
   https://portal.azure.com/#view/Microsoft_Azure_Storage/ContainerMenuBlade/~/overview/storageAccountId/%2Fsubscriptions%2F6d131fc2-223a-4fca-b61a-6534f9d98745%2FresourceGroups%2Frg-prestashop%2Fproviders%2FMicrosoft.Storage%2FstorageAccounts%2Fhamoonlinebackup/path/artifacts/etag/%220x8DE1E5FAB0CDC79%22/defaultId//publicAccessVal/None
   ```

2. **Azure Disks - Visualización**:
   ```
   https://portal.azure.com/#view/Microsoft_Azure_StorageHub/StorageHub.MenuView/~/DisksBrowse
   ```

---

## 🎯 Objetivos de la Migración

1. **Descargar artefactos de código fuente** desde Azure Blob Storage
2. **Identificar y preparar discos** para ambientes QA y UAT
3. **Levantar ambientes QA y UAT** en infraestructura local o nueva
4. **Validar funcionamiento** de ambos ambientes

---

## 📦 FASE 1: Descarga de Artefactos

### Archivo Identificado
- **Nombre**: `code.zip`
- **Ubicación**: Contenedor `artifacts` en Storage Account `hamoonlinebackup`
- **Tamaño**: 1.45 GiB
- **Última modificación**: 11/7/2025, 6:45:24 PM
- **Tipo**: Block blob
- **Tier**: Cool (Inferred)

### Métodos de Descarga

#### Opción 1: Azure Portal (Manual)
1. Acceder con `admin@hamoonline.onmicrosoft.com`
2. Navegar al contenedor `artifacts`
3. Seleccionar `code.zip`
4. Click en "Download"

#### Opción 2: Azure CLI
```bash
# Login
az login --username admin@hamoonline.onmicrosoft.com

# Descargar blob
az storage blob download \
  --account-name hamoonlinebackup \
  --container-name artifacts \
  --name code.zip \
  --file ./code.zip
```

#### Opción 3: Azure Storage Explorer
- Instalar Azure Storage Explorer
- Conectar con cuenta `admin@hamoonline.onmicrosoft.com`
- Navegar a `hamoonlinebackup` > `artifacts` > `code.zip`
- Descargar

### Verificación Post-Descarga
```bash
# Verificar integridad del archivo
ls -lh code.zip
# Debe mostrar ~1.45 GiB

# Verificar contenido (sin extraer)
unzip -l code.zip | head -20
```

---

## 💾 FASE 2: Análisis de Discos Azure

### Discos Identificados (según screenshots)

#### Discos para QA
- **Nombre**: `srv-prestashop-qa-osdisk`
- **Tipo**: Premium SSD LRS
- **Tamaño**: 30 GiB
- **Resource Group**: `rg-prestashop`
- **Location**: Central US
- **Owner**: - (sin VM asociada actualmente)

#### Discos para UAT
- **Nombre**: `srv-prestashop-uat`
- **Tipo**: Premium SSD LRS
- **Tamaño**: 30 GiB
- **Resource Group**: `rg-prestashop`
- **Location**: Central US
- **Owner**: - (sin VM asociada actualmente)

#### Otros Discos (Referencia)
- `srv-prestashop-backup` (30 GiB, Premium SSD)
- `srv-prestashop-backup-disk` (30 GiB, Premium SSD)
- `srv-prestashop-OsDisk_1_ca3c62c572ab481fb` (30 GiB, asociado a `srv-prestashop-webap`)
- `srv-prestashop-OsDisk_1_ca3c62c572ab481fbx` (30 GiB)
- `vm-bridge_OsDisk_1_7c8f74b12ade40358930` (30 GiB, Standard HDD, asociado a `vm-bridge`)

### Acciones Requeridas

#### 2.1 Crear VMs para QA y UAT
```bash
# Opción A: Crear nuevas VMs y asociar discos
az vm create \
  --resource-group rg-prestashop \
  --name srv-prestashop-qa \
  --attach-os-disk srv-prestashop-qa-osdisk \
  --os-type Linux \
  --location centralus

az vm create \
  --resource-group rg-prestashop \
  --name srv-prestashop-uat \
  --attach-os-disk srv-prestashop-uat \
  --os-type Linux \
  --location centralus
```

#### 2.2 O Crear Snapshots para Clonación
```bash
# Crear snapshots de los discos
az snapshot create \
  --resource-group rg-prestashop \
  --name snapshot-qa-osdisk \
  --source srv-prestashop-qa-osdisk

az snapshot create \
  --resource-group rg-prestashop \
  --name snapshot-uat \
  --source srv-prestashop-uat
```

#### 2.3 Descargar Discos (si se requiere migración local)
```bash
# Exportar discos como VHD
az disk grant-access \
  --resource-group rg-prestashop \
  --name srv-prestashop-qa-osdisk \
  --duration-in-seconds 3600 \
  --access-level Read

# Descargar usando URL SAS generada
azcopy copy "<SAS_URL>" "./srv-prestashop-qa-osdisk.vhd"
```

---

## 🚀 FASE 3: Levantamiento de Ambientes

### 3.1 Preparación del Código Fuente

```bash
# Crear directorio de trabajo
mkdir -p ~/prestashop-migration/{qa,uat}
cd ~/prestashop-migration

# Extraer código fuente
unzip code.zip -d ./source

# Verificar estructura
ls -la ./source/
```

### 3.2 Configuración de Ambiente QA

```bash
cd ~/prestashop-migration/qa

# Copiar código fuente
cp -r ../source/* .

# Configurar variables de entorno
cat > .env << EOF
APP_ENV=qa
DB_HOST=localhost
DB_NAME=prestashop_qa
DB_USER=prestashop_user
DB_PASSWORD=<password>
EOF

# Instalar dependencias (si aplica)
# npm install  # o composer install, según el proyecto
```

### 3.3 Configuración de Ambiente UAT

```bash
cd ~/prestashop-migration/uat

# Copiar código fuente
cp -r ../source/* .

# Configurar variables de entorno
cat > .env << EOF
APP_ENV=uat
DB_HOST=localhost
DB_NAME=prestashop_uat
DB_USER=prestashop_user
DB_PASSWORD=<password>
EOF
```

### 3.4 Restauración de Base de Datos

**Nota**: Si los discos contienen bases de datos, necesitaremos:
1. Montar los discos en VMs
2. Acceder a los datos de MySQL/PostgreSQL
3. Exportar bases de datos
4. Importar en nuevos ambientes

```bash
# Si los discos contienen MySQL
# 1. Montar disco en VM
# 2. Acceder a datos
mysql -u root -p prestashop_qa < backup_qa.sql
mysql -u root -p prestashop_uat < backup_uat.sql
```

---

## ✅ FASE 4: Validación y Testing

### Checklist QA
- [ ] Código fuente extraído correctamente
- [ ] Servidor web funcionando
- [ ] Base de datos conectada
- [ ] Aplicación accesible vía navegador
- [ ] Funcionalidades críticas probadas
- [ ] Logs sin errores críticos

### Checklist UAT
- [ ] Código fuente extraído correctamente
- [ ] Servidor web funcionando
- [ ] Base de datos conectada
- [ ] Aplicación accesible vía navegador
- [ ] Funcionalidades críticas probadas
- [ ] Logs sin errores críticos

---

## 🔧 Herramientas Necesarias

### Azure CLI
```bash
# Instalar Azure CLI
brew install azure-cli  # macOS
# o
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash  # Linux

# Login
az login
```

### Azure Storage Explorer
- Descargar desde: https://azure.microsoft.com/features/storage-explorer/

### Herramientas de Extracción
```bash
# Unzip (macOS/Linux)
unzip code.zip

# 7zip (alternativa)
brew install p7zip  # macOS
```

---

## 📝 Notas Importantes

1. **Acceso**: Solo posible con `admin@hamoonline.onmicrosoft.com`
2. **Tamaño del archivo**: 1.45 GiB - asegurar espacio suficiente
3. **Discos**: Ambos discos (QA y UAT) están disponibles pero sin VM asociada
4. **Región**: Todos los recursos están en Central US
5. **Backups**: Existen discos de backup adicionales disponibles

---

## 🆘 Troubleshooting

### Error: Acceso denegado
- Verificar login con cuenta correcta: `admin@hamoonline.onmicrosoft.com`
- Verificar permisos en subscription

### Error: Disco no disponible
- Verificar que el disco no esté asociado a otra VM
- Verificar que el disco no esté en estado "Attached"

### Error: Descarga lenta
- Usar Azure Storage Explorer con descarga en paralelo
- Verificar conexión de red estable

---

## 📞 Contacto y Soporte

- **Cliente**: HECHO A MANO ONLINE
- **Usuario Admin**: admin@hamoonline.onmicrosoft.com
- **Sesión de apoyo técnico**: Coordinar según necesidad

---

**Próximos Pasos**:
1. ✅ Recibir y analizar archivos adicionales del cliente (screenshots confirmados)
2. ⏳ Descargar `code.zip` desde Azure Blob Storage
3. ⏳ Analizar contenido del código fuente
4. ⏳ Determinar estrategia de levantamiento (VM Azure vs Local)
5. ⏳ Ejecutar migración de ambientes QA y UAT

---

## 🛠️ Scripts Automatizados Creados

Se han creado scripts para facilitar la migración:

### 1. Descarga de Artefactos
```bash
./scripts/download-prestashop-artifacts.sh
```
- Verifica autenticación Azure CLI
- Descarga `code.zip` (1.45 GiB) desde Blob Storage
- Valida integridad del archivo

### 2. Análisis de Discos
```bash
./scripts/analyze-prestashop-disks.sh
```
- Analiza estado de discos QA y UAT
- Verifica asociación con VMs
- Lista todos los discos disponibles
- Muestra opciones para crear snapshots o VMs

### 3. Extracción y Análisis de Código
```bash
./scripts/extract-prestashop-code.sh
```
- Extrae `code.zip` de forma segura
- Analiza estructura del proyecto
- Identifica archivos de configuración
- Busca dependencias y documentación

---

## 📸 Información de las Capturas de Pantalla

### Captura 1: Azure Disks
- **7 discos** identificados en `rg-prestashop`
- **2 discos seleccionados** para migración:
  - `srv-prestashop-qa-osdisk` (30 GiB, Premium SSD)
  - `srv-prestashop-uat` (30 GiB, Premium SSD)
- Ambos discos **sin VM asociada** (disponibles)
- Ubicación: **Central US**

### Captura 2: Blob Storage - Artifacts
- **Contenedor**: `artifacts`
- **Archivo**: `code.zip`
- **Tamaño**: 1.45 GiB
- **Última modificación**: 11/7/2025, 6:45:24 PM
- **Tipo**: Block blob
- **Tier**: Cool (Inferred)
- **Estado**: Disponible para descarga

