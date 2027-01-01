---
name: nuevo-repo
description: Crea un repositorio nuevo que hereda las reglas de core-ai (plantilla React + Vite, submódulo, protección de main; los públicos en GitHub con Pages y los privados en gitlab.com). Úsalo cuando el usuario pida crear o dar de alta un proyecto o repositorio nuevo.
---

# Crear un repositorio nuevo

1. Reúne tres datos y pregunta solo lo que falte: **nombre** (minúsculas y guiones),
   **título** visible y **descripción** en una frase, sin punto final.
2. Decide la visibilidad. Por defecto es **público**: GitHub, con la app en GitHub Pages. Es
   **privado** si el usuario lo pide o el contenido no se puede publicar (textos con derechos
   reservados, datos personales): va en su espacio personal de **gitlab.com**, nunca en GitHub, y la
   app solo corre en local. Si hay duda, pregunta antes de crear nada.
3. Comprueba que `core-ai` esté en `main`, limpio y actualizado (`git pull`): la plantilla
   sale del último commit.
4. Confirma los tres datos con el usuario si no los dio él mismo. Si es privado, ejecuta
   `glab auth status --hostname gitlab.com` y comprueba que la cuenta sea la personal. Usa siempre
   `--hostname gitlab.com`: el servidor predeterminado de `glab` puede ser el del trabajo.
5. Desde la raíz de `core-ai`:

   ```bash
   scripts/nuevo-repo.sh <nombre> "<Título>" "<Descripción>"             # público, GitHub
   scripts/nuevo-repo.sh <nombre> "<Título>" "<Descripción>" --privado   # privado, gitlab.com
   ```

   Con `--solo-local` lo crea y compila sin subir nada. Si es público, verifica que la publicación
   terminó: `gh run list -R <usuario>/<nombre> --limit 1`. Más detalle de los privados en
   "Repositorios privados" de `README.md`.
6. Lo que sigue (funciones propias, reglas propias en `docs/conventions.md`, mapa del código)
   ya va en un branch y por merge request.

Si el script falla a medias, revisa qué alcanzó a crear antes de repetirlo; no borres
repositorios ni carpetas sin permiso del usuario.
