# Crear Repositorio en Azure Repos - Guía Rápida

## 🎯 Pasos para Crear Repositorio Vacío en Azure DevOps

### Paso 1: Acceder a Azure DevOps

**⚠️ IMPORTANTE**: Azure DevOps es diferente del Portal de Azure

**Si te redirige al Portal de Azure**, ver la guía completa: `ACCESO_AZURE_DEVOPS.md`

**Métodos de acceso:**

1. **Desde Portal de Azure** (Recomendado si tienes problemas):
   - Ve a https://portal.azure.com
   - Busca **"Azure DevOps"** en la barra de búsqueda superior
   - Click en **"Azure DevOps organizations"**
   - O busca en **"All services"** > **"Azure DevOps"**

2. **Acceso directo**:
   - Ve a **https://dev.azure.com**
   - Si te redirige, intenta: **https://aex.dev.azure.com**

3. **Si es tu primera vez en Azure DevOps:**
   - Verás opción para **"Create organization"** o **"Start free"**
   - Click en ella
   - Nombre sugerido: `hamoonline` (debe ser único globalmente)
   - Región: **Central US** (misma que tus recursos)
   - Click en **Continue**

4. **Si ya tienes una organización:**
   - Selecciónala de la lista
   - O ve directamente a: `https://dev.azure.com/{tu-organizacion}`

5. Inicia sesión con: `admin@hamoonline.onmicrosoft.com`

### Paso 2: Crear Organización (si no existe)

**Si es tu primera vez**, verás una pantalla para crear organización:

1. **Nombre de la organización**: 
   - Sugerido: `hamoonline` o `hamoonline-online`
   - Debe ser único globalmente
   - Solo letras, números y guiones

2. **Región**: 
   - Elige la más cercana (ej: **Central US** - misma que tus recursos)

3. **Verificación**:
   - Acepta términos y condiciones
   - Click en **Continue** o **Create**

4. **Listo**: Serás redirigido a tu nueva organización

**Si ya tienes una organización**, simplemente selecciónala de la lista.

### Paso 3: Crear o Seleccionar Proyecto

1. Click en **"New project"** o selecciona uno existente
2. Nombre sugerido: `PrestaShop` o `PrestaShop-Migration`
3. Descripción: "Repositorio para migración de PrestaShop"
4. Visibilidad: **Private** (recomendado)
5. Click en **Create**

### Paso 4: Crear Repositorio

1. Una vez en el proyecto, ve a **Repos** (menú lateral izquierdo)
2. Si ya hay un repositorio, puedes:
   - Usarlo (si está vacío)
   - O crear uno nuevo: Click en el dropdown del repositorio > **New repository**
3. Nombre del repositorio: `prestashop` o `prestashop-migration`
4. **⚠️ IMPORTANTE**: 
   - ❌ NO marques "Add a README"
   - ❌ NO marques "Add .gitignore"
   - ❌ NO marques "Add a license"
5. Click en **Create**

### Paso 5: Obtener la URL

Una vez creado, la URL será:
```
https://dev.azure.com/{Organizacion}/{Proyecto}/_git/{Repositorio}
```

**Ejemplo:**
```
https://dev.azure.com/hamoonline/PrestaShop/_git/prestashop
```

### Paso 6: Verificar que está Vacío

1. Ve a **Repos** > **Files**
2. Debe mostrar: "No files in this repository"
3. ✅ Listo para recibir la migración

---

## 🔐 Configurar Autenticación (Opcional pero Recomendado)

### Crear Personal Access Token (PAT)

1. Click en tu perfil (esquina superior derecha)
2. **Security** > **Personal access tokens**
3. **New Token**
4. Configuración:
   - **Name**: `PrestaShop Migration`
   - **Organization**: Tu organización
   - **Expiration**: 90 días (o según necesites)
   - **Scopes**: 
     - ✅ **Code (read & write)**
5. Click en **Create**
6. **⚠️ IMPORTANTE**: Copia el token inmediatamente (solo se muestra una vez)

### Usar el PAT

Cuando `git push` te pida credenciales:
- **Username**: Cualquier cosa (no se usa realmente)
- **Password**: El PAT que copiaste

O configurar en la URL:
```bash
git push --mirror https://<PAT>@dev.azure.com/hamoonline/PrestaShop/_git/prestashop
```

---

## ✅ Checklist Pre-Migración

Antes de ejecutar el script de migración, verifica:

- [ ] Repositorio creado en Azure Repos
- [ ] Repositorio está completamente vacío (sin README, sin .gitignore)
- [ ] Tienes permisos de **Contribute** o **Maintainer** en el repositorio
- [ ] Tienes la URL completa del repositorio
- [ ] (Opcional) PAT creado para autenticación

---

## 📝 Notas

- El repositorio puede estar en cualquier proyecto de Azure DevOps
- Puedes crear múltiples repositorios en el mismo proyecto
- El nombre del repositorio puede ser diferente al nombre del proyecto
- Una vez migrado, puedes agregar README, .gitignore, etc.

---

**Listo para migrar**: Una vez completados estos pasos, ejecuta `./migrate-git-repository.sh`

