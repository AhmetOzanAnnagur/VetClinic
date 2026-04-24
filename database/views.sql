-- ============================================================================
-- Veterinary Clinic Management System - Database Views
-- Group 14 - Database Systems Project (CS 353)
-- ============================================================================

SET search_path TO vetclinic;

-- ============================================================================
-- VIEW 1: BranchAppointmentScheduleView
-- Purpose: Branch-specific appointment dashboard for daily operations
-- ============================================================================

CREATE OR REPLACE VIEW BranchAppointmentScheduleView AS
SELECT
    a.branch_id,
    b.branch_name AS ClinicBranch,
    a.start_ts AS AppointmentTime,
    p.name AS PetName,
    u_owner.name AS OwnerName,
    u_vet.name AS Veterinarian,
    v.specialization,
    a.status,
    a.appointment_id
FROM appointment a
JOIN pet p ON a.pet_id = p.pet_id
JOIN "user" u_owner ON p.owner_id = u_owner.user_id
JOIN veterinarian v ON a.vet_id = v.user_id
JOIN "user" u_vet ON v.user_id = u_vet.user_id
JOIN branch b ON a.branch_id = b.branch_id
WHERE a.start_ts >= CURRENT_TIMESTAMP
    AND a.status IN ('CONFIRMED', 'BOOKED', 'OPEN')
ORDER BY a.start_ts ASC;

-- ============================================================================
-- VIEW 2: PetMedicalHistoryView
-- Purpose: Unified health record for veterinarians across all branches
-- ============================================================================

CREATE OR REPLACE VIEW PetMedicalHistoryView AS
SELECT
    m.pet_id,
    p.name AS PetName,
    p.species,
    p.breed,
    m.record_date AS VisitDate,
    m.diagnosis,
    m.treatment_notes,
    m.weight,
    u_vet.name AS AttendingVet,
    v.specialization,
    b.branch_name AS VisitLocation,
    a.appointment_id,
    m.record_id
FROM medical_record m
JOIN pet p ON m.pet_id = p.pet_id
JOIN visit vi ON m.visit_id = vi.visit_id
JOIN appointment a ON vi.appointment_id = a.appointment_id
JOIN veterinarian v ON a.vet_id = v.user_id
JOIN "user" u_vet ON v.user_id = u_vet.user_id
JOIN branch b ON a.branch_id = b.branch_id
ORDER BY m.record_date DESC;

-- ============================================================================
-- VIEW 3: BranchStockAlertView
-- Purpose: Monitor low-stock medicines for inventory management
-- ============================================================================

CREATE OR REPLACE VIEW BranchStockAlertView AS
SELECT
    s.branch_id,
    b.branch_name,
    b.city,
    m.medicine_id,
    m.name AS MedicineName,
    m.category,
    s.stock_quantity,
    s.threshold_level,
    (s.threshold_level - s.stock_quantity) AS UnitsNeeded,
    CASE 
        WHEN s.stock_quantity = 0 THEN 'CRITICAL'
        WHEN s.stock_quantity <= (s.threshold_level * 0.25) THEN 'LOW'
        ELSE 'MODERATE'
    END AS AlertLevel,
    s.last_restocked
FROM stocks s
JOIN branch b ON s.branch_id = b.branch_id
JOIN medicine m ON s.medicine_id = m.medicine_id
WHERE s.stock_quantity <= s.threshold_level
ORDER BY s.stock_quantity ASC, b.branch_name;

-- ============================================================================
-- VIEW 4: OverdueVaccinationsView (Additional - for compliance monitoring)
-- Purpose: Flag overdue vaccinations for pets
-- ============================================================================

CREATE OR REPLACE VIEW OverdueVaccinationsView AS
SELECT
    p.pet_id,
    p.name AS pet_name,
    po.user_id AS owner_id,
    u.name AS owner_name,
    u.email,
    u.phone_number,
    vr.vaccine_id,
    v.vaccine_name,
    vr.next_due_date,
    CURRENT_DATE - vr.next_due_date AS days_overdue,
    vr.administration_date AS last_administered
FROM vaccination_record vr
JOIN vaccine v ON vr.vaccine_id = v.vaccine_id
JOIN pet p ON vr.pet_id = p.pet_id
JOIN pet_owner po ON p.owner_id = po.user_id
JOIN "user" u ON po.user_id = u.user_id
WHERE vr.next_due_date < CURRENT_DATE
ORDER BY days_overdue DESC;

-- ============================================================================
-- VIEW 5: VetRevenueReportView (Additional - for performance tracking)
-- Purpose: Track veterinarian performance and revenue
-- ============================================================================

CREATE OR REPLACE VIEW VetRevenueReportView AS
SELECT
    v.user_id,
    u.name AS vet_name,
    v.specialization,
    b.branch_name AS branch,
    COUNT(DISTINCT a.appointment_id) AS total_appointments,
    COUNT(DISTINCT CASE WHEN a.status = 'COMPLETED' THEN a.appointment_id END) AS completed_appointments,
    ROUND(AVG(CAST(vr.rating AS NUMERIC)), 2) AS avg_rating,
    COUNT(DISTINCT vr.review_id) AS total_reviews,
    COALESCE(SUM(CAST(il.line_total AS NUMERIC)), 0) AS total_revenue
FROM veterinarian v
JOIN "user" u ON v.user_id = u.user_id
JOIN works_at wa ON v.user_id = wa.user_id
JOIN branch b ON wa.branch_id = b.branch_id
LEFT JOIN appointment a ON v.user_id = a.vet_id
LEFT JOIN visit vi ON a.appointment_id = vi.appointment_id
LEFT JOIN invoice i ON vi.visit_id = i.visit_id
LEFT JOIN invoice_line_item il ON i.invoice_id = il.invoice_id
LEFT JOIN vet_review vr ON a.appointment_id = vr.appointment_id
GROUP BY v.user_id, u.name, v.specialization, b.branch_name, b.branch_id
ORDER BY total_revenue DESC;

-- ============================================================================
-- VIEW 6: VaccinationComplianceView (Additional - for admin reporting)
-- Purpose: Track vaccination compliance rates by species and branch
-- ============================================================================

CREATE OR REPLACE VIEW VaccinationComplianceView AS
SELECT
    p.species,
    p.breed,
    b.branch_name,
    COUNT(DISTINCT p.pet_id) AS total_pets,
    COUNT(DISTINCT vr.vaccination_record_id) AS total_vaccines_administered,
    COUNT(DISTINCT CASE WHEN vr.next_due_date < CURRENT_DATE 
        THEN vr.vaccination_record_id END) AS overdue_vaccines,
    CASE 
        WHEN COUNT(DISTINCT p.pet_id) = 0 THEN 0
        ELSE ROUND(100.0 * COUNT(DISTINCT CASE WHEN vr.next_due_date >= CURRENT_DATE 
            THEN vr.vaccination_record_id END) / 
            COUNT(DISTINCT p.pet_id), 2)
    END AS compliance_percentage
FROM pet p
LEFT JOIN vaccination_record vr ON p.pet_id = vr.pet_id
LEFT JOIN veterinarian v ON vr.vet_id = v.user_id
LEFT JOIN works_at wa ON v.user_id = wa.user_id
LEFT JOIN branch b ON wa.branch_id = b.branch_id
GROUP BY p.species, p.breed, b.branch_name, b.branch_id
ORDER BY compliance_percentage ASC, b.branch_name;

-- ============================================================================
-- END OF VIEWS
-- ============================================================================
