# Veterinary Clinic Management System - Quick Start Script
# This script sets up the development environment and starts all services

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  VetClinic Management System - Quick Start Setup            ║" -ForegroundColor Cyan
Write-Host "║  Group 14 - CS 353 Database Systems Project                ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Function to check if a command exists
function CommandExists($command) {
    $null = Get-Command $command -ErrorAction SilentlyContinue
    return $?
}

# Check prerequisites
Write-Host "🔍 Checking Prerequisites..." -ForegroundColor Yellow
Write-Host ""

$prerequisites = @{
    "Git" = "git"
    "Docker" = "docker"
    "Docker Compose" = "docker-compose"
    "Python" = "python"
    "Node.js" = "node"
    "npm" = "npm"
}

$missingTools = @()

foreach ($tool in $prerequisites.GetEnumerator()) {
    if (CommandExists $tool.Value) {
        $version = & $tool.Value --version 2>$null | Select-Object -First 1
        Write-Host "✅ $($tool.Name): $version" -ForegroundColor Green
    } else {
        Write-Host "❌ $($tool.Name): NOT FOUND" -ForegroundColor Red
        $missingTools += $tool.Name
    }
}

Write-Host ""

if ($missingTools.Count -gt 0) {
    Write-Host "⚠️  Missing required tools:" -ForegroundColor Red
    foreach ($tool in $missingTools) {
        Write-Host "   - $tool" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Please install these tools first:" -ForegroundColor Yellow
    Write-Host "1. Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    Write-Host "2. Node.js: https://nodejs.org/" -ForegroundColor Yellow
    Write-Host "3. Python: https://www.python.org/" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "✅ All prerequisites installed!" -ForegroundColor Green
Write-Host ""

# Create .env file if it doesn't exist
Write-Host "📝 Setting up environment variables..." -ForegroundColor Yellow
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env" -Force
    Write-Host "✅ Created .env file from .env.example" -ForegroundColor Green
} else {
    Write-Host "✅ .env file already exists" -ForegroundColor Green
}

Write-Host ""

# Ask user for preferred setup method
Write-Host "🚀 Choose setup method:" -ForegroundColor Cyan
Write-Host "1. Docker (Recommended - all in containers)" -ForegroundColor White
Write-Host "2. Local Development (manual setup)" -ForegroundColor White
Write-Host ""
$choice = Read-Host "Enter choice (1 or 2)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "🐳 Starting Docker containers..." -ForegroundColor Cyan
        Write-Host ""
        
        # Check if Docker daemon is running
        try {
            docker ps > $null
            Write-Host "✅ Docker is running" -ForegroundColor Green
        } catch {
            Write-Host "❌ Docker daemon is not running. Please start Docker Desktop." -ForegroundColor Red
            Read-Host "Press Enter to exit"
            exit 1
        }
        
        Write-Host ""
        Write-Host "Building and starting services..." -ForegroundColor Yellow
        docker-compose up --build
        
        Write-Host ""
        Write-Host "✅ Services are running!" -ForegroundColor Green
        Write-Host ""
        Write-Host "📍 Service URLs:" -ForegroundColor Cyan
        Write-Host "   Frontend: http://localhost:5173" -ForegroundColor White
        Write-Host "   Backend API: http://localhost:5000" -ForegroundColor White
        Write-Host "   API Health: http://localhost:5000/health" -ForegroundColor White
        Write-Host "   Database Admin (pgAdmin): http://localhost:5050" -ForegroundColor White
        Write-Host "   Database: localhost:5432" -ForegroundColor White
        Write-Host ""
        Write-Host "📚 Admin Credentials (pgAdmin):" -ForegroundColor Yellow
        Write-Host "   Email: admin@vetclinic.com" -ForegroundColor White
        Write-Host "   Password: admin123" -ForegroundColor White
        Write-Host ""
        Write-Host "🛑 To stop services: Press Ctrl+C, then run 'docker-compose down'" -ForegroundColor Yellow
    }
    
    "2" {
        Write-Host ""
        Write-Host "🖥️ Local Development Setup" -ForegroundColor Cyan
        Write-Host ""
        
        # Backend Setup
        Write-Host "1️⃣  Setting up Backend..." -ForegroundColor Yellow
        Push-Location backend
        
        if (-not (Test-Path "venv")) {
            Write-Host "   Creating Python virtual environment..." -ForegroundColor Gray
            python -m venv venv
        }
        
        Write-Host "   Activating virtual environment..." -ForegroundColor Gray
        & "venv\Scripts\activate.ps1"
        
        Write-Host "   Installing Python dependencies..." -ForegroundColor Gray
        pip install -r requirements.txt
        
        Write-Host "✅ Backend setup complete" -ForegroundColor Green
        Pop-Location
        Write-Host ""
        
        # Frontend Setup
        Write-Host "2️⃣  Setting up Frontend..." -ForegroundColor Yellow
        Push-Location frontend
        
        Write-Host "   Installing Node dependencies..." -ForegroundColor Gray
        npm install
        
        Write-Host "✅ Frontend setup complete" -ForegroundColor Green
        Pop-Location
        Write-Host ""
        
        # Database Setup Instructions
        Write-Host "3️⃣  Setting up Database..." -ForegroundColor Yellow
        Write-Host "   ⚠️  Ensure PostgreSQL is running locally!" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "   Run these commands in PostgreSQL:" -ForegroundColor Gray
        Write-Host ""
        Write-Host "   psql -U postgres" -ForegroundColor Cyan
        Write-Host "   CREATE DATABASE vetclinic_db;" -ForegroundColor Cyan
        Write-Host "   CREATE USER vetclinic_user WITH PASSWORD 'secure_password';" -ForegroundColor Cyan
        Write-Host "   ALTER ROLE vetclinic_user SET client_encoding TO 'utf8';" -ForegroundColor Cyan
        Write-Host "   ALTER ROLE vetclinic_user SET default_transaction_isolation TO 'read committed';" -ForegroundColor Cyan
        Write-Host "   ALTER ROLE vetclinic_user SET default_transaction_deferrable TO on;" -ForegroundColor Cyan
        Write-Host "   ALTER ROLE vetclinic_user SET default_transaction_read_only TO off;" -ForegroundColor Cyan
        Write-Host "   GRANT ALL PRIVILEGES ON DATABASE vetclinic_db TO vetclinic_user;" -ForegroundColor Cyan
        Write-Host "   \q" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host "4️⃣  Running services in separate terminals:" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "   Terminal 1 (Backend):" -ForegroundColor Gray
        Write-Host "   cd backend" -ForegroundColor Cyan
        Write-Host "   venv\Scripts\activate" -ForegroundColor Cyan
        Write-Host "   python app.py" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "   Terminal 2 (Frontend):" -ForegroundColor Gray
        Write-Host "   cd frontend" -ForegroundColor Cyan
        Write-Host "   npm run dev" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "✅ Setup instructions displayed" -ForegroundColor Green
        
        Write-Host ""
        Write-Host "📍 Service URLs:" -ForegroundColor Cyan
        Write-Host "   Frontend: http://localhost:5173" -ForegroundColor White
        Write-Host "   Backend API: http://localhost:5000" -ForegroundColor White
        Write-Host "   Database: localhost:5432" -ForegroundColor White
    }
    
    default {
        Write-Host "Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "✨ Setup complete! Happy coding! ✨" -ForegroundColor Cyan
