#!/bin/bash

# AI Chatbot Docker Deployment Script

set -e

echo "🚀 AI Chatbot Docker Deployment"
echo "================================"

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ .env file not found!"
    echo "📝 Please copy .env.docker to .env and configure your environment variables:"
    echo "   cp .env.docker .env"
    echo "   nano .env"
    exit 1
fi

# Check if required environment variables are set
echo "🔍 Checking environment variables..."

required_vars=("AUTH_SECRET" "XAI_API_KEY" "HETZNER_ACCESS_KEY" "HETZNER_SECRET_KEY" "HETZNER_BUCKET" "HETZNER_ENDPOINT")
missing_vars=()

for var in "${required_vars[@]}"; do
    if ! grep -q "^${var}=" .env || grep -q "^${var}=$" .env || grep -q "^${var}=your-" .env; then
        missing_vars+=("$var")
    fi
done

if [ ${#missing_vars[@]} -ne 0 ]; then
    echo "❌ Missing or incomplete environment variables:"
    for var in "${missing_vars[@]}"; do
        echo "   - $var"
    done
    echo "📝 Please update your .env file with the correct values."
    exit 1
fi

echo "✅ Environment variables OK"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

echo "✅ Docker is running"

# Build and start services
echo "🏗️  Building and starting services..."
docker-compose down 2>/dev/null || true
docker-compose up -d --build

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check service health
echo "🏥 Checking service health..."
if docker-compose ps | grep -q "unhealthy"; then
    echo "❌ Some services are unhealthy:"
    docker-compose ps
    echo "📋 Check logs with: docker-compose logs"
    exit 1
fi

echo "✅ All services are healthy"

# Show status
echo "📊 Service Status:"
docker-compose ps

echo ""
echo "🎉 Deployment successful!"
echo "🌐 Application URL: http://localhost:3000"
echo "📋 View logs: docker-compose logs -f"
echo "🛑 Stop services: docker-compose down"
