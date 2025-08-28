# AI Chatbot Docker Deployment Script for Windows
# Usage: .\scripts\deploy.ps1

$ErrorActionPreference = "Stop"

Write-Host "🚀 AI Chatbot Docker Deployment" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green

# Check if .env exists
if (-not (Test-Path ".env")) {
    Write-Host "❌ .env file not found!" -ForegroundColor Red
    Write-Host "📝 Please copy .env.docker to .env and configure your environment variables:" -ForegroundColor Yellow
    Write-Host "   Copy-Item .env.docker .env" -ForegroundColor Cyan
    Write-Host "   notepad .env" -ForegroundColor Cyan
    exit 1
}

# Check if required environment variables are set
Write-Host "🔍 Checking environment variables..." -ForegroundColor Blue

$requiredVars = @("AUTH_SECRET", "XAI_API_KEY", "HETZNER_ACCESS_KEY", "HETZNER_SECRET_KEY", "HETZNER_BUCKET", "HETZNER_ENDPOINT")
$missingVars = @()

$envContent = Get-Content .env
foreach ($var in $requiredVars) {
    $found = $false
    foreach ($line in $envContent) {
        if ($line -match "^$var=(.+)$" -and $matches[1] -notmatch "^your-" -and $matches[1] -ne "") {
            $found = $true
            break
        }
    }
    if (-not $found) {
        $missingVars += $var
    }
}

if ($missingVars.Count -gt 0) {
    Write-Host "❌ Missing or incomplete environment variables:" -ForegroundColor Red
    foreach ($var in $missingVars) {
        Write-Host "   - $var" -ForegroundColor Red
    }
    Write-Host "📝 Please update your .env file with the correct values." -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Environment variables OK" -ForegroundColor Green

# Check if Docker is running
try {
    docker info | Out-Null
    Write-Host "✅ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker is not running. Please start Docker first." -ForegroundColor Red
    exit 1
}

# Build and start services
Write-Host "🏗️  Building and starting services..." -ForegroundColor Blue
try {
    docker-compose down 2>$null
} catch {
    # Ignore errors if services weren't running
}

docker-compose up -d --build

# Wait for services to be ready
Write-Host "⏳ Waiting for services to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Check service health
Write-Host "🏥 Checking service health..." -ForegroundColor Blue
$status = docker-compose ps
if ($status -match "unhealthy") {
    Write-Host "❌ Some services are unhealthy:" -ForegroundColor Red
    docker-compose ps
    Write-Host "📋 Check logs with: docker-compose logs" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ All services are healthy" -ForegroundColor Green

# Show status
Write-Host "📊 Service Status:" -ForegroundColor Blue
docker-compose ps

Write-Host ""
Write-Host "🎉 Deployment successful!" -ForegroundColor Green
Write-Host "🌐 Application URL: http://localhost:3000" -ForegroundColor Cyan
Write-Host "📋 View logs: docker-compose logs -f" -ForegroundColor Yellow
Write-Host "🛑 Stop services: docker-compose down" -ForegroundColor Yellow
