# Docker Deployment Guide

This guide will help you deploy the AI Chatbot locally using Docker with Hetzner Object Storage.

## Prerequisites

1. **Docker & Docker Compose** installed on your system
2. **Hetzner Cloud Account** with Object Storage configured
3. **xAI API Key** from https://console.x.ai/

## Setup Instructions

### 1. Clone and Setup Environment

```bash
# Copy the Docker environment template
cp .env.docker .env

# Edit the .env file with your actual values
nano .env
```

### 2. Configure Hetzner Object Storage

1. Log in to [Hetzner Cloud Console](https://console.hetzner.cloud/)
2. Navigate to **Object Storage** → **Buckets**
3. Create a new bucket (e.g., `ai-chatbot-storage`)
4. Go to **API Tokens** and create a new token with Object Storage permissions
5. Note down:
   - Access Key ID
   - Secret Access Key
   - Bucket name
   - Region (e.g., `eu-central`)
   - Endpoint URL

### 3. Environment Variables

Update your `.env` file with the following values:

```bash
# Generate a secure auth secret
AUTH_SECRET=your-super-secret-auth-key

# Your xAI API key
XAI_API_KEY=your-xai-api-key

# Hetzner Object Storage credentials
HETZNER_ACCESS_KEY=your-hetzner-access-key
HETZNER_SECRET_KEY=your-hetzner-secret-key
HETZNER_REGION=eu-central
HETZNER_BUCKET=your-bucket-name
HETZNER_ENDPOINT=https://your-bucket-name.eu-central.hetznerobjects.com
```

### 4. Deploy with Docker Compose

```bash
# Build and start all services
docker-compose up -d

# View logs
docker-compose logs -f app

# Stop services
docker-compose down
```

### 5. Access the Application

- **Application**: http://localhost:3000
- **PostgreSQL**: localhost:5432 (username: postgres, password: postgres)
- **Redis**: localhost:6379

## Services Included

### Application (ai-chatbot-app)
- **Port**: 3000
- **Dependencies**: PostgreSQL, Redis
- **Features**: 
  - Automatic database migrations on startup
  - File uploads to Hetzner Object Storage
  - User authentication with NextAuth
  - Chat functionality with xAI integration

### PostgreSQL (ai-chatbot-postgres)
- **Port**: 5432
- **Database**: ai_chatbot
- **Username**: postgres
- **Password**: postgres
- **Volume**: `postgres_data` for data persistence

### Redis (ai-chatbot-redis)
- **Port**: 6379
- **Volume**: `redis_data` for data persistence

## File Storage

The application now uses **Hetzner Object Storage** (S3-compatible) instead of Vercel Blob:

- Files are uploaded to your Hetzner bucket under the `uploads/` prefix
- Files are publicly accessible via your Hetzner Object Storage URL
- Supported file types: JPEG, PNG (max 5MB)

## Database Management

The application automatically runs database migrations on startup. For manual database operations:

```bash
# Enter the app container
docker exec -it ai-chatbot-app sh

# Run migrations manually
npx tsx lib/db/migrate.ts

# Access database directly
docker exec -it ai-chatbot-postgres psql -U postgres -d ai_chatbot
```

## Troubleshooting

### Application won't start
1. Check that all environment variables are set correctly
2. Ensure Hetzner Object Storage credentials are valid
3. Verify database connectivity: `docker-compose logs postgres`

### File uploads failing
1. Verify Hetzner Object Storage credentials
2. Check bucket permissions (should allow public read)
3. Ensure bucket endpoint URL is correct

### Database connection issues
1. Wait for PostgreSQL to be ready (check health status)
2. Verify POSTGRES_URL format: `postgresql://postgres:postgres@postgres:5432/ai_chatbot`

### View logs
```bash
# All services
docker-compose logs

# Specific service
docker-compose logs app
docker-compose logs postgres
docker-compose logs redis
```

## Production Considerations

1. **Security**:
   - Change default PostgreSQL credentials
   - Use strong AUTH_SECRET (generate with `openssl rand -base64 32`)
   - Enable HTTPS with reverse proxy (nginx/traefik)

2. **Performance**:
   - Configure PostgreSQL with appropriate memory settings
   - Set up Redis persistence configuration
   - Consider using external managed databases for production

3. **Monitoring**:
   - Add health checks
   - Set up log aggregation
   - Monitor resource usage

4. **Backup**:
   - Regular PostgreSQL backups
   - Hetzner Object Storage versioning
   - Volume backup strategy

## Updating the Application

```bash
# Pull latest changes
git pull

# Rebuild and restart
docker-compose down
docker-compose up -d --build
```

The application will automatically run any new database migrations on startup.
