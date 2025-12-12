# Script 2: Setup PostgreSQL Database for Pega
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Setting up PostgreSQL for Pega 25.1" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$POSTGRES_VERSION = 14 #"latest"
$CONTAINER_NAME = "pega-postgres"
$NETWORK_NAME = "pega-network"
$DB_NAME = "pega"
$DB_USER = "pega"
$DB_PASSWORD = "pega123!"
$DB_USER_ADMIN = "pegaadmin"
$DB_PASSWORD_ADMIN = "pegaadmin"

$DB_PORT = "5432"

# Check if Docker is running
Write-Host "Checking Docker status..." -ForegroundColor Yellow
try {
    docker info | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Docker is not running" -ForegroundColor Red
        Write-Host "Please start Docker Desktop first" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Docker is not accessible" -ForegroundColor Red
    exit 1
}

# Check if container already exists
Write-Host ""
Write-Host "Checking for existing PostgreSQL container..." -ForegroundColor Yellow
$existingContainer = docker ps -a --filter "name=$CONTAINER_NAME" --format "{{.Names}}"

if ($existingContainer -eq $CONTAINER_NAME) {
    Write-Host "PostgreSQL container already exists" -ForegroundColor Yellow
    $response = Read-Host "Do you want to remove and recreate it? (y/n)"
    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Host "Stopping and removing existing container..." -ForegroundColor Yellow
        docker stop $CONTAINER_NAME 2>$null
        docker rm $CONTAINER_NAME 2>$null
        docker volume rm pega-postgres-data 2>$null
        Write-Host "✓ Existing container removed" -ForegroundColor Green
    } else {
        Write-Host "Using existing PostgreSQL container" -ForegroundColor Yellow
        
        # Start if not running
        $running = docker ps --filter "name=$CONTAINER_NAME" --format "{{.Names}}"
        if ($running -ne $CONTAINER_NAME) {
            Write-Host "Starting PostgreSQL container..." -ForegroundColor Yellow
            docker start $CONTAINER_NAME
            Start-Sleep -Seconds 5
        }
        
        Write-Host "✓ PostgreSQL is running on port $DB_PORT" -ForegroundColor Green
        Write-Host ""
        Write-Host "Connection details:" -ForegroundColor Cyan
        Write-Host "  - Host: localhost (from Windows)" -ForegroundColor White
        Write-Host "  - Host: host.docker.internal (from Kubernetes)" -ForegroundColor White
        Write-Host "  - Port: $DB_PORT" -ForegroundColor White
        Write-Host "  - Database: $DB_NAME" -ForegroundColor White
        Write-Host "  - Username: $DB_USER" -ForegroundColor White
        Write-Host "  - Password: $DB_PASSWORD" -ForegroundColor White
        exit 0
    }
}

# Create Docker network if it doesn't exist
Write-Host ""
Write-Host "Creating Docker network..." -ForegroundColor Yellow
$existingNetwork = docker network ls --filter "name=$NETWORK_NAME" --format "{{.Name}}"
if ($existingNetwork -ne $NETWORK_NAME) {
    docker network create $NETWORK_NAME
    Write-Host "✓ Network created: $NETWORK_NAME" -ForegroundColor Green
} else {
    Write-Host "✓ Network already exists: $NETWORK_NAME" -ForegroundColor Green
}

Write-Host ""
Write-Host "Starting PostgreSQL container..." -ForegroundColor Yellow
Write-Host "  - Version: $POSTGRES_VERSION" -ForegroundColor White
Write-Host "  - Container: $CONTAINER_NAME" -ForegroundColor White
Write-Host "  - Port: $DB_PORT" -ForegroundColor White
Write-Host "  - Database: $DB_NAME" -ForegroundColor White
Write-Host "  - User: $DB_USER" -ForegroundColor White
Write-Host ""

# Run PostgreSQL container
docker run -d `
    --name $CONTAINER_NAME `
    --network $NETWORK_NAME `
    -e POSTGRES_USER=postgres `
    -e POSTGRES_PASSWORD=postgres `
    -e POSTGRES_DB=postgres `
    -p ${DB_PORT}:5432 `
    -v pega-postgres-data:/var/lib/postgresql `
    postgres:$POSTGRES_VERSION

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to start PostgreSQL container" -ForegroundColor Red
    exit 1
}

Write-Host "✓ PostgreSQL container started" -ForegroundColor Green
Write-Host ""
Write-Host "Waiting for PostgreSQL to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Wait for PostgreSQL to be ready
$maxAttempts = 50
$attempt = 0
$ready = $false

while (-not $ready -and $attempt -lt $maxAttempts) {
    $attempt++
    try {
        docker exec $CONTAINER_NAME pg_isready -U postgres 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $ready = $true
        } else {
            Write-Host "Waiting for PostgreSQL... (attempt $attempt/$maxAttempts)" -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    } catch {
        Write-Host "Waiting for PostgreSQL... (attempt $attempt/$maxAttempts)" -ForegroundColor Yellow
        Start-Sleep -Seconds 2
    }
}

if (-not $ready) {
    Write-Host "ERROR: PostgreSQL failed to start" -ForegroundColor Red
    exit 1
}

Write-Host "✓ PostgreSQL is ready" -ForegroundColor Green

Write-Host ""
Write-Host "Creating Pega database and user..." -ForegroundColor Yellow

# # Create database
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE DATABASE $DB_NAME;" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Database $DB_NAME already exists or error occurred" -ForegroundColor Yellow
}

# Create user
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASSWORD';" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "  User $DB_USER already exists or error occurred" -ForegroundColor Yellow
}


Write-Host ""
Write-Host "Creating Pega admin database user and schemas..." -ForegroundColor Yellow

# # Grant privileges
# docker exec -it $CONTAINER_NAME psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;" | Out-Null
# # Grant privileges on the public schema
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;" | Out-Null

# # Create users and set passwords
# docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER $DB_USER_ADMIN WITH LOGIN SUPERUSER INHERIT CREATEDB NOCREATEROLE REPLICATION;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER USER $DB_USER_ADMIN WITH PASSWORD $DB_PASSWORD_ADMIN;" | Out-Null

# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER DATABASE $DB_NAME OWNER TO $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER DATABASE $DB_NAME WITH OWNER = $DB_USER_ADMIN ENCODING = 'UTF8' TABLESPACE = pg_default CONNECTION LIMIT = -1;" | Out-Null

# docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER externalmktdata WITH LOGIN NOSUPERUSER INHERIT CREATEDB CREATEROLE NOREPLICATION;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER USER externalmktdata WITH PASSWORD 'externalmktdata';" | Out-Null

# # Configure the database
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER DATABASE $DB_NAME OWNER TO $DB_USER_ADMIN" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER DATABASE $DB_NAME WITH OWNER = $DB_USER_ADMIN ENCODING = 'UTF8' TABLESPACE = pg_default CONNECTION LIMIT = -1;" | Out-Null

# # Grant privileges on the database
# docker exec -it $CONTAINER_NAME psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER_ADMIN;" | Out-Null

# # Set the search_path for the users
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "ALTER ROLE $DB_USER_ADMIN IN DATABASE $DB_NAME SET search_path TO pegarules, pegadata, public;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER USER $DB_USER_ADMIN SET search_path TO externalmktdata, pegadata, public;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER USER externalmktdata SET search_path TO externalmktdata, pegadata, public;" | Out-Null

# # Create schemas and grant permissions within the database
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA pegarules AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegarules TO PUBLIC;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegarules TO $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA pegadata AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT USAGE ON SCHEMA pegadata TO externalmktdata;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegadata TO PUBLIC;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegadata TO $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA externalmktdata AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA externalmktdata TO externalmktdata;" | Out-Null
# docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA externalmktdata TO $DB_USER_ADMIN;" | Out-Null


$DB_USER_EXTERNAL = "externalmktdata"
$DB_EXTERNAL_PASSWORD = "externalmktdata"
# Create pegaadmin role
# docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE ROLE $DB_USER_ADMIN WITH LOGIN PASSWORD '$DB_ADMIN_PASSWORD' SUPERUSER INHERIT CREATEDB NOCREATEROLE REPLICATION;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE USER $DB_USER_ADMIN WITH LOGIN SUPERUSER INHERIT CREATEDB NOCREATEROLE REPLICATION;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER USER $DB_USER_ADMIN WITH PASSWORD '$DB_PASSWORD_ADMIN';" | Out-Null

# Create externalmktdata role
docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE ROLE $DB_USER_EXTERNAL WITH LOGIN NOSUPERUSER INHERIT CREATEDB CREATEROLE NOREPLICATION PASSWORD '$DB_EXTERNAL_PASSWORD';" | Out-Null

# Create pega database
# docker exec -it $CONTAINER_NAME psql -U postgres -c "CREATE DATABASE $DB_NAME WITH OWNER $DB_USER_ADMIN ENCODING = 'UTF8' TABLESPACE = pg_default CONNECTION LIMIT = -1;" | Out-Null

# Adjust ownership
docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER DATABASE $DB_NAME OWNER TO $DB_USER_ADMIN;" | Out-Null

# Grant privileges
docker exec -it $CONTAINER_NAME psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER_ADMIN;" | Out-Null

# Set search paths
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "ALTER ROLE $DB_USER_ADMIN IN DATABASE $DB_NAME SET search_path TO pegarules, pegadata, public;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER ROLE $DB_USER_ADMIN SET search_path TO externalmktdata, pegadata, public;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -c "ALTER ROLE $DB_USER_EXTERNAL SET search_path TO externalmktdata, pegadata, public;" | Out-Null

# Create schemas
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA pegarules AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegarules TO $DB_USER_ADMIN;" | Out-Null

docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA pegadata AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT USAGE ON SCHEMA pegadata TO $DB_USER_EXTERNAL;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA pegadata TO $DB_USER_ADMIN;" | Out-Null

docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "CREATE SCHEMA externalmktdata AUTHORIZATION $DB_USER_ADMIN;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA externalmktdata TO $DB_USER_EXTERNAL;" | Out-Null
docker exec -it $CONTAINER_NAME psql -U postgres -d $DB_NAME -c "GRANT ALL ON SCHEMA externalmktdata TO $DB_USER_ADMIN;" | Out-Null

Write-Host "✓ Database and user configured" -ForegroundColor Green

Write-Host ""
Write-Host "Testing database connection..." -ForegroundColor Yellow
docker exec -it $CONTAINER_NAME psql -U $DB_USER -d $DB_NAME -c "SELECT version();"

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "PostgreSQL setup complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Connection details:" -ForegroundColor Cyan
Write-Host "  - Host: localhost (from Windows)" -ForegroundColor White
Write-Host "  - Host: host.docker.internal (from Kubernetes)" -ForegroundColor White
Write-Host "  - Port: $DB_PORT" -ForegroundColor White
Write-Host "  - Database: $DB_NAME" -ForegroundColor White
Write-Host "  - Username: $DB_USER" -ForegroundColor White
Write-Host "  - Password: $DB_PASSWORD" -ForegroundColor White
Write-Host "  - Pega DB Admin Username : $DB_USER_ADMIN" -ForegroundColor White
Write-Host "  - Pega DB Admin Password : $DB_PASSWORD_ADMIN" -ForegroundColor White
Write-Host ""
Write-Host "JDBC URL: jdbc:postgresql://host.docker.internal:${DB_PORT}/${DB_NAME}" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. config\pega-minimal.yaml already uses this JDBC URL" -ForegroundColor White
Write-Host "  2. Update your Pega Docker credentials in that file" -ForegroundColor White
Write-Host "  3. Run .\03-deploy-addons.ps1" -ForegroundColor White
Write-Host ""
