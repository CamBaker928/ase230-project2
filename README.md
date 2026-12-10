# Project 2 - Sports Card API

Cameron Baker

ASE 230

## About My Project

For Project 1, I created a Sports Card API using PHP and MySQL. For Project 2, I rebuilt the same API using Laravel and Eloquent. I added bearer token authentication using Laravel Sanctum and deployed the API using Docker and NGINX.

## Project Structure

- code/ - API source code, Docker files, setup script, and tests
- presentation/ - Hugo website source and documentation
- plan/ - Project 2 plan
- project2_rubric.md - Grading rubric

## Endpoints

| Method | Endpoint | Authentication |
|---|---|---|
| GET | /api/players | Public |
| GET | /api/players/{id} | Public |
| POST | /api/players | Public |
| PUT | /api/players/{id} | Public |
| DELETE | /api/players/{id} | Bearer token |
| GET | /api/cards | Public |
| GET | /api/cards/{id} | Public |
| POST | /api/cards | Public |
| PUT | /api/cards/{id} | Public |
| DELETE | /api/cards/{id} | Bearer token |
| POST | /api/login | Public |
| GET | /api/me | Bearer token |
| POST | /api/logout | Bearer token |

## Prerequisites

- Windows with WSL2 and Ubuntu
- Docker
- Docker Compose
- PHP CLI and cURL for the command line tests
- Hugo for building the documentation website

## Versions Tested

- Docker 29.8.2
- Docker Compose 5.6.0
- Laravel 13
- PHP 8.4 (Docker)
- MySQL 8.0
- Hugo 0.154.5

## How to Run

From the code folder, run:

```bash
cd code
bash setup.sh
```

The setup script builds the Docker images, creates the Laravel project, configures the database, copies the API files, and starts the containers. It also runs the migrations and seeders.

The setup script was tested on a fresh installation and was also run again on the running containers.

The API is available at:

http://localhost:8000/api/players

http://localhost:8000/api/cards

## Testing

From the code folder, run:

```bash
bash test_curl.sh
```

For the browser test client, open:

http://localhost:8000/test_client.html

Both test clients finished with 28 passed and 0 failed.

## Demo Login

These accounts are for local classroom testing only.

| Email | Password |
|---|---|
| student@university.edu | student123 |
| teacher@university.edu | teacher456 |

A successful login returns a bearer token that expires after one hour.

## Stop the Containers

```bash
docker compose down
```

This stops the containers and keeps the database.

To remove the database and its saved data:

```bash
docker compose down -v
```

## Documentation Website

The Hugo website contains my Home, About, Projects, API Tutorial, and Docker Deployment pages.

To preview the website locally:

```bash
cd presentation
hugo server
```

To build the website:

```bash
hugo --minify
```

## Sources and Adaptations

Course repository: https://github.com/nkuase/ase230

| Source | What I Adapted | What I Changed |
|---|---|---|
| Module 2 Laravel run1-4.sh | Models and database setup | Used my players and cards tables |
| Module 2 Laravel run1-5.sh | Setup script and Sanctum authentication | Adapted the setup for my Sports Card API |
| Module 2 Bearer Token API example | Models, controllers, routes, seeders, and tests | Replaced the student resource with players and cards |
| Module 3 Containerizing Laravel with Docker | Docker files and setup script | Used my database settings and API files |
| Module 3 Hugo my-portfolio | Layouts, CSS, and archetypes | Added my own pages and project information |
| Module 3 GitHub.io Hugo Deployment | GitHub Actions workflow and ignore file | Used the course files for my Hugo website |
| My Project 1 | API domain and presentation | Rebuilt the API using Laravel and converted my presentation to Hugo pages |

## AI Assistance

I used Claude to help with troubleshooting.

## Project Links

- Code repository: https://github.com/CamBaker928/ase230-project2
- Hugo repository: https://github.com/CamBaker928/cambaker928.github.io
- Published website: https://cambaker928.github.io/
