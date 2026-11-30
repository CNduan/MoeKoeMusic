# MoeKoe Music Docker deployment

This bundle keeps the supplied original Docker service architecture:
- `docker/app.js` starts the KuGou API via `startService()`, serves the Vite `dist` directory with Express, and proxies `/api` to `127.0.0.1:6521`.
- The runtime is a single Node.js container; the API and Express server share the same network namespace.
- The frontend is built separately and copied into the runtime image.

## Deploy

Run from the project root, alongside the project's original `src/`, `public/`, `package.json`, etc. Replace/add the files from this bundle:
- `Dockerfile`
- `docker-compose.yml`
- `.dockerignore`
- `docker/package.json` (corrected filename)
- `docker/pnpm-lock.yaml`
- `docker/pnpm-workspace.yaml`
- `docker/app.js`

Then:

```sh
docker compose build --no-cache
docker compose up -d
docker compose logs -f moekoe-music
```

Open `http://SERVER_IP:8080`.

Only port 8080 is published. The KuGou API listens internally on port 6521 and is reached by the original app.js proxy.

Note: The root project has no supplied root `pnpm-lock.yaml`, so the frontend build runs `pnpm install` (not frozen). The Docker service does have a lockfile and installs with `--frozen-lockfile`.
