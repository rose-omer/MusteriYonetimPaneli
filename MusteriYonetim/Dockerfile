# Canlı demo imajı (Render). Veri her açılışta sıfırdan seed edilir.

# 1) PHP bağımlılıkları
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction --ignore-platform-reqs \
 # Demo seed'i factory kullanır; Faker yalnız require-dev'de.
 && composer require fakerphp/faker:^1.24 --no-scripts --no-update --no-interaction --ignore-platform-reqs \
 && composer update fakerphp/faker --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction --ignore-platform-reqs

# 2) Ön yüz (Vite). Filament teması vendor/ içinden CSS alır.
FROM node:24-alpine AS assets
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
COPY --from=vendor /app/vendor ./vendor
RUN npm run build

# 3) Çalışma imajı
FROM php:8.4-cli-bookworm
RUN apt-get update \
 && apt-get install -y --no-install-recommends libicu-dev libzip-dev libpng-dev libjpeg62-turbo-dev libfreetype6-dev unzip \
 && docker-php-ext-configure gd --with-freetype --with-jpeg \
 && docker-php-ext-install -j"$(nproc)" intl zip gd \
 && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app
COPY . .
COPY --from=vendor /app/vendor ./vendor
COPY --from=vendor /app/composer.json /app/composer.lock ./
COPY --from=assets /app/public/build ./public/build
# package:discover ve filament:upgrade (Filament asset'leri) burada koşar.
RUN composer dump-autoload --optimize --no-dev --no-interaction \
 && chmod +x docker/start.sh

ENV APP_NAME="Müşteri Yönetim Paneli" \
    APP_ENV=demo \
    APP_DEBUG=false \
    APP_LOCALE=tr \
    APP_FAKER_LOCALE=tr_TR \
    MAIL_MAILER=log \
    LOG_CHANNEL=stderr \
    DB_CONNECTION=sqlite \
    PHP_CLI_SERVER_WORKERS=4 \
    PORT=10000
EXPOSE 10000
CMD ["docker/start.sh"]
