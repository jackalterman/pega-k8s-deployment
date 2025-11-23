#!/bin/bash
# Script 2: Setup PostgreSQL Database for Pega

set -e

echo "========================================="
echo "Setting up PostgreSQL for Pega 25.1"
echo "========================================="

# Configuration
POSTGRES_VERSION="14"
CONTAINER_NAME="pega-postgres"
NETWORK_NAME="pega-network"
DB_NAME="pega"
DB_USER="pega"
DB_PASSWORD="pega"
DB_PORT="5432"

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "ERROR: Docker is not running"
    echo "Please start Docker first"
    exit 1
fi

# Check if container already exists
if docker ps -a | grep -q $CONTAINER_NAME; then
    echo "PostgreSQL container already exists"
    read -p "Do you want to remove and recreate it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Stopping and removing existing container..."
        docker stop $CONTAINER_NAME 2>/dev/null || true
        docker rm $CONTAINER_NAME 2>/dev/null || true
        docker volume rm pega-postgres-data 2>/dev/null || true
    else
        echo "Using existing PostgreSQL container"
        
        # Start if not running
        if ! docker ps | grep -q $CONTAINER_NAME; then
            echo "Starting PostgreSQL container..."
            docker start $CONTAINER_NAME
        fi
        
        echo "PostgreSQL is running on port $DB_PORT"
        exit 0
    fi
fi

# Create Docker network if it doesn't exist
if ! docker network ls | grep -q $NETWORK_NAME; then
    echo "Creating Docker network: $NETWORK_NAME"
    docker network create $NETWORK_NAME
fi

echo ""
echo "Starting PostgreSQL container..."
echo "  - Version: $POSTGRES_VERSION"
echo "  - Container: $CONTAINER_NAME"
echo "  - Port: $DB_PORT"
echo "  - Database: $DB_NAME"
echo "  - User: $DB_USER"
echo ""

# Run PostgreSQL container
docker run -d \
    --name $CONTAINER_NAME \
    --network $NETWORK_NAME \
    -e POSTGRES_USER=postgres \
    -e POSTGRES_PASSWORD=postgres \
    -e POSTGRES_DB=postgres \
    -p $DB_PORT:5432 \
    -v pega-postgres-data:/var/lib/postgresql/data \
    postgres:$POSTGRES_VERSION

echo "Waiting for PostgreSQL to be ready..."
sleep 10

# Wait for PostgreSQL to be ready
max_attempts=30
attempt=0
while ! docker exec $CONTAINER_NAME pg_isready -U postgres &> /dev/null; do
    attempt=$((attempt + 1))
    if [ $attempt -eq $max_attempts ]; then
        echo "ERROR: PostgreSQL failed to start"
        exit 1
    fi
    echo "Waiting for PostgreSQL... (attempt $attempt/$max_attempts)"
    sleep 2
done

echo ""
echo "Creating Pega database and user..."

# Create database
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE DATABASE $DB_NAME;" 2>/dev/null || echo "Database $DB_NAME already exists"

# Create user
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASSWORD';" 2>/dev/null || echo "User $DB_USER already exists"

# Grant privileges
docker exec -it $CONTAINER_NAME psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;"

# Grant schema privileges
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;"

echo ""
echo "Testing database connection..."
docker exec -it $CONTAINER_NAME psql -U $DB_USER -d $DB_NAME -c "SELECT version();"

echo ""
echo "========================================="
echo "PostgreSQL setup complete!"
echo "========================================="
echo ""
echo "Connection details:"
echo "  - Host: localhost (from host machine)"
echo "  - Host: host.minikube.internal (from Kubernetes)"
echo "  - Port: $DB_PORT"
echo "  - Database: $DB_NAME"
echo "  - Username: $DB_USER"
echo "  - Password: $DB_PASSWORD"
echo ""
echo "JDBC URL: jdbc:postgresql://host.minikube.internal:$DB_PORT/$DB_NAME"
echo ""
echo "Next steps:"
echo "  1. Update config/pega-minimal.yaml with database credentials"
echo "  2. Run ./03-deploy-addons.sh"
echo ""
