# Validación de Migración Git - Guía Completa

## 🎯 Objetivo

Verificar que la migración del repositorio Git fue exitosa comparando:
- ✅ Número de ramas
- ✅ Número de commits
- ✅ Número de tags
- ✅ Checksums (hashes) de commits
- ✅ Historial completo

---

## 🚀 Validación Automática

### Usar el Script de Validación

```bash
# En Cloud Shell o localmente
bash validate-migration.sh <ruta_repo_origen> <url_repo_destino>
```

**Ejemplo:**
```bash
bash validate-migration.sh \
  ./prestashop-migration/extracted/HAMO2025.git \
  https://dev.azure.com/hamoonline/_git/PrestaShop-Migration
```

El script:
1. Clona el repositorio destino (temporalmente)
2. Compara ramas, commits y tags
3. Verifica checksums de cada commit
4. Genera un reporte completo

---

## 🔍 Validación Manual

### 1. Verificar Ramas

**En el repositorio origen:**
```bash
cd ./prestashop-migration/extracted/HAMO2025.git
git branch -a
```

**En Azure Repos:**
- Ve a https://dev.azure.com/hamoonline/_git/PrestaShop-Migration
- Click en **Branches** (menú lateral)
- Compara el número de ramas

**Verificar checksum de una rama específica:**
```bash
# Origen
git rev-parse main  # o master, develop, etc.

# Destino (desde Azure Repos, en la página de la rama)
# El hash del último commit debe coincidir
```

### 2. Verificar Commits

**Contar commits en origen:**
```bash
cd ./prestashop-migration/extracted/HAMO2025.git
git rev-list --all | wc -l
```

**Contar commits en destino:**
- Ve a Azure Repos
- Click en **Commits**
- El número total debe coincidir

**Verificar un commit específico:**
```bash
# Origen
git log --oneline | head -5

# Compara los hashes con los que ves en Azure Repos
```

### 3. Verificar Tags

**En origen:**
```bash
cd ./prestashop-migration/extracted/HAMO2025.git
git tag
```

**En destino:**
- Ve a Azure Repos
- Click en **Tags**
- Compara la lista

**Verificar checksum de un tag:**
```bash
# Origen
git rev-parse v1.0.0  # ejemplo

# El hash debe coincidir con el que ves en Azure Repos
```

### 4. Verificar Historial Completo

**Comparar el último commit de la rama principal:**
```bash
# Origen
cd ./prestashop-migration/extracted/HAMO2025.git
git log -1 --format="%H %s" main

# Este hash debe estar en Azure Repos como el último commit de main
```

---

## ✅ Checklist de Validación

### Validación Básica
- [ ] Número de ramas coincide
- [ ] Número de tags coincide
- [ ] Número de commits coincide (aproximado)

### Validación Avanzada (Checksums)
- [ ] Último commit de `main`/`master` tiene el mismo hash
- [ ] Último commit de `develop` tiene el mismo hash (si existe)
- [ ] Todos los tags apuntan a los mismos commits
- [ ] Historial completo está presente

### Validación en Azure Repos
- [ ] Puedes ver todas las ramas en la interfaz
- [ ] Puedes ver todos los commits en el historial
- [ ] Puedes ver todos los tags
- [ ] El código se ve correcto al navegar archivos

---

## 🔐 Checksums y Hashes Git

### ¿Qué es un checksum en Git?

Git usa **SHA-1 hashes** (ahora SHA-256 en versiones recientes) como identificadores únicos de:
- Commits
- Trees (estructura de directorios)
- Blobs (contenido de archivos)

**Ejemplo de hash de commit:**
```
a1b2c3d4e5f6789012345678901234567890abcd
```

### ¿Por qué son importantes?

- **Integridad**: Si el hash coincide, el contenido es idéntico
- **Verificación**: Puedes confirmar que nada se perdió o cambió
- **Trazabilidad**: Cada commit tiene un identificador único

### Cómo verificar checksums

**Ver hash de un commit específico:**
```bash
git rev-parse <branch-name>
git rev-parse <tag-name>
git log -1 --format="%H" <branch-name>
```

**Comparar dos repositorios:**
```bash
# Origen
cd repo-origen
git rev-parse main

# Destino
cd repo-destino
git rev-parse main

# Los hashes deben ser idénticos
```

---

## 🛠️ Comandos Útiles de Validación

### Comparar ramas específicas
```bash
# Ver último commit de main en origen
cd repo-origen
git log -1 main

# Ver último commit de main en destino (clonado)
cd repo-destino
git log -1 main

# Los hashes deben coincidir
```

### Verificar que un commit específico existe
```bash
# En destino, verificar que existe un commit del origen
cd repo-destino
git cat-file -e <hash-del-origen>

# Si no da error, el commit existe
```

### Listar todos los commits únicos
```bash
# Origen
cd repo-origen
git rev-list --all | sort > /tmp/origin-commits.txt

# Destino
cd repo-destino
git rev-list --all | sort > /tmp/dest-commits.txt

# Comparar
diff /tmp/origin-commits.txt /tmp/dest-commits.txt
# Si no hay diferencias, todos los commits están presentes
```

---

## 📊 Interpretación de Resultados

### ✅ Migración Exitosa

Si el script muestra:
- ✅ Número de ramas coincide
- ✅ Número de tags coincide
- ✅ Número de commits coincide
- ✅ Todos los commits del origen están en destino
- ✅ Checksums de ramas principales coinciden

**Entonces la migración fue exitosa.**

### ⚠️ Migración Parcial

Si hay diferencias menores:
- Algunas ramas antiguas pueden no haberse migrado (normal si están obsoletas)
- Algunos tags pueden faltar (verificar si son importantes)

**Revisa manualmente qué falta y decide si es crítico.**

### ❌ Migración Fallida

Si hay diferencias significativas:
- Ramas principales faltan
- Muchos commits faltan
- Tags importantes faltan

**Revisa los logs del push y vuelve a intentar la migración.**

---

## 🔗 Enlaces Útiles

- **Azure Repos**: https://dev.azure.com/hamoonline/_git/PrestaShop-Migration
- **Documentación Git**: https://git-scm.com/docs
- **Azure DevOps Docs**: https://docs.microsoft.com/azure/devops

---

**Última actualización**: Noviembre 2025








