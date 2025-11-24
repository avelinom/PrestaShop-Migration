# Cómo Acceder a Azure DevOps - Guía de Solución de Problemas

## 🔍 Problema: Redirección al Portal de Azure

Si al ir a `https://dev.azure.com` te redirige al Portal de Azure (`portal.azure.com`), sigue estos pasos:

---

## ✅ Solución 1: Acceso Directo desde Portal de Azure

1. **Abre el Portal de Azure**: https://portal.azure.com
2. **Busca "Azure DevOps"** en la barra de búsqueda superior
3. **Click en "Azure DevOps organizations"** o **"DevOps projects"**
4. Si no aparece, busca en **"All services"** > **"Azure DevOps"**

---

## ✅ Solución 2: URL Alternativa

Intenta estas URLs alternativas:

- **https://aex.dev.azure.com** (URL alternativa)
- **https://dev.azure.com/{tu-organizacion}** (si ya conoces el nombre)
- **https://{tu-organizacion}.visualstudio.com** (URL legacy)

---

## ✅ Solución 3: Crear Organización desde Portal

1. En el Portal de Azure, busca **"Azure DevOps"**
2. Click en **"Create a resource"** o **"New organization"**
3. O ve directamente a: **https://dev.azure.com** y click en **"Start free"**

---

## 🆕 Crear Organización por Primera Vez

### Opción A: Desde dev.azure.com

1. Ve a **https://dev.azure.com**
2. Si no tienes organización, verás un botón **"Create organization"** o **"Start free"**
3. Click en él
4. Completa el formulario:
   - **Organization name**: `hamoonline` (o el que prefieras)
   - **Region**: Central US (o la más cercana)
5. Click en **Continue**

### Opción B: Desde Portal de Azure

1. Portal Azure > Buscar **"Azure DevOps"**
2. **Create a resource** > **Azure DevOps**
3. O ve a **Azure DevOps organizations** > **New organization**

---

## 🔐 Verificar Acceso

Una vez dentro de Azure DevOps, deberías ver:

- **Dashboard** con proyectos
- Menú lateral con: **Boards**, **Repos**, **Pipelines**, **Test Plans**, **Artifacts**
- Tu nombre de usuario en la esquina superior derecha

---

## 📝 Notas Importantes

1. **Azure DevOps es GRATIS** para hasta 5 usuarios
2. **No requiere suscripción de Azure** (aunque puedes vincularla)
3. **Organización vs Proyecto**:
   - **Organización**: Contiene múltiples proyectos (ej: `hamoonline`)
   - **Proyecto**: Contiene repositorios, pipelines, etc. (ej: `PrestaShop`)

---

## 🆘 Si Aún No Puedes Acceder

### Verificar que Azure DevOps esté habilitado:

1. Ve al Portal de Azure
2. Busca **"Subscriptions"**
3. Selecciona tu suscripción
4. Busca **"Resource providers"**
5. Verifica que **"Microsoft.DevOps"** esté registrado
6. Si no, click en **"Register"**

### Contactar Soporte:

- Azure DevOps Support: https://azure.microsoft.com/support/devops/
- Community: https://developercommunity.visualstudio.com/

---

## 🎯 Una Vez Dentro de Azure DevOps

Sigue la guía en `CREAR_REPOSITORIO_AZURE.md` para:
1. Crear un proyecto
2. Crear el repositorio vacío
3. Obtener la URL del repositorio

---

**Última actualización**: Noviembre 2025








