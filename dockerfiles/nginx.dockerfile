FROM node:22-alpine AS assets

WORKDIR /app
COPY src/package.json src/package-lock.json ./
RUN npm ci
COPY src/ ./
RUN npm run build

FROM nginx:stable-alpine

COPY nginx/nginx.conf /etc/nginx/conf.d/default.conf
COPY src/public/ /var/www/html/public/
COPY --from=assets /app/public/build/ /var/www/html/public/build/

RUN mkdir -p /var/www/html/storage/app/public

EXPOSE 80