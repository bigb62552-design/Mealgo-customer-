FROM node:22-alpine AS build
WORKDIR /app
COPY services/api/package*.json ./
RUN npm install
COPY services/api/tsconfig.json services/api/nest-cli.json ./
COPY services/api/src ./src
RUN npm run build

FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY services/api/package*.json ./
RUN npm install --omit=dev
COPY --from=build /app/dist ./dist
COPY services/api/migrate.cjs ./migrate.cjs
COPY database/migrations ./database/migrations
EXPOSE 3000
CMD ["sh", "-c", "node migrate.cjs && node dist/main"]
