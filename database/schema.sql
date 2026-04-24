-- ============================================================================
-- Veterinary Clinic Management System - Database Schema
-- Group 14 - Database Systems Project (CS 353)
-- Generated from Design Report
-- ============================================================================

-- Create schema
CREATE SCHEMA IF NOT EXISTS vetclinic;
SET search_path TO vetclinic;

-- ============================================================================
-- CORE TABLES
-- ============================================================================

-- USER table (base for role-based access)
CREATE TABLE "user" (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_valid_email CHECK (email LIKE '%@%')
);

CREATE INDEX idx_user_email ON "user"(email);

-- VETERINARIAN table
CREATE TABLE veterinarian (
    user_id INTEGER PRIMARY KEY REFERENCES "user"(user_id) ON DELETE CASCADE,
    specialization VARCHAR(100) NOT NULL,
    license_number VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_specialization_not_empty CHECK (specialization != '')
);

CREATE INDEX idx_veterinarian_specialization ON veterinarian(specialization);

-- PET_OWNER table
CREATE TABLE pet_owner (
    user_id INTEGER PRIMARY KEY REFERENCES "user"(user_id) ON DELETE CASCADE,
    address VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- MANAGER table
CREATE TABLE manager (
    user_id INTEGER PRIMARY KEY REFERENCES "user"(user_id) ON DELETE CASCADE,
    role_title VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- BRANCH table
CREATE TABLE branch (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_branch_city ON branch(city);
CREATE INDEX idx_branch_name ON branch(branch_name);

-- ============================================================================
-- WORK & MANAGEMENT RELATIONSHIPS
-- ============================================================================

-- WORKS_AT - Veterinarian works at a branch
CREATE TABLE works_at (
    user_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, branch_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- MANAGES - Manager manages a branch
CREATE TABLE manages (
    manager_id INTEGER NOT NULL REFERENCES manager(user_id) ON DELETE CASCADE,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    PRIMARY KEY (manager_id, branch_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- PET INFORMATION
-- ============================================================================

-- PET table
CREATE TABLE pet (
    pet_id SERIAL PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(user_id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    species VARCHAR(50) NOT NULL,
    breed VARCHAR(50),
    age DECIMAL(4, 1),
    weight DECIMAL(8, 2),
    allergies TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pet_owner_id ON pet(owner_id);
CREATE INDEX idx_pet_species ON pet(species);

-- ============================================================================
-- APPOINTMENT & VISIT MANAGEMENT
-- ============================================================================

-- TIME_SLOT table
CREATE TABLE time_slot (
    slot_id SERIAL PRIMARY KEY,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    start_ts TIMESTAMP NOT NULL,
    end_ts TIMESTAMP NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_slot_times CHECK (start_ts < end_ts),
    CONSTRAINT chk_slot_future CHECK (start_ts > CURRENT_TIMESTAMP)
);

CREATE INDEX idx_time_slot_vet ON time_slot(vet_id);
CREATE INDEX idx_time_slot_branch ON time_slot(branch_id);
CREATE INDEX idx_time_slot_availability ON time_slot(is_available);

-- APPOINTMENT table
CREATE TABLE appointment (
    appointment_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(user_id) ON DELETE CASCADE,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    start_ts TIMESTAMP NOT NULL,
    end_ts TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'CONFIRMED' CHECK (status IN ('PENDING', 'CONFIRMED', 'BOOKED', 'OPEN', 'COMPLETED', 'CANCELLED')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_appointment_times CHECK (start_ts < end_ts),
    CONSTRAINT chk_appointment_future CHECK (start_ts >= CURRENT_TIMESTAMP)
);

CREATE INDEX idx_appointment_pet ON appointment(pet_id);
CREATE INDEX idx_appointment_owner ON appointment(owner_id);
CREATE INDEX idx_appointment_vet ON appointment(vet_id);
CREATE INDEX idx_appointment_branch ON appointment(branch_id);
CREATE INDEX idx_appointment_status ON appointment(status);

-- VISIT table
CREATE TABLE visit (
    visit_id SERIAL PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE REFERENCES appointment(appointment_id) ON DELETE CASCADE,
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP,
    follow_up_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_visit_appointment ON visit(appointment_id);

-- MEDICAL_RECORD table
CREATE TABLE medical_record (
    record_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    visit_id INTEGER NOT NULL REFERENCES visit(visit_id) ON DELETE CASCADE,
    record_date DATE DEFAULT CURRENT_DATE,
    weight DECIMAL(8, 2),
    diagnosis VARCHAR(500),
    treatment_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_medical_record_pet ON medical_record(pet_id);
CREATE INDEX idx_medical_record_visit ON medical_record(visit_id);

-- ============================================================================
-- MEDICATION & INVENTORY
-- ============================================================================

-- MEDICINE table
CREATE TABLE medicine (
    medicine_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    scientific_name VARCHAR(150),
    dosage_info VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_medicine_name ON medicine(name);
CREATE INDEX idx_medicine_category ON medicine(category);

-- VACCINE table
CREATE TABLE vaccine (
    vaccine_id SERIAL PRIMARY KEY,
    vaccine_name VARCHAR(100) NOT NULL UNIQUE,
    manufacturer VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- STOCKS table - Track medicine inventory per branch
CREATE TABLE stocks (
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    medicine_id INTEGER NOT NULL REFERENCES medicine(medicine_id) ON DELETE CASCADE,
    stock_quantity INTEGER DEFAULT 0,
    threshold_level INTEGER DEFAULT 10,
    last_restocked TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (branch_id, medicine_id),
    CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0),
    CONSTRAINT chk_threshold_positive CHECK (threshold_level >= 0)
);

CREATE INDEX idx_stocks_branch ON stocks(branch_id);
CREATE INDEX idx_stocks_medicine ON stocks(medicine_id);

-- ============================================================================
-- PRESCRIPTIONS
-- ============================================================================

-- PRESCRIPTION table
CREATE TABLE prescription (
    prescription_id SERIAL PRIMARY KEY,
    visit_id INTEGER NOT NULL REFERENCES visit(visit_id) ON DELETE CASCADE,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_prescription_visit ON prescription(visit_id);
CREATE INDEX idx_prescription_vet ON prescription(vet_id);

-- PRESCRIPTION_ITEM table
CREATE TABLE prescription_item (
    prescription_id INTEGER NOT NULL REFERENCES prescription(prescription_id) ON DELETE CASCADE,
    medicine_id INTEGER NOT NULL REFERENCES medicine(medicine_id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    instructions TEXT,
    PRIMARY KEY (prescription_id, medicine_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- BILLING & PAYMENTS
-- ============================================================================

-- INVOICE table
CREATE TABLE invoice (
    invoice_id SERIAL PRIMARY KEY,
    visit_id INTEGER NOT NULL REFERENCES visit(visit_id) ON DELETE CASCADE,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(user_id) ON DELETE CASCADE,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'UNPAID' CHECK (status IN ('UNPAID', 'PARTIAL', 'PAID', 'OVERDUE')),
    total_amount DECIMAL(12, 2) DEFAULT 0,
    due_date TIMESTAMP
);

CREATE INDEX idx_invoice_visit ON invoice(visit_id);
CREATE INDEX idx_invoice_owner ON invoice(owner_id);
CREATE INDEX idx_invoice_status ON invoice(status);

-- INVOICE_LINE_ITEM table
CREATE TABLE invoice_line_item (
    line_id SERIAL PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoice(invoice_id) ON DELETE CASCADE,
    item_type VARCHAR(50) CHECK (item_type IN ('CONSULTATION', 'TREATMENT', 'MEDICATION', 'SERVICE')),
    description TEXT,
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    line_total DECIMAL(12, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_invoice_line_item_invoice ON invoice_line_item(invoice_id);

-- PAYMENT table
CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    invoice_id INTEGER NOT NULL REFERENCES invoice(invoice_id) ON DELETE CASCADE,
    amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0),
    method VARCHAR(50) CHECK (method IN ('CASH', 'CREDIT_CARD', 'DEBIT_CARD', 'BANK_TRANSFER')),
    paid_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payment_invoice ON payment(invoice_id);

-- ============================================================================
-- REVIEWS & REFERRALS
-- ============================================================================

-- VET_REVIEW table
CREATE TABLE vet_review (
    review_id SERIAL PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES appointment(appointment_id) ON DELETE CASCADE,
    owner_id INTEGER NOT NULL REFERENCES pet_owner(user_id) ON DELETE CASCADE,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vet_review_vet ON vet_review(vet_id);
CREATE INDEX idx_vet_review_appointment ON vet_review(appointment_id);

-- REFERRAL table
CREATE TABLE referral (
    referral_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    source_vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    referred_vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'ACCEPTED', 'COMPLETED', 'CANCELLED'))
);

CREATE INDEX idx_referral_pet ON referral(pet_id);
CREATE INDEX idx_referral_source_vet ON referral(source_vet_id);
CREATE INDEX idx_referral_referred_vet ON referral(referred_vet_id);

-- ============================================================================
-- VACCINATION
-- ============================================================================

-- VACCINATION_RECORD table
CREATE TABLE vaccination_record (
    vaccination_record_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    vaccine_id INTEGER NOT NULL REFERENCES vaccine(vaccine_id) ON DELETE CASCADE,
    administration_date DATE DEFAULT CURRENT_DATE,
    next_due_date DATE,
    batch_no VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vaccination_record_pet ON vaccination_record(pet_id);
CREATE INDEX idx_vaccination_record_vaccine ON vaccination_record(vaccine_id);
CREATE INDEX idx_vaccination_record_due_date ON vaccination_record(next_due_date);

-- VACCINATION_PLAN table
CREATE TABLE vaccination_plan (
    plan_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    vet_id INTEGER NOT NULL REFERENCES veterinarian(user_id) ON DELETE CASCADE,
    vaccine_id INTEGER NOT NULL REFERENCES vaccine(vaccine_id) ON DELETE CASCADE,
    frequency_interval INTEGER,
    start_date DATE DEFAULT CURRENT_DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vaccination_plan_pet ON vaccination_plan(pet_id);

-- ============================================================================
-- BOARDING
-- ============================================================================

-- BOARDING_ROOM table
CREATE TABLE boarding_room (
    room_id SERIAL PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branch(branch_id) ON DELETE CASCADE,
    room_type VARCHAR(50) NOT NULL,
    daily_price DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'AVAILABLE' CHECK (status IN ('AVAILABLE', 'OCCUPIED', 'MAINTENANCE')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_boarding_room_branch ON boarding_room(branch_id);
CREATE INDEX idx_boarding_room_status ON boarding_room(status);

-- PET_STAYS table
CREATE TABLE pet_stays (
    stay_id SERIAL PRIMARY KEY,
    pet_id INTEGER NOT NULL REFERENCES pet(pet_id) ON DELETE CASCADE,
    room_id INTEGER NOT NULL REFERENCES boarding_room(room_id) ON DELETE CASCADE,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    total_cost DECIMAL(12, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_stay_dates CHECK (check_in_date < check_out_date)
);

CREATE INDEX idx_pet_stays_pet ON pet_stays(pet_id);
CREATE INDEX idx_pet_stays_room ON pet_stays(room_id);

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================
