# Build stage: compile the browser and SSR bundles.
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# Runtime stage: the SSR server bundles its dependencies, so only dist/ is needed.
FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production PORT=4000
# Angular SSR rejects unknown Host headers: pass the public hostname(s) at run time,
# e.g. docker run -e NG_ALLOWED_HOSTS=postal.example.com,localhost ...
COPY --from=build /app/dist/rxjs-postal-service ./dist/rxjs-postal-service
USER node
EXPOSE 4000
CMD ["node", "dist/rxjs-postal-service/server/server.mjs"]
