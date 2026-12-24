FROM composer:2 AS composer

FROM node:22-alpine AS assets
WORKDIR /app
COPY src/package.json src/package-lock.json ./
RUN npm ci
COPY src/ ./
RUN npm run build

FROM php:8.4-fpm-alpine

RUN apk add --no-cache --virtual .build-deps $PHPIZE_DEPS oniguruma-dev \
	&& docker-php-ext-install pdo_mysql \
	&& apk del .build-deps

COPY --from=composer /usr/bin/composer /usr/local/bin/composer

WORKDIR /var/www/html
COPY src/ ./
COPY --from=assets /app/public/build/ ./public/build/

RUN mkdir -p storage/app/public storage/app/private storage/framework/cache/data \
	storage/framework/sessions storage/framework/testing storage/framework/views \
	storage/logs bootstrap/cache \
	&& composer install --no-dev --no-interaction --no-progress --prefer-dist --optimize-autoloader \
	&& composer check-platform-reqs --no-dev \
	&& chown -R www-data:www-data storage bootstrap/cache

CMD ["php-fpm", "-F"]
