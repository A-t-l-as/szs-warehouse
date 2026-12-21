# SZS Warehouse - Frontend

React 19 + Vite 8 + TypeScript.

## Uruchomienie

```bash
cd frontend
npm install
npm run dev
```

`http://localhost:5173/`. Pełny stack (front + backend + baza) — `docker compose up --build` z `build/docker/`, front pod `http://localhost/`.

## Skrypty

| Skrypt                 | Opis                               |
|------------------------|------------------------------------|
| `npm run dev`          | Vite dev server (:5173, HMR)       |
| `npm run build`        | `tsc -b && vite build` > `dist/`   |
| `npm run preview`      | Podgląd builda                     |
| `npm run lint`         | ESLint                             |
| `npm test`             | Vitest (run)                       |
| `npm run test:watch`   | Vitest (watch)                     |
| `npm run format`       | Prettier - formatuje cały frontend |
| `npm run format:check` | Prettier - tylko sprawdza          |