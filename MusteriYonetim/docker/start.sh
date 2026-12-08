#!/bin/sh
# Demo açılışı: boş SQLite, migrate + seed, önbellek, sunucu.
set -e

# Render'ın ürettiği değer Laravel anahtar biçimine uymaz; anahtar burada üretilir.
case "$APP_KEY" in
  base64:*) ;;
  *) APP_KEY="base64:$(php -r 'echo base64_encode(random_bytes(32));')" ; export APP_KEY ;;
esac

# Render dış adresi verir; APP_URL yoksa onu kullan.
if [ -z "$APP_URL" ] && [ -n "$RENDER_EXTERNAL_URL" ]; then
  export APP_URL="$RENDER_EXTERNAL_URL"
fi

rm -f database/database.sqlite
touch database/database.sqlite

php artisan migrate --force --seed --no-interaction
php artisan optimize

exec php artisan serve --host 0.0.0.0 --port "${PORT:-10000}"
