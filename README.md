# README

This README documents the steps necessary to get the application up and running.

## Ruby Version
- 3.3.0

## Rails Version
- 8.0.5

## System Dependencies
- Docker
- Docker Compose

## Configuration
The app requires some environment variables to be added into Rails credentials:

```bash
EDITOR="nano" rails credentials:edit
```

Paste the necessary credentials into the file and save.

## Setting Up the Application
To set up the app using Docker, run:
```bash
docker compose up
# or
docker-compose up
```

Once the containers are running, the following endpoints will be available:
- `GET /api/v1/geolocations`
- `POST /api/v1/geolocations`
- `GET /api/v1/geolocations/:id`
- `DELETE /api/v1/geolocations/:id`

These endpoints are ready to use via Postman or curl.

## Database
- Database: MySQL
- The database will be created automatically by Docker during setup.

## Running the Test Suite
After starting the containers and ensuring the database is set up, run the tests with:
```bash
rspec spec/requests/api/v1/geolocations_spec.rb
```
