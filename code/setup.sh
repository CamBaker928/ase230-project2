#!/bin/bash
# Sports Card API Docker setup
# Cameron Baker
# Adapted from Module 2 run1-5.sh and Module 3 run1-5-docker.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/api-src"
TARGET_DIR="$SCRIPT_DIR/laravel"
cd "$SCRIPT_DIR"

# Check that Docker and Docker Compose are installed
if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is required."
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "Docker Compose is required."
    exit 1
fi

# Create the environment file if needed
if [[ ! -f .env ]]; then
    cp env.example .env
fi

source .env

# Run commands inside the PHP container
php_run() {
    docker compose run --rm --no-deps -T -e COMPOSER_ALLOW_SUPERUSER=1 php "$@"
}

docker compose config --quiet
docker compose build

# Create Laravel if it does not already exist
if [[ ! -f "$TARGET_DIR/artisan" ]]; then
    docker compose run --rm --no-deps -T \
        -e COMPOSER_ALLOW_SUPERUSER=1 \
        -v "$SCRIPT_DIR:/work" -w /work php \
        composer create-project laravel/laravel laravel "^13.0" --no-scripts
fi

# Configure Laravel to use the MySQL container
if [[ ! -f "$TARGET_DIR/.env" ]]; then
    php_run cp .env.example .env
fi

php_run sed -i \
    -e '/^#* *DB_CONNECTION=/d' \
    -e '/^#* *DB_HOST=/d' \
    -e '/^#* *DB_PORT=/d' \
    -e '/^#* *DB_DATABASE=/d' \
    -e '/^#* *DB_USERNAME=/d' \
    -e '/^#* *DB_PASSWORD=/d' \
    -e '/^SESSION_DRIVER=/d' \
    -e '/^CACHE_STORE=/d' \
    -e '/^QUEUE_CONNECTION=/d' .env

php_run sh -c "cat >> .env <<ENV

DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=$MYSQL_DATABASE
DB_USERNAME=$MYSQL_USER
DB_PASSWORD=$MYSQL_PASSWORD
SESSION_DRIVER=file
CACHE_STORE=file
QUEUE_CONNECTION=sync
ENV"

php_run composer install --no-interaction --no-scripts
php_run php artisan package:discover

# Generate the application key if needed
if ! grep -q '^APP_KEY=base64:' "$TARGET_DIR/.env"; then
    php_run php artisan key:generate --force
fi

# Install Sanctum for bearer token authentication
if [[ ! -f "$TARGET_DIR/config/sanctum.php" ]]; then
    php_run php artisan install:api --no-interaction --without-migration-prompt
fi

# Copy the Sports Card API files into Laravel
docker compose run --rm --no-deps -T \
    -v "$SOURCE_DIR:/source:ro" php sh -c '
    mkdir -p app/Http/Controllers/Api
    for f in \
        app/Http/Controllers/Api/AuthController.php \
        app/Http/Controllers/Api/PlayerController.php \
        app/Http/Controllers/Api/CardController.php \
        app/Models/Player.php \
        app/Models/Card.php \
        app/Models/User.php \
        routes/api.php \
        database/migrations/2024_01_01_000000_create_players_table.php \
        database/migrations/2024_01_01_000001_create_cards_table.php \
        database/seeders/SportsCardSeeder.php \
        database/seeders/UserSeeder.php \
        public/test_client.html
    do
        cp "/source/$f" "$f"
    done'

# Allow PHP-FPM to write to the required folders
php_run chown -R www-data:www-data storage bootstrap/cache

# Start the containers
docker compose up -d --wait
docker compose exec -T php php artisan config:clear

# Check if a database table already exists
table_exists() {
    docker compose exec -T -e T="$1" mysql sh -c \
        'mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" -N -e "SHOW TABLES LIKE \"$T\"" "$MYSQL_DATABASE" 2>/dev/null' | grep -q .
}

# Run the required migrations
TOKENS_MIGRATION=$(ls "$TARGET_DIR"/database/migrations/*_create_personal_access_tokens_table.php | head -1)
TOKENS_MIGRATION="database/migrations/$(basename "$TOKENS_MIGRATION")"

docker compose exec -T php php artisan migrate --path=database/migrations/2024_01_01_000000_create_players_table.php --force

docker compose exec -T php php artisan migrate --path=database/migrations/2024_01_01_000001_create_cards_table.php --force

table_exists users || docker compose exec -T php php artisan migrate --path=database/migrations/0001_01_01_000000_create_users_table.php --force

table_exists personal_access_tokens || docker compose exec -T php php artisan migrate --path="$TOKENS_MIGRATION" --force

# Add sample data and demo users
docker compose exec -T php php artisan db:seed --class=SportsCardSeeder --force
docker compose exec -T php php artisan db:seed --class=UserSeeder --force

# Display the API routes
docker compose exec -T php php artisan route:list --path=api

# Check the public API
if command -v curl >/dev/null 2>&1; then
    curl -fsS -H 'Accept: application/json' http://localhost:8000/api/players >/dev/null
    echo "Public route OK."
fi

docker compose ps

echo "Sports Card API setup complete."
echo "API: http://localhost:8000/api/players"
echo "Test client: http://localhost:8000/test_client.html"
echo "To test: bash \"$SCRIPT_DIR/test_curl.sh\""
echo "To stop: docker compose down"
