# Reglas para apps React + Vite

## Stack

- React 19 + Vite + Tailwind 4 + TypeScript estricto (`.ts` / `.tsx`), sin backend.
- Se publica en GitHub Pages con cada cambio integrado a `main`
  (`.github/workflows/deploy.yml`). `base: './'` en `vite.config.ts` es obligatorio: Pages
  sirve la app en una subcarpeta.

## Comandos

```bash
npm install
npm run dev        # http://localhost:5173
npm run build      # tsc + vite build; obligatorio antes de cerrar un cambio
npm run typecheck  # solo tipos
```

No hay tests ni linter: se verifica con `npm run build` y una prueba manual en `dev`.

## Código

- Lógica pura (medidas, colores, fechas, saneado) en `src/lib/`; componentes en
  `src/components/`. Los controles reutilizables viven en `src/components/ui.tsx`: úsalos
  antes de crear otros.
- Los tipos del dominio viven en `src/lib/types.ts`. Prohibido `any`, `@ts-ignore` y
  `@ts-expect-error`: si el compilador se queja, se corrige el tipo o el código.
- Todo dato que entra desde fuera (`.json`, `localStorage`, SVG subidos) se valida y sanea
  (`normalizeSettings`, `sanitizeSvg`, etc.) antes de usarse.
- Al agregar o cambiar un ajuste: actualizar `DEFAULT_SETTINGS` (`src/lib/defaults.ts`) y
  asegurar que `normalizeSettings` (`src/lib/config.ts`) siga cargando archivos de versiones
  anteriores. Si el formato cambia de forma incompatible, subir `CONFIG_VERSION`.

## Hojas para imprenta

- Las medidas se razonan en cm/mm (`src/lib/dimensions.ts`) y la exportación es PNG a 360 o
  720 DPI (`src/lib/exportPng.ts`).
- Si se toca la hoja, las medidas o la exportación, hay que probar la descarga del PNG.
