---
name: nuevo-repo
description: Crea un repositorio nuevo que hereda las reglas de core-ai (plantilla React + Vite, submódulo, GitHub Pages y protección de main). Úsalo cuando el usuario pida crear o dar de alta un proyecto o repositorio nuevo.
---

# Crear un repositorio nuevo

1. Reúne tres datos y pregunta solo lo que falte: **nombre** (minúsculas y guiones),
   **título** visible y **descripción** en una frase, sin punto final.
2. Comprueba que `core-ai` esté en `main`, limpio y actualizado (`git pull`): la plantilla
   sale del último commit.
3. El script publica un repositorio **público**. Confirma los tres datos con el usuario si no
   los dio él mismo.
4. Desde la raíz de `core-ai`:

   ```bash
   scripts/nuevo-repo.sh <nombre> "<Título>" "<Descripción>"
   ```

   Con `--solo-local` lo crea y compila sin publicar nada.
5. Verifica que la publicación terminó: `gh run list -R <usuario>/<nombre> --limit 1`.
6. Lo que sigue (funciones propias, reglas propias en `docs/conventions.md`, mapa del código)
   ya va en un branch y por merge request.

Si el script falla a medias, revisa qué alcanzó a crear antes de repetirlo; no borres
repositorios ni carpetas sin permiso del usuario.
