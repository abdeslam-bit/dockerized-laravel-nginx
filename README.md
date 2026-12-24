# Laravel Docker Deployment Starter

This repository packages a Laravel application as Docker images. Nginx serves the public files and forwards PHP requests to PHP-FPM. MySQL and uploaded Laravel storage use persistent Docker volumes.

The Compose stack is a deployment-oriented container setup, not an AWS deployment. It exposes HTTP on port 8000 by default and does not provide TLS or production secret management.

## Requirements

- Docker Engine with Docker Compose v2
- Git

## Configure the app

Create the local environment files from the checked-in examples:

```sh
cp env/mysql.env.example env/mysql.env
cp src/.env.example src/.env
```

Edit both files before starting the stack:

- Set a unique, strong `MYSQL_ROOT_PASSWORD` and `MYSQL_PASSWORD` in `env/mysql.env`.
- Set `DB_PASSWORD` in `src/.env` to the same value as `MYSQL_PASSWORD`.
- Set `APP_URL` to the URL where the application will be reached.
- Generate the Laravel application key after installing Composer dependencies, as shown below.

The local files `env/mysql.env` and `src/.env` are ignored by Git. Never commit them.

## Build and start

Install the Composer dependencies into the local source tree, generate the app key, and build the runtime images:

```sh
docker compose --profile tools run --rm composer install --no-dev --no-interaction --prefer-dist
docker compose --profile tools run --rm --entrypoint php composer artisan key:generate
docker compose build --pull php server
```

Start MySQL, apply the schema, and then start the application:

```sh
docker compose up -d mysql
docker compose --profile tools run --rm artisan migrate --force
docker compose up -d
```

Open <http://localhost:8000>. To use a different local port, set `HTTP_PORT` when starting Compose, for example `HTTP_PORT=8080 docker compose up -d`.

## Useful commands

Run Laravel Artisan commands:

```sh
docker compose --profile tools run --rm artisan about
docker compose --profile tools run --rm artisan migrate --force
```

Run npm commands against `src/`:

```sh
docker compose --profile tools run --rm npm ci
docker compose --profile tools run --rm npm run build
```

Inspect service status and logs:

```sh
docker compose ps
docker compose logs -f php server mysql
```

`docker compose down` stops the services but preserves the named volumes. `docker compose down -v` also deletes the MySQL database and uploaded files; use it only when you intend to erase that data.

## Before pushing to GitHub

1. Confirm `src/.env` and `env/mysql.env` are not staged. Commit only the `.example` templates.
2. Replace the example passwords with unique secrets in your local files; do not put real credentials in the examples.
3. Keep `APP_DEBUG=false` and use a production `APP_URL` for deployment.
4. Review the repository for private keys, credentials, database dumps, and generated files before pushing.

This project has a local Git repository and an initial commit. To publish it, create an empty repository on GitHub (do not initialize it with another README, license, or `.gitignore`), then add its URL and push the `main` branch:

```sh
git remote add origin <your-github-repository-url>
git push -u origin main
```

## AWS deployment next steps

Before exposing this stack to the internet, plan for:

- A TLS-enabled load balancer or reverse proxy and a real domain name.
- Secrets stored in AWS Secrets Manager or Systems Manager Parameter Store, not environment files committed to Git.
- Managed database storage such as Amazon RDS for MySQL, with backups and private networking.
- Persistent user uploads, commonly Amazon S3, instead of relying only on a container volume.
- Container image storage such as Amazon ECR, deployment through ECS on Fargate, and logs/metrics in CloudWatch.
- A deployment migration step for `php artisan migrate --force` and a backup/rollback plan.

The bundled MySQL service and local env files are intended for learning and local testing. Do not treat the sample credentials or the HTTP-only Compose port as production-ready infrastructure.