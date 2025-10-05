-- View for patient history
CREATE VIEW PatientHistory AS
SELECT P.first_name, P.last_name, M.diagnosis, M.treatment, M.date
FROM Patients P
JOIN MedicalRecords M ON P.patient_id = M.patient_id;

-- Stored procedure to get appointments by patient ID
DELIMITER //
CREATE PROCEDURE GetAppointmentsByPatient(IN pid INT)
BEGIN
    SELECT A.appointment_date, D.name AS doctor, A.reason
    FROM Appointments A
    JOIN Doctors D ON A.doctor_id = D.doctor_id
    WHERE A.patient_id = pid;
END //
DELIMITER ;

-- PROCEDURE: Get all appointments for a doctor between two dates
DELIMITER //
CREATE PROCEDURE GetDoctorAppointmentsBetween(
    IN doc_id INT,
    IN start_date DATE,
    IN end_date DATE
)
BEGIN
    SELECT A.*, P.first_name, P.last_name
    FROM Appointments A
    JOIN Patients P ON A.patient_id = P.patient_id
    WHERE A.doctor_id = doc_id
    AND A.appointment_date BETWEEN start_date AND end_date
    ORDER BY A.appointment_date;
END //
DELIMITER ;

-- FUNCTION: Get full name of a patient by ID
DELIMITER //
CREATE FUNCTION GetPatientFullName(pid INT)
RETURNS VARCHAR(100)
DETERMINISTIC
BEGIN
    DECLARE fullname VARCHAR(100);
    SELECT CONCAT(first_name, ' ', last_name) INTO fullname
    FROM Patients
    WHERE patient_id = pid;
    RETURN fullname;
END //
DELIMITER ;

-- FUNCTION: Count total prescriptions linked to a medical record
DELIMITER //
CREATE FUNCTION TotalPrescriptions(record INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM Prescriptions
    WHERE record_id = record;
    RETURN total;
END //
DELIMITER ;

-- TABLE: AppointmentLog (used by the trigger below)
CREATE TABLE IF NOT EXISTS AppointmentLog (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT,
    log_message TEXT,
    log_time DATETIME
);

-- TRIGGER: Log every new appointment into AppointmentLog
DELIMITER //
CREATE TRIGGER after_appointment_insert
AFTER INSERT ON Appointments
FOR EACH ROW
BEGIN
    INSERT INTO AppointmentLog (appointment_id, log_message, log_time)
    VALUES (
        NEW.appointment_id,
        CONCAT('New appointment added for patient ID ', NEW.patient_id),
        NOW()
    );
END //
DELIMITER ;
