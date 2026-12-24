# CLAUDE.md

`core-ai`: reglas de IA compartidas por los repositorios del usuario y receta para crear
nuevos. Este archivo también se carga cuando se tocan archivos de `.core-ai/` desde otro
proyecto. Ver `README.md` para el uso.

@reglas/base.md

## Al trabajar aquí

- Un cambio en `reglas/` afecta a **todos** los proyectos: solo va aquí lo que sirve para
  todos. Lo exclusivo de uno va en su `docs/conventions.md` o en su `CLAUDE.md`.
- **No edites `.core-ai/` dentro de otro proyecto**: cambia este repositorio, integra el merge
  request y ejecuta `scripts/propagar.sh`.
- El repositorio es público: nada de datos personales ni secretos.
- No renombres ni muevas archivos de `reglas/`: los `CLAUDE.md` de los proyectos los importan
  por ruta. Si hace falta, actualiza esos `CLAUDE.md` en el merge request de cada uno.
- `plantilla/` solo afecta a los repos nuevos; no se sincroniza con los existentes. Sus marcas
  son `__NOMBRE__`, `__TITULO__`, `__DESCRIPCION__` y `__USUARIO__`.
- Si cambias `plantilla/` o `scripts/nuevo-repo.sh`, haz commit en tu branch y pruébalo:
  `DESTINO=<carpeta temporal> scripts/nuevo-repo.sh prueba "Prueba" "Proyecto de prueba" --solo-local`.
