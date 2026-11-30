# Stage 1: Build the Vue/Vite frontend
FROM node:22-alpine AS frontend-build

WORKDIR /app

RUN npm install --global pnpm@10

COPY package.json ./

# The root package is used only for the web build.
# Remove Electron desktop-only packages and the separately hosted API package.
RUN node -e "const fs=require('fs'); const p=JSON.parse(fs.readFileSync('package.json','utf8')); \
if(p.devDependencies){delete p.devDependencies.electron; delete p.devDependencies['electron-builder'];} \
if(p.dependencies){for(const k of ['electron-is-dev','electron-log','electron-store','electron-updater','kugoumusicapi']) delete p.dependencies[k];} \
fs.writeFileSync('package.json',JSON.stringify(p,null,2));"

# There is no root pnpm-lock.yaml in the supplied project, so create the
# frontend build dependency lock during image build.
RUN pnpm install --no-frozen-lockfile

COPY . .
RUN pnpm run build:docker


# Stage 2: Run the original Docker app (Express + KuGou API + static frontend)
FROM node:22-alpine AS runtime

WORKDIR /app

RUN npm install --global pnpm@10

# Copy the original Docker service manifest and its matching lockfile.
# The source ZIP named this file "package .json" (with a space); it must be
# named package.json because app.js imports ./package.json.
COPY docker/package.json ./package.json
COPY docker/pnpm-lock.yaml ./pnpm-lock.yaml
COPY docker/pnpm-workspace.yaml ./pnpm-workspace.yaml

RUN pnpm install --prod --frozen-lockfile

COPY docker/app.js ./app.js
COPY --from=frontend-build /app/dist ./dist

ENV NODE_ENV=production
ENV PORT=8080

EXPOSE 8080

CMD ["pnpm", "start"]
