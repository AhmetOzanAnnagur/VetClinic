# Veterinary Clinic Management System

**Group 14 - CS 353 Database Systems Term Project**

Group Members:
- Ceyda Yıldırım (22202206)
- İsmail Yağız Güven (22302973)
- Berke İsmail Erhan Asıl (22203732)
- İzzet Yağızefe Sungurlu (22202399)
- Ahmet Ozan Annagür (22202560)

---

## 📋 Project Overview

A comprehensive web-based veterinary clinic chain management system designed to handle:
- **Multi-branch operations** across multiple locations
- **Appointment scheduling** with veterinarian assignment
- **Pet medical records** with vaccination tracking
- **Inventory management** for medicines and supplies
- **Billing & payments** for services and medications
- **Boarding operations** for pet accommodation

---

## 🏗️ Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| **Database** | PostgreSQL | 14+ |
| **Backend** | Python/Flask | 3.9+ / 2.3+ |
| **Frontend** | React/Vite | 18+ / 4+ |
| **Containerization** | Docker | Latest |
| **API** | RESTful JSON | - |

---

## 📁 Project Structure

```
vetclinic/
├── backend/                 # Flask Python backend
│   ├── app.py              # Main application
│   ├── requirements.txt     # Python dependencies
│   ├── .env                # Environment variables
│   ├── api/                # API blueprints
│   ├── database/           # DB connection
│   └── utils/              # Helper functions
├── frontend/               # React application
│   ├── src/
│   ├── package.json
│   └── vite.config.js
├── database/               # Database initialization
│   ├── schema.sql         # Table creation
│   ├── views.sql          # Database views
│   ├── triggers.sql       # Triggers & constraints
│   └── seed_data.sql      # Sample data (optional)
├── docs/                   # Documentation
├── docker-compose.yml      # Container orchestration
├── Dockerfile.backend      # Backend image
└── SETUP_GUIDE.md         # Detailed setup guide
```

---

## 🚀 Quick Start (Docker - Recommended)

### Prerequisites
- **Docker Desktop**: https://www.docker.com/products/docker-desktop
- **Git**: https://git-scm.com/
- At least 6GB free disk space

### Steps

1. **Clone/Navigate to project**
   ```bash
   cd vetclinic
   ```

2. **Create environment file**
   ```bash
   cp .env.example .env
   # Edit .env if needed (optionally change passwords)
   ```

3. **Start all services**
   ```bash
   docker-compose up --build
   ```
   
   First run will take 2-3 minutes to build images and initialize the database.

4. **Access the application**
   - **Frontend**: http://localhost:5173
   - **Backend API**: http://localhost:5000
   - **Database Admin (pgAdmin)**: http://localhost:5050
   - **API Health**: http://localhost:5000/health

5. **Stop services**
   ```bash
   docker-compose down
   ```

---

## 💻 Local Development (Without Docker)

### Prerequisites
- Python 3.9+
- Node.js 18+ & npm
- PostgreSQL 14+

### Steps

**Terminal 1 - Database Setup**
```bash
# Ensure PostgreSQL is running
# Create database and user:
psql -U postgres
CREATE DATABASE vetclinic_db;
CREATE USER vetclinic_user WITH PASSWORD 'secure_password';
ALTER ROLE vetclinic_user SET client_encoding TO 'utf8';
ALTER ROLE vetclinic_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE vetclinic_user SET default_transaction_deferrable TO on;
ALTER ROLE vetclinic_user SET default_transaction_read_only TO off;
GRANT ALL PRIVILEGES ON DATABASE vetclinic_db TO vetclinic_user;
\q
```

**Terminal 2 - Backend**
```bash
cd backend
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run Flask app
python app.py
# Backend runs on http://localhost:5000
```

**Terminal 3 - Frontend**
```bash
cd frontend
npm install
npm run dev
# Frontend runs on http://localhost:5173
```

---

## 📊 Database Schema Overview

### Core Tables
- **user** - All system users
- **veterinarian** - Vet-specific details
- **pet_owner** - Pet owner profiles
- **manager** - Clinic manager details
- **branch** - Clinic branch locations
- **pet** - Pet information
- **appointment** - Appointment scheduling
- **visit** - Appointment execution records
- **medical_record** - Pet health records

### Inventory & Billing
- **medicine** - Medicine database
- **stocks** - Inventory per branch
- **vaccine** - Vaccination types
- **invoice** - Billing records
- **payment** - Payment records

### Additional Features
- **boarding_room** - Pet accommodation
- **vaccination_record** - Pet vaccination history
- **referral** - Inter-clinic referrals
- **vet_review** - Service reviews

---

## 🔄 Database Features

### Views (6 total)
- `BranchAppointmentScheduleView` - Daily appointment dashboard
- `PetMedicalHistoryView` - Animal medical timeline
- `BranchStockAlertView` - Low inventory alerts
- `OverdueVaccinationsView` - Vaccination compliance
- `VetRevenueReportView` - Performance tracking
- `VaccinationComplianceView` - Compliance analytics

### Triggers (10 total)
- Double-booking prevention
- Stock deduction on prescription
- Invoice generation on visit completion
- Room occupancy status updates
- Automatic timestamp updates
- ... and more

### Constraints
- Email format validation
- Stock quantity non-negative
- Future appointment dates
- Rating range (1-5)
- Unique identifiers (license, vaccine name)

---

## 🔐 Security Features

- **Role-based access control** (RBAC)
- **Parameterized SQL queries** (prevent SQL injection)
- **Password hashing** (implement on deployment)
- **Environment variables** for sensitive data
- **CORS configuration** for API access
- **Input validation** on all endpoints

---

## 📝 API Endpoints (To Be Implemented)

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration
- `POST /api/auth/logout` - User logout

### Users
- `GET /api/users` - List all users
- `GET /api/users/:id` - Get user details
- `PUT /api/users/:id` - Update user
- `DELETE /api/users/:id` - Delete user

### Pets
- `GET /api/pets` - List pets
- `GET /api/pets/:id` - Get pet details
- `POST /api/pets` - Create pet
- `PUT /api/pets/:id` - Update pet

### Appointments
- `GET /api/appointments` - List appointments
- `POST /api/appointments` - Book appointment
- `PUT /api/appointments/:id` - Update appointment
- `DELETE /api/appointments/:id` - Cancel appointment

### Medicines & Inventory
- `GET /api/medicines` - List medicines
- `GET /api/stocks` - Check inventory
- `PUT /api/stocks/:id` - Update stock

... and more

---

## 🐛 Troubleshooting

### Docker Issues
- **Port already in use**: Change ports in `docker-compose.yml`
- **Container won't start**: Run `docker-compose logs -f` to see errors
- **Database connection failing**: Wait 30 seconds for PostgreSQL to fully start

### Backend Issues
- **ModuleNotFoundError**: Run `pip install -r requirements.txt`
- **Database connection error**: Verify `.env` DATABASE_URL
- **Port 5000 in use**: Run `lsof -i :5000` and kill process

### Frontend Issues
- **npm ERR! code**: Delete `node_modules` and `package-lock.json`, then `npm install`
- **Port 5173 in use**: Change port in `vite.config.js`
- **API connection errors**: Verify `VITE_API_URL` in `.env`

---

## 📚 Documentation

- **[SETUP_GUIDE.md](./SETUP_GUIDE.md)** - Detailed environment setup
- **[Database Schema](./database/schema.sql)** - SQL table definitions
- **[API Documentation](./docs/API.md)** - Endpoint specifications (to be created)
- **[Deployment Guide](./docs/DEPLOYMENT.md)** - Production deployment (to be created)

---

## ✅ Development Checklist

- [ ] Database migration and initialization
- [ ] Backend API endpoints implementation
- [ ] Frontend component development
- [ ] Authentication & Authorization
- [ ] Error handling and validation
- [ ] Testing (unit & integration)
- [ ] Performance optimization
- [ ] Security hardening
- [ ] Deployment setup
- [ ] Documentation completion

---

## 📋 Testing

### Database Tests
```bash
# Test connection
docker-compose exec db psql -U vetclinic_user -d vetclinic_db -c "SELECT 1;"
```

### API Health Check
```bash
# Check backend health
curl http://localhost:5000/health
```

### Frontend Tests
```bash
cd frontend
npm run test
```

---

## 🚢 Deployment

### Production Docker Build
```bash
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

### Environment Configuration
Update `.env` with production values:
- `FLASK_ENV=production`
- `DEBUG=False`
- Secure passwords
- Production database URL

---

## 📞 Support

For issues or questions:
1. Check the troubleshooting section
2. Review the [SETUP_GUIDE.md](./SETUP_GUIDE.md)
3. Check Docker logs: `docker-compose logs -f`
4. Create an issue with error details

---

## 📄 License & Academic Integrity

This project is developed for CS 353 Database Systems course at Bilkent University. 
Group members own the rights to this project for educational purposes.

---

## 🎯 Project Status

**Current Phase**: Project Setup & Infrastructure
- ✅ Docker configuration completed
- ✅ Database schema designed
- ✅ Project structure created
- ⏳ Backend API implementation (In Progress)
- ⏳ Frontend UI development (In Progress)
- ⏳ Integration testing (Pending)
- ⏳ Deployment (Pending)

---

**Last Updated**: April 21, 2026
**Version**: 1.0.0 (Setup Phase)
