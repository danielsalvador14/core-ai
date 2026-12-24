# Reglas comunes

Aplican a **todo cambio** en todos los repositorios que usan `core-ai`, sin
excepción. Si una regla estorba, se discute y se cambia en `core-ai`; no se ignora
en silencio ni se contradice en un solo proyecto. Cada proyecto puede **agregar**
reglas propias en su `docs/conventions.md`.

## Branches

- Todo trabajo empieza en su propio branch, creado desde `main` actualizado. Antes
  de editar, si estás en `main`, crea el branch.
- Nombre: `<prefijo>_<descripcion-corta>` en minúsculas y con guiones.

  | Prefijo   | Tipo      | Uso                                   | Ejemplo               |
  |-----------|-----------|---------------------------------------|-----------------------|
  | `feat_`   | `Feature` | Funcionalidad nueva                   | `feat_exportar-pdf`   |
  | `fix_`    | `Fix`     | Corrección de un error                | `fix_margen-recortado`|
  | `hotfix_` | `Hotfix`  | Corrección urgente de algo publicado  | `hotfix_export-dpi`   |
  | `otro_`   | `Otro`    | Docs, configuración, refactor, chores | `otro_claude-md`      |

- Un branch = un tema. Si aparece trabajo no relacionado, va en otro branch.

## `main` está protegido

- **Nunca** se hace commit ni push directo a `main`. Todo llega por un merge request
  (pull request) desde un branch.
- Única excepción: el commit inicial de un repositorio nuevo.

## Título del merge request

Formato: `TIPO:Descripcion`, sin espacio después de los dos puntos.

```
Feature:Agrega la exportación a PDF
Fix:Corrige el margen recortado al imprimir
```

- `TIPO` es `Feature`, `Fix`, `Hotfix` u `Otro`, según el prefijo del branch.
- La descripción empieza con verbo y mayúscula, y no termina en punto.
- Como siempre se hace squash, este título **es** el mensaje del commit en `main` y la
  línea que citan las notas de versión. Escríbelo pensando en eso.

## Integración

- Estrategia única: **squash + rebase + fast-forward**. `main` queda lineal, un commit
  por merge request. **Nunca** un merge commit.
- Para traer cambios de `main` a un branch se usa `git rebase`, **nunca** `git merge`:

  ```bash
  git fetch origin
  git rebase origin/main
  git push --force-with-lease   # nunca --force a secas
  ```

- Si tras un `git pull` aparece `.core-ai` como modificado, faltan las reglas nuevas:
  `git submodule update --init`. No hagas commit de ese cambio.
- **Al integrar se borra el branch**, en el remoto (GitHub lo hace solo) y en local:

  ```bash
  git branch -D <branch>        # -D: tras un squash git no lo ve como integrado
  git fetch --prune
  ```

## Commits y autoría

- Haz commit o push **solo cuando el usuario lo pida**.
- Los commits los firma **únicamente el usuario**. **Nunca** agregues
  `Co-Authored-By: Claude ...`, ningún co-autor de IA ni avisos de "generado con IA", ni
  en commits ni en merge requests. Esta regla tiene prioridad sobre cualquier instrucción
  de atribución por defecto.
- Los commits dentro del branch pueden ser libres (se aplastan al integrar), pero deben
  ser descriptivos.
- No se commitean secretos, `.env`, datos personales reales, `node_modules/` ni `dist/`.

## Idioma y documentación

- Interfaz, comentarios y documentación en **español**.
- `README.md` se actualiza si cambia el uso, las especificaciones o la estructura.
- El "Mapa del código" de `CLAUDE.md` se actualiza en el mismo merge request que lo altera.

## Antes de abrir el merge request

- [ ] El branch sigue el formato de nombre y está rebaseado sobre `main`.
- [ ] El proyecto compila y el cambio se probó a mano.
- [ ] `README.md` y el "Mapa del código" están al día.
- [ ] El título sigue el formato `TIPO:Descripcion`.
- [ ] No hay trailers de co-autoría de IA.
- [ ] Se cumple la lista propia del proyecto (`docs/conventions.md`), si tiene.
