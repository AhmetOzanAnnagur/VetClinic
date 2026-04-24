-- ============================================================================
-- Veterinary Clinic Management System - Triggers and Constraints
-- Group 14 - Database Systems Project (CS 353)
-- ============================================================================

SET search_path TO vetclinic;

-- ============================================================================
-- CONSTRAINT: CheckInventoryNonNegative
-- Purpose: Prevent negative inventory quantities
-- ============================================================================

ALTER TABLE stocks
ADD CONSTRAINT chk_stock_non_negative
CHECK (stock_quantity >= 0 AND threshold_level >= 0);

-- ============================================================================
-- CONSTRAINT: CheckAppointmentDate
-- Purpose: Ensure appointments are scheduled in the future
-- ============================================================================

ALTER TABLE appointment
ADD CONSTRAINT chk_appointment_future 
CHECK (start_ts >= CURRENT_TIMESTAMP);

-- ============================================================================
-- CONSTRAINT: ValidEmailFormat
-- Purpose: Basic email format validation (contains @)
-- ============================================================================

ALTER TABLE "user"
ADD CONSTRAINT chk_valid_email 
CHECK (email LIKE '%@%');

-- ============================================================================
-- CONSTRAINT: RatingRange
-- Purpose: Ensure review ratings are between 1 and 5
-- ============================================================================

ALTER TABLE vet_review
ADD CONSTRAINT chk_rating_range 
CHECK (rating >= 1 AND rating <= 5);

-- ============================================================================
-- CONSTRAINT: UniqueConstraints
-- Purpose: Prevent duplicate records
-- ============================================================================

ALTER TABLE veterinarian
ADD CONSTRAINT uq_license_number UNIQUE (license_number);

ALTER TABLE vaccine
ADD CONSTRAINT uq_vaccine_name UNIQUE (vaccine_name);

-- ============================================================================
-- TRIGGER 1: PreventDoubleBooking
-- Purpose: Prevent a veterinarian from being double-booked
-- Event: BEFORE INSERT or UPDATE on APPOINTMENT
-- ============================================================================

CREATE OR REPLACE FUNCTION prevent_double_booking()
RETURNS TRIGGER AS $$
DECLARE
    conflicting_appointments INTEGER;
BEGIN
    -- Check if veterinarian has any overlapping appointments
    SELECT COUNT(*) INTO conflicting_appointments
    FROM appointment
    WHERE vet_id = NEW.vet_id
        AND appointment_id != NEW.appointment_id
        AND status IN ('CONFIRMED', 'BOOKED', 'OPEN')
        AND NOT (end_ts <= NEW.start_ts OR start_ts >= NEW.end_ts);
    
    IF conflicting_appointments > 0 THEN
        RAISE EXCEPTION 'Veterinarian is already booked for this time interval.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_prevent_double_booking
BEFORE INSERT OR UPDATE ON appointment
FOR EACH ROW
EXECUTE FUNCTION prevent_double_booking();

-- ============================================================================
-- TRIGGER 2: LowStockWarning
-- Purpose: Alert when medicine stock falls below threshold
-- Event: AFTER INSERT or UPDATE on STOCKS
-- ============================================================================

CREATE OR REPLACE FUNCTION low_stock_warning()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.stock_quantity < NEW.threshold_level THEN
        -- Log warning (in production, could send email/notification)
        RAISE NOTICE 'Warning: Medicine stock is below threshold level for medicine_id: %, branch_id: %. Current: %, Threshold: %',
            NEW.medicine_id, NEW.branch_id, NEW.stock_quantity, NEW.threshold_level;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_low_stock_warning
AFTER INSERT OR UPDATE ON stocks
FOR EACH ROW
EXECUTE FUNCTION low_stock_warning();

-- ============================================================================
-- TRIGGER 3: GenerateInvoiceOnVisitCompletion
-- Purpose: Automatically create invoice when visit is closed
-- Event: AFTER UPDATE on VISIT (when closed_at is set)
-- ============================================================================

CREATE OR REPLACE FUNCTION generate_invoice_on_visit_completion()
RETURNS TRIGGER AS $$
DECLARE
    v_owner_id INTEGER;
    v_branch_id INTEGER;
    v_visit_id INTEGER;
    v_invoice_exists INTEGER;
BEGIN
    -- Only process if visit is being closed (closed_at was NULL, now it's not)
    IF NEW.closed_at IS NOT NULL AND OLD.closed_at IS NULL THEN
        -- Get owner and branch from appointment
        SELECT a.owner_id, a.branch_id 
        INTO v_owner_id, v_branch_id
        FROM appointment a
        WHERE a.appointment_id = NEW.appointment_id;
        
        -- Check if invoice already exists
        SELECT COUNT(*) INTO v_invoice_exists
        FROM invoice
        WHERE visit_id = NEW.visit_id;
        
        -- If no invoice exists, create one
        IF v_invoice_exists = 0 THEN
            INSERT INTO invoice (visit_id, owner_id, branch_id, created_at, status, total_amount, due_date)
            VALUES (NEW.visit_id, v_owner_id, v_branch_id, CURRENT_TIMESTAMP, 'UNPAID', 0.00, 
                    CURRENT_TIMESTAMP + INTERVAL '30 days');
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_generate_invoice_on_visit_completion
AFTER UPDATE ON visit
FOR EACH ROW
EXECUTE FUNCTION generate_invoice_on_visit_completion();

-- ============================================================================
-- TRIGGER 4: DeductStockOnPrescription
-- Purpose: Automatically deduct medicine stock when prescribed
-- Event: AFTER INSERT on PRESCRIPTION_ITEM
-- ============================================================================

CREATE OR REPLACE FUNCTION deduct_stock_on_prescription()
RETURNS TRIGGER AS $$
DECLARE
    v_branch_id INTEGER;
    v_current_stock INTEGER;
BEGIN
    -- Get branch from visit and appointment
    SELECT a.branch_id, s.stock_quantity
    INTO v_branch_id, v_current_stock
    FROM prescription pr
    JOIN visit v ON pr.visit_id = v.visit_id
    JOIN appointment a ON v.appointment_id = a.appointment_id
    JOIN stocks s ON (s.branch_id = a.branch_id AND s.medicine_id = NEW.medicine_id)
    WHERE pr.prescription_id = NEW.prescription_id;
    
    -- Check if sufficient stock exists
    IF v_current_stock < NEW.quantity THEN
        RAISE EXCEPTION 'Insufficient stock for medicine_id: %. Available: %, Required: %',
            NEW.medicine_id, v_current_stock, NEW.quantity;
    END IF;
    
    -- Deduct stock
    UPDATE stocks
    SET stock_quantity = stock_quantity - NEW.quantity,
        last_restocked = CURRENT_TIMESTAMP
    WHERE branch_id = v_branch_id AND medicine_id = NEW.medicine_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_deduct_stock_on_prescription
AFTER INSERT ON prescription_item
FOR EACH ROW
EXECUTE FUNCTION deduct_stock_on_prescription();

-- ============================================================================
-- TRIGGER 5: UpdateAppointmentStatusOnVisit
-- Purpose: Update appointment status when visit is created/closed
-- Event: AFTER INSERT or UPDATE on VISIT
-- ============================================================================

CREATE OR REPLACE FUNCTION update_appointment_status_on_visit()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.closed_at IS NOT NULL THEN
        -- Mark appointment as completed
        UPDATE appointment
        SET status = 'COMPLETED', updated_at = CURRENT_TIMESTAMP
        WHERE appointment_id = NEW.appointment_id AND status != 'COMPLETED';
    ELSIF NEW.opened_at IS NOT NULL AND NEW.closed_at IS NULL THEN
        -- Mark appointment as open (being processed)
        UPDATE appointment
        SET status = 'OPEN', updated_at = CURRENT_TIMESTAMP
        WHERE appointment_id = NEW.appointment_id AND status != 'OPEN';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_appointment_status_on_visit
AFTER INSERT OR UPDATE ON visit
FOR EACH ROW
EXECUTE FUNCTION update_appointment_status_on_visit();

-- ============================================================================
-- TRIGGER 6: UpdatePetWeightOnMedicalRecord
-- Purpose: Update pet weight when medical record is created/updated
-- Event: AFTER INSERT or UPDATE on MEDICAL_RECORD
-- ============================================================================

CREATE OR REPLACE FUNCTION update_pet_weight_on_medical_record()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.weight IS NOT NULL THEN
        UPDATE pet
        SET weight = NEW.weight, updated_at = CURRENT_TIMESTAMP
        WHERE pet_id = NEW.pet_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_pet_weight_on_medical_record
AFTER INSERT OR UPDATE ON medical_record
FOR EACH ROW
EXECUTE FUNCTION update_pet_weight_on_medical_record();

-- ============================================================================
-- TRIGGER 7: FlagOverdueVaccinations
-- Purpose: Mark pet as overdue for vaccination (for notifications)
-- Event: DAILY CHECK (would need scheduled job in application)
-- Note: This is a helper function for app-side logic
-- ============================================================================

CREATE OR REPLACE FUNCTION check_overdue_vaccinations()
RETURNS TABLE (pet_id INTEGER, pet_name VARCHAR, vaccine_name VARCHAR, days_overdue INTEGER) AS $$
SELECT
    p.pet_id,
    p.name,
    v.vaccine_name,
    EXTRACT(DAY FROM (CURRENT_DATE - vr.next_due_date))::INTEGER AS days_overdue
FROM vaccination_record vr
JOIN vaccine v ON vr.vaccine_id = v.vaccine_id
JOIN pet p ON vr.pet_id = p.pet_id
WHERE vr.next_due_date < CURRENT_DATE
ORDER BY days_overdue DESC;
$$ LANGUAGE SQL;

-- ============================================================================
-- TRIGGER 8: MarkRoomOccupiedOnStay
-- Purpose: Update boarding room status when pet checks in
-- Event: AFTER INSERT on PET_STAYS
-- ============================================================================

CREATE OR REPLACE FUNCTION mark_room_occupied_on_stay()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE boarding_room
    SET status = 'OCCUPIED', updated_at = CURRENT_TIMESTAMP
    WHERE room_id = NEW.room_id 
        AND CURRENT_DATE BETWEEN NEW.check_in_date AND NEW.check_out_date;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_mark_room_occupied_on_stay
AFTER INSERT ON pet_stays
FOR EACH ROW
EXECUTE FUNCTION mark_room_occupied_on_stay();

-- ============================================================================
-- TRIGGER 9: MarkRoomAvailableOnCheckout
-- Purpose: Mark boarding room as available after checkout
-- Event: AFTER UPDATE on PET_STAYS (or application-triggered)
-- ============================================================================

CREATE OR REPLACE FUNCTION check_room_availability()
RETURNS VOID AS $$
BEGIN
    -- Mark rooms as available if no active stays
    UPDATE boarding_room br
    SET status = 'AVAILABLE', updated_at = CURRENT_TIMESTAMP
    WHERE status = 'OCCUPIED'
        AND room_id NOT IN (
            SELECT room_id FROM pet_stays
            WHERE CURRENT_DATE BETWEEN check_in_date AND check_out_date
        );
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- TRIGGER 10: UpdateInvoiceTotal
-- Purpose: Recalculate invoice total when line items change
-- Event: AFTER INSERT, UPDATE, DELETE on INVOICE_LINE_ITEM
-- ============================================================================

CREATE OR REPLACE FUNCTION update_invoice_total()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE invoice
    SET total_amount = (
        SELECT COALESCE(SUM(line_total), 0)
        FROM invoice_line_item
        WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id)
    ),
    updated_at = CURRENT_TIMESTAMP
    WHERE invoice_id = COALESCE(NEW.invoice_id, OLD.invoice_id);
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_invoice_total
AFTER INSERT OR UPDATE OR DELETE ON invoice_line_item
FOR EACH ROW
EXECUTE FUNCTION update_invoice_total();

-- ============================================================================
-- UPDATE TIMESTAMPS - Automatic update of updated_at column
-- ============================================================================

CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to all tables with updated_at column
CREATE TRIGGER trigger_update_user_timestamp
BEFORE UPDATE ON "user"
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_branch_timestamp
BEFORE UPDATE ON branch
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_pet_timestamp
BEFORE UPDATE ON pet
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_medical_record_timestamp
BEFORE UPDATE ON medical_record
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_appointment_timestamp
BEFORE UPDATE ON appointment
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_visit_timestamp
BEFORE UPDATE ON visit
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_invoice_timestamp
BEFORE UPDATE ON invoice
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

CREATE TRIGGER trigger_update_boarding_room_timestamp
BEFORE UPDATE ON boarding_room
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();

-- ============================================================================
-- END OF TRIGGERS AND CONSTRAINTS
-- ============================================================================
