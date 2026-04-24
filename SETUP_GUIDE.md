# Veterinary Clinic Webapp - Complete Setup Guide

**Project Tech Stack:**
- **Database:** PostgreSQL 14+
- **Backend:** Python 3.9+ with Flask
- **Frontend:** React 18+ with Vite
- **Environment:** Docker & Docker Compose
- **Container Orchestration:** Docker Compose

---

## 📋 TABLE OF CONTENTS

1. [Prerequisites Installation](#prerequisites-installation)
2. [Project Structure](#project-structure)
3. [Docker Setup](#docker-setup)
4. [Backend Setup](#backend-setup)
5. [Frontend Setup](#frontend-setup)
6. [Development Workflow](#development-workflow)
7. [Troubleshooting](#troubleshooting)

---

## PREREQUISITES INSTALLATION

### Required Software

Install the following before proceeding:

#### 1. **Git** (Version Control)
- **Windows/Mac/Linux:** https://git-scm.com/download
- **Verify:** Open terminal/PowerShell and run `git --version`

#### 2. **Docker Desktop** (Container Runtime)
- **Windows/Mac:** https://www.docker.com/products/docker-desktop
- **Linux:** Follow official Docker docs
- **Verify:** Run `docker --version` and `docker-compose --version`
- **Important:** Start Docker Desktop before proceeding

#### 3. **Node.js & npm** (Frontend tooling)
- **Download:** https://nodejs.org/ (LTS version recommended)
- **Verify:** Run `node --version` and `npm --version`

#### 4. **Python 3.9+** (Backend runtime)
- **Download:** https://www.python.org/downloads/
- **Verify:** Run `python --version` and `pip --version`
- **Important (Windows):** Check "Add Python to PATH" during installation

#### 5. **Git** (Already installed if you can run `git --version`)

#### 6. **VS Code** (Optional but recommended)
- https://code.visualstudio.com/

---

## PROJECT STRUCTURE

After setup, your project should look like:

```
vetclinic/
├── docker-compose.yml          # Container orchestration
├── Dockerfile.backend           # Python backend image
├── .env.example                 # Environment variables template
├── README.md                    # Project documentation
│
├── backend/                     # Flask Python application
│   ├── app.py                   # Main Flask app entry point
│   ├── requirements.txt         # Python dependencies
│   ├── .env                     # Backend environment variables
│   ├── config.py                # Configuration settings
│   ├── database/
│   │   ├── __init__.py
│   │   ├── init_db.sql          # Database schema
│   │   └── connection.py        # DB connection handler
│   ├── api/
│   │   ├── __init__.py
│   │   ├── routes.py            # API endpoints
│   │   ├── auth.py              # Authentication
│   │   └── users.py             # User management endpoints
│   └── utils/
│       ├── __init__.py
│       └── helpers.py           # Helper functions
│
├── frontend/                    # React application
│   ├── index.html
│   ├── package.json
│   ├── vite.config.js
│   ├── src/
│   │   ├── main.jsx
│   │   ├── App.jsx
│   │   ├── components/
│   │   ├── pages/
│   │   ├── services/
│   │   └── styles/
│   └── public/
│
├── database/                    # Database initialization
│   ├── schema.sql               # Create tables
│   ├── views.sql                # Create views
│   ├── triggers.sql             # Create triggers
│   ├── constraints.sql          # Add constraints
│   └── seed_data.sql            # Sample data (optional)
│
└── docs/                        # Documentation
    ├── API.md
    ├── DATABASE.md
    └── DEPLOYMENT.md
```

---

## DOCKER SETUP

### Step 1: Create Docker Compose Configuration

Create `docker-compose.yml` in project root:

```yaml
version: '3.8'

services:
  # PostgreSQL Database
  db:
    image: postgres:14-alpine
    container_name: vetclinic_db
    environment:
      POSTGRES_DB: vetclinic_db
      POSTGRES_USER: vetclinic_user
      POSTGRES_PASSWORD: secure_password_change_this
      POSTGRES_INITDB_ARGS: "--encoding=UTF8 --locale=en_US.UTF-8"
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./database:/docker-entrypoint-initdb.d
    networks:
      - vetclinic_network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U vetclinic_user -d vetclinic_db"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Python Flask Backend
  backend:
    build:
      context: .
      dockerfile: Dockerfile.backend
    container_name: vetclinic_backend
    environment:
      FLASK_APP: app.py
      FLASK_ENV: development
      DATABASE_URL: postgresql://vetclinic_user:secure_password_change_this@db:5432/vetclinic_db
      PYTHONUNBUFFERED: 1
    ports:
      - "5000:5000"
    volumes:
      - ./backend:/app
    depends_on:
      db:
        condition: service_healthy
    networks:
      - vetclinic_network
    command: flask run --host=0.0.0.0

  # React Frontend (Development)
  frontend:
    image: node:18-alpine
    container_name: vetclinic_frontend
    working_dir: /app
    volumes:
      - ./frontend:/app
      - /app/node_modules
    ports:
      - "5173:5173"
    environment:
      VITE_API_URL: http://localhost:5000
    networks:
      - vetclinic_network
    command: sh -c "npm install && npm run dev"

volumes:
  postgres_data:
    driver: local

networks:
  vetclinic_network:
    driver: bridge
```

### Step 2: Create Backend Dockerfile

Create `Dockerfile.backend`:

```dockerfile
FROM python:3.9-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install Python dependencies
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy backend code
COPY backend/ .

EXPOSE 5000

CMD ["flask", "run", "--host=0.0.0.0"]
```

---

## BACKEND SETUP (Python/Flask)

### Step 1: Create Backend Directory Structure

```powershell
mkdir backend
cd backend
```

### Step 2: Create Python Virtual Environment

```powershell
# Create virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate
```

### Step 3: Create requirements.txt

Create `backend/requirements.txt`:

```
Flask==2.3.2
Flask-CORS==4.0.0
psycopg2-binary==2.9.6
python-dotenv==1.0.0
SQLAlchemy==2.0.19
alembic==1.11.1
Flask-SQLAlchemy==3.0.5
requests==2.31.0
gunicorn==20.1.0
```

### Step 4: Install Dependencies

```powershell
pip install -r requirements.txt
```

### Step 5: Create Flask App Structure

Create `backend/app.py`:

```python
from flask import Flask
from flask_cors import CORS
import os
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
CORS(app)

# Configuration
app.config['SQLALCHEMY_DATABASE_URI'] = os.getenv(
    'DATABASE_URL',
    'postgresql://vetclinic_user:secure_password@localhost:5432/vetclinic_db'
)
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

# Initialize database
from database.connection import db
db.init_app(app)

# Register blueprints
from api.routes import api_bp
app.register_blueprint(api_bp, url_prefix='/api')

@app.route('/health')
def health():
    return {'status': 'healthy'}, 200

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
```

### Step 6: Create .env File

Create `backend/.env`:

```
FLASK_ENV=development
DATABASE_URL=postgresql://vetclinic_user:secure_password@localhost:5432/vetclinic_db
API_PORT=5000
DEBUG=True
```

---

## FRONTEND SETUP (React/Vite)

### Step 1: Create React Project with Vite

```powershell
npm create vite@latest frontend -- --template react
cd frontend
npm install
```

### Step 2: Install Additional Dependencies

```powershell
npm install axios react-router-dom zustand
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p
```

### Step 3: Create .env File

Create `frontend/.env`:

```
VITE_API_URL=http://localhost:5000
VITE_APP_NAME=VetClinic
```

### Step 4: Configure Vite

Update `frontend/vite.config.js`:

```javascript
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    host: '0.0.0.0',
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true,
      }
    }
  }
})
```

---

## DEVELOPMENT WORKFLOW

### Method 1: Docker Compose (Recommended)

```powershell
# Start all services
docker-compose up

# In another terminal, initialize database
docker-compose exec db psql -U vetclinic_user -d vetclinic_db -f /docker-entrypoint-initdb.d/schema.sql

# Stop all services
docker-compose down

# View logs
docker-compose logs -f backend
docker-compose logs -f frontend
```

### Method 2: Local Development (Without Docker)

#### Terminal 1 - Database
```powershell
# Ensure PostgreSQL is running locally
# Create database: vetclinic_db with user: vetclinic_user
```

#### Terminal 2 - Backend
```powershell
cd backend
venv\Scripts\activate
python app.py
# Runs on http://localhost:5000
```

#### Terminal 3 - Frontend
```powershell
cd frontend
npm run dev
# Runs on http://localhost:5173
```

---

## KEY COMMANDS REFERENCE

### Docker Commands
```powershell
# Build all images
docker-compose build

# Start all services
docker-compose up

# Start in background
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# SSH into container
docker-compose exec backend bash
docker-compose exec db psql -U vetclinic_user -d vetclinic_db

# Restart a service
docker-compose restart backend
```

### Backend Commands
```powershell
# Activate virtual environment
venv\Scripts\activate

# Run Flask app
python app.py

# Run with specific port
flask run --port 5000

# Database migrations
flask db init
flask db migrate -m "Initial migration"
flask db upgrade
```

### Frontend Commands
```powershell
# Development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview

# Install dependencies
npm install
```

---

## TROUBLESHOOTING

### PostgreSQL Connection Issues
- Verify PostgreSQL is running: `pg_isready`
- Check connection string in `.env`
- Ensure port 5432 is not blocked

### Docker Issues
- Restart Docker Desktop completely
- Remove containers: `docker-compose down -v`
- Rebuild images: `docker-compose build --no-cache`

### Port Already in Use
```powershell
# Find process using port
netstat -ano | findstr 5000

# Kill process
taskkill /PID <PID> /F

# Or change port in docker-compose.yml or vite.config.js
```

### CORS Errors
- Ensure Flask-CORS is installed
- Check `CORS(app)` is called in app.py
- Verify frontend URL in CORS configuration

---

## NEXT STEPS

1. ✅ Install all prerequisites
2. ✅ Clone/create project repository
3. ✅ Run `docker-compose up` to start services
4. ✅ Create database schema using SQL files
5. ✅ Test API health endpoint: `http://localhost:5000/health`
6. ✅ Test Frontend: `http://localhost:5173`
7. ✅ Begin development

---

## Additional Resources

- **Flask Documentation:** https://flask.palletsprojects.com/
- **React Documentation:** https://react.dev/
- **PostgreSQL Documentation:** https://www.postgresql.org/docs/
- **Docker Documentation:** https://docs.docker.com/
- **Vite Documentation:** https://vitejs.dev/

