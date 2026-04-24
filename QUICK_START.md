# 🚀 QUICK START - VetClinic Project Setup

**Last Updated**: April 21, 2026  
**Group**: 14 - Database Systems (CS 353)

---

## ⚡ 5-MINUTE DOCKER SETUP (Recommended)

### Step 1: Install Docker Desktop
- **Download**: https://www.docker.com/products/docker-desktop
- **Install** and start Docker
- Verify: Open PowerShell, run `docker --version`

### Step 2: Navigate to Project
```powershell
cd C:\Users\ahmet\OneDrive\Masaüstü\CS\Database\database project\vetclinic
```

### Step 3: Run Quick Start Script
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
.\setup.ps1
# Select option 1 for Docker setup
```

### Step 4: Wait for Services to Start
- First run takes 2-3 minutes
- Watch for "All services running" message

### Step 5: Access Services
- **Frontend**: http://localhost:5173
- **Backend**: http://localhost:5000
- **Database Admin**: http://localhost:5050

### Step 6: Stop Services
- Press `Ctrl+C` in terminal
- Run `docker-compose down` to stop all containers

---

## 💻 FOR LOCAL DEVELOPMENT (Without Docker)

### Prerequisites Installation

**1. Python (if not installed)**
- Download: https://www.python.org/downloads/
- ✅ Check "Add Python to PATH" during installation
- Verify: `python --version`

**2. Node.js (if not installed)**
- Download: https://nodejs.org/ (LTS version)
- Verify: `node --version` and `npm --version`

**3. PostgreSQL (if not installed)**
- Download: https://www.postgresql.org/download/
- During installation, set postgres password
- Verify: `psql --version`

### Setup Steps

**Terminal 1 - Create Database**
```powershell
# Start PostgreSQL command line
psql -U postgres

# Run these commands
CREATE DATABASE vetclinic_db;
CREATE USER vetclinic_user WITH PASSWORD 'secure_password';
ALTER ROLE vetclinic_user SET client_encoding TO 'utf8';
ALTER ROLE vetclinic_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE vetclinic_user SET default_transaction_deferrable TO on;
ALTER ROLE vetclinic_user SET default_transaction_read_only TO off;
GRANT ALL PRIVILEGES ON DATABASE vetclinic_db TO vetclinic_user;
\q
```

**Terminal 2 - Start Backend**
```powershell
cd backend

# Create and activate virtual environment
python -m venv venv
venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run Flask app
python app.py
# Backend will run on http://localhost:5000
```

**Terminal 3 - Start Frontend**
```powershell
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev
# Frontend will run on http://localhost:5173
```

---

## 📁 PROJECT STRUCTURE

```
vetclinic/
├── backend/                 # Python Flask API
│   ├── app.py              # Entry point
│   ├── requirements.txt     # Dependencies
│   ├── .env                # Config (created from .env.example)
│   ├── api/                # Route handlers
│   ├── database/           # DB connection
│   └── utils/              # Helpers
│
├── frontend/               # React + Vite UI
│   ├── src/
│   ├── package.json
│   └── vite.config.js
│
├── database/               # SQL files
│   ├── schema.sql         # Tables (✅ COMPLETE)
│   ├── views.sql          # Views (✅ COMPLETE)
│   └── triggers.sql       # Triggers (✅ COMPLETE)
│
├── docker-compose.yml      # Container config (✅ COMPLETE)
├── Dockerfile.backend      # Backend image (✅ COMPLETE)
├── .env.example           # Env template (✅ COMPLETE)
├── README.md              # Project docs (✅ COMPLETE)
├── SETUP_GUIDE.md         # Detailed setup (✅ COMPLETE)
├── setup.ps1              # Quick start script (✅ COMPLETE)
└── docs/                  # Additional docs
```

---

## ✅ WHAT'S ALREADY COMPLETED

### Infrastructure (100% Complete)
- ✅ Docker setup with 5 services (PostgreSQL, Backend, Frontend, pgAdmin, Network)
- ✅ Environment configuration (.env files)
- ✅ Python Flask application skeleton with health endpoint
- ✅ Database connection module

### Database (100% Complete)
- ✅ **Schema** (26 tables with proper relationships, constraints, indices)
- ✅ **Views** (6 views for dashboards, analytics, alerts)
- ✅ **Triggers** (10 business logic triggers)
- ✅ **Constraints** (Email validation, stock management, rating ranges, etc.)

### Documentation (100% Complete)
- ✅ Setup guide (comprehensive 200+ lines)
- ✅ README with project overview
- ✅ Quick reference guide (this file)
- ✅ API endpoint planning

### Frontend Scaffolding (✅ Ready)
- ✅ Vite configuration
- ✅ React project structure

---

## 🔨 NEXT STEPS FOR YOUR TEAM

### Immediate (This Week)
1. ✅ All team members should run `docker-compose up` to verify setup works
2. ✅ Test that all services start correctly
3. ✅ Verify database connection in pgAdmin (http://localhost:5050)
4. ✅ Read through the database schema to understand relationships

### Phase 1: Backend API (2-3 weeks)
```python
# Implement these endpoints (in backend/api/routes.py):
POST   /api/auth/login
POST   /api/auth/register
GET    /api/users
GET    /api/pets
POST   /api/pets
GET    /api/appointments
POST   /api/appointments
PUT    /api/appointments/{id}
DELETE /api/appointments/{id}
GET    /api/medicines
GET    /api/invoices
# ... and 10+ more
```

### Phase 2: Frontend UI (2-3 weeks)
```
Implement React pages for:
- Login & Registration
- Pet Management
- Appointment Booking
- Medical Records
- Inventory Dashboard
- Billing System
- Reports & Analytics
```

### Phase 3: Integration & Testing (1-2 weeks)
- Connect frontend to backend API
- Database transaction testing
- Error handling & validation
- Performance optimization

### Phase 4: Deployment (1 week)
- Production Docker setup
- Security hardening
- Database backups
- Documentation finalization

---

## 🔑 KEY COMMANDS

### Docker Commands
```powershell
docker-compose up              # Start all services
docker-compose up -d           # Start in background
docker-compose down            # Stop all services
docker-compose logs -f         # View logs
docker-compose exec backend bash
docker-compose restart backend
```

### Backend Commands
```powershell
cd backend
python app.py                  # Run Flask app
pip install -r requirements.txt # Install dependencies
python -m pip freeze > requirements.txt # Update dependencies
```

### Frontend Commands
```powershell
cd frontend
npm run dev                    # Development server
npm run build                  # Production build
npm install                    # Install dependencies
npm run preview               # Preview production build
```

### Database Commands
```powershell
# Access database
psql -U vetclinic_user -d vetclinic_db

# List tables
\dt

# Execute SQL file
\i database/schema.sql

# View specific table
SELECT * FROM "user";
\q
```

---

## 🐛 TROUBLESHOOTING

### Docker Won't Start
```powershell
# 1. Ensure Docker Desktop is running
# 2. Check disk space (need ~5GB)
# 3. View detailed errors
docker-compose logs -f
# 4. Full restart
docker-compose down -v
docker-compose up --build
```

### Port Already in Use
```powershell
# Find process using port
netstat -ano | findstr :5000

# Kill process (replace PID)
taskkill /PID 12345 /F

# Or change ports in docker-compose.yml
```

### Database Connection Failed
```
❌ Error: could not connect to server: Connection refused
✅ Solution: Wait 30 seconds for PostgreSQL to initialize
✅ Solution: Check DATABASE_URL in .env file
✅ Solution: View database logs: docker-compose logs db
```

### Frontend Blank Page
```
❌ Error: API requests failing / CORS errors
✅ Solution: Verify backend is running: http://localhost:5000/health
✅ Solution: Check VITE_API_URL in frontend/.env
✅ Solution: Clear browser cache (Ctrl+Shift+Delete)
```

---

## 📚 IMPORTANT FILES TO UNDERSTAND

1. **database/schema.sql** (500+ lines)
   - All 26 tables
   - Relationships and foreign keys
   - Indices for performance
   - Constraints for data integrity

2. **database/triggers.sql** (400+ lines)
   - Business logic automation
   - Stock management
   - Invoice generation
   - Appointment validation

3. **database/views.sql** (300+ lines)
   - Dashboard views
   - Analytics queries
   - Admin reports

4. **docker-compose.yml**
   - Container configuration
   - Environment variables
   - Port mappings
   - Volume persistence

---

## 💡 DEVELOPMENT TIPS

### Local Testing
```python
# Test database connection
import psycopg2
conn = psycopg2.connect("dbname=vetclinic_db user=vetclinic_user password=secure_password host=localhost")
print("Connected!")
```

### API Testing
```bash
# Test health endpoint
curl http://localhost:5000/health

# Test with body
curl -X POST http://localhost:5000/api/users \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com"}'
```

### View Database in pgAdmin
1. Go to http://localhost:5050
2. Login: admin@vetclinic.com / admin123
3. Add server: name="VetClinic", host="db", user="vetclinic_user", password="secure_password"
4. Browse tables and run queries

---

## 📞 TEAM COORDINATION

### Code Organization
- **Backend API Routes**: `backend/api/routes.py` (divided by entity)
- **Frontend Components**: `frontend/src/components/` (one per feature)
- **Database Queries**: Document in `docs/SQL_QUERIES.md`

### Communication
- Review `SETUP_GUIDE.md` before asking setup questions
- Log issues with `docker-compose logs` output
- Keep `.env` file **NEVER** in Git (git already added to `.gitignore`)

### Git Workflow
```powershell
git status
git add .
git commit -m "Feature: Add user authentication API endpoints"
git push
```

---

## ✨ YOU'RE READY TO START!

Everything is set up and ready. Your team can now:

1. ✅ Run the project locally with just `docker-compose up`
2. ✅ Understand the complete database design
3. ✅ Start implementing API endpoints
4. ✅ Build React components
5. ✅ Deploy to production when ready

---

**Questions?** Check the `SETUP_GUIDE.md` for more details.

**Ready to code?** Start with the backend API routes! 🎉
