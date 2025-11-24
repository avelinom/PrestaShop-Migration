# Migración de Repositorio Git - PrestaShop

**Archivo recibido**: `code.zip` contiene un repositorio Git completo  
**Guía original**: Incluida en el archivo ZIP

---

## 📋 Resumen

El archivo `code.zip` descargado desde Azure Blob Storage contiene un repositorio Git completo (probablemente `HAMO2025.git.zip` o similar) que debe migrarse a un nuevo repositorio Git.

---

## 🎯 Proceso de Migración

### Paso 1: Descomprimir el Archivo

```bash
# En Cloud Shell o localmente
cd ~/prestashop-migration
unzip code.zip
cd HAMO2025.git  # o el nombre que tenga el directorio extraído
```

### Paso 2: Verificar que es un Repositorio Git

```bash
# Verificar estructura
ls -la
# Debe contener: HEAD, config, objects, refs, etc.

# Verificar ramas
git branch -a

# Verificar commits
git log --oneline | head -10
```

### Paso 3: Crear Repositorio Vacío en Azure Repos (Recomendado)

**🎯 Recomendación: Azure Repos** (ya estás usando Azure para infraestructura)

**Ventajas:**
- ✅ Todo en un solo lugar (Azure)
- ✅ Integración con Azure AD (mismo login)
- ✅ Sin costo adicional
- ✅ Fácil integración con CI/CD futuro

**Crear repositorio en Azure DevOps:**

1. Ve a https://dev.azure.com
2. Selecciona tu organización (ej: `hamoonline`)
3. Crea o selecciona un proyecto (ej: `PrestaShop`)
4. Ve a **Repos** > **Files**
5. Click en **"Create repository"** o **"New repository"**
6. Nombre sugerido: `prestashop` o `prestashop-migration`
7. **IMPORTANTE**: NO marques "Add a README" ni "Add .gitignore"
8. Click en **Create**

**URL resultante:**
```
https://dev.azure.com/{Organizacion}/{Proyecto}/_git/{Repositorio}
```

**Ejemplo:**
```
https://dev.azure.com/hamoonline/PrestaShop/_git/prestashop
```

**IMPORTANTE**: El repositorio debe estar **100% vacío**:
- ❌ SIN inicializar
- ❌ SIN README
- ❌ SIN .gitignore

**Alternativas (si prefieres):**
- GitHub: `https://github.com/usuario/prestashop-migration.git`
- GitLab: `https://gitlab.com/usuario/prestashop-migration.git`

### Paso 4: Configurar Remote y Push

#### Opción A: Push Directo (Recomendado)

```bash
# Desde el directorio del repositorio extraído
# Ejemplo con Azure Repos:
git push --mirror https://dev.azure.com/hamoonline/PrestaShop/_git/prestashop
```

**Nota para Azure Repos**: Si te pide autenticación, puedes usar:
- **Personal Access Token (PAT)** - Recomendado
- **Azure AD credentials** - Tu cuenta `admin@hamoonline.onmicrosoft.com`

#### Opción B: Si aparece error, agregar remote primero

```bash
# Agregar remote
git remote add origin https://dev.azure.com/hamoonline/PrestaShop/_git/prestashop

# Verificar remote
git remote -v

# Push con mirror
git push --mirror origin
```

#### Autenticación en Azure Repos

Si te pide credenciales:

1. **Crear Personal Access Token (PAT)**:
   - Ve a https://dev.azure.com
   - Click en tu perfil (esquina superior derecha)
   - **Security** > **Personal access tokens**
   - **New Token**
   - Scope: **Code (read & write)**
   - Copia el token generado

2. **Usar el token**:
   - Usuario: cualquier cosa (no se usa)
   - Contraseña: el PAT generado

### Paso 5: Verificar en el Navegador

Abrir el repositorio en el gestor y confirmar:
- ✅ Todas las ramas están presentes
- ✅ Todos los commits están presentes
- ✅ Todos los tags están presentes
- ✅ Historial completo preservado

---

## 🔐 Requisitos de Permisos

- **Permisos de escritura** en el repositorio destino:
  - Azure DevOps: **Contribute** o **Maintainer**
  - GitHub: **Write** o **Admin**
  - GitLab: **Developer** o **Maintainer**

---

## 🛠️ Scripts de Automatización

Ver scripts en `scripts/migrate-git-repository.sh`

---

## ⚠️ Consideraciones Importantes

1. **Repositorio debe estar vacío**: Si el repositorio destino tiene contenido, el push fallará
2. **Autenticación**: Necesitarás credenciales para hacer push
3. **Tamaño**: Si el repositorio es muy grande, el push puede tardar
4. **Ramas protegidas**: Algunas ramas pueden estar protegidas en el destino

---

## 🔄 Alternativa: Clonar y Push Manual

Si prefieres un enfoque más controlado:

```bash
# 1. Clonar el repositorio extraído localmente
git clone /ruta/a/HAMO2025.git prestashop-local

# 2. Agregar remote del nuevo repositorio
cd prestashop-local
git remote add new-origin https://dev.azure.com/MiEmpresa/MiProyecto/_git/MiRepo

# 3. Push de cada rama
git push new-origin --all
git push new-origin --tags
```

---

## 📝 Notas Adicionales

- El comando `--mirror` copia **todo**: ramas, tags, refs, historial completo
- Si solo quieres la rama principal: `git push origin main` o `git push origin master`
- Para ver qué ramas tiene el repositorio: `git branch -a`

---

## 🆘 Troubleshooting

### Error: "remote repository is not empty"
- **Solución**: El repositorio destino tiene contenido. Debe estar completamente vacío.

### Error: "authentication failed"
- **Solución**: Verifica credenciales. En Azure DevOps, puedes usar Personal Access Token (PAT)

### Error: "refs/heads/xxx:refs/heads/xxx failed to push"
- **Solución**: Puede ser una rama protegida. Intenta push de ramas específicas primero.

---

**Última actualización**: Noviembre 2025

