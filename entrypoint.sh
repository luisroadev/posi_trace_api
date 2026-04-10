#!/bin/bash
set -e

# Eliminar un server.pid preexistente para Rails.
rm -f /app/tmp/pids/server.pid

# Ejecutar el comando principal del contenedor (lo que está en el CMD del Dockerfile)
exec "$@"
