-- 1. Retrieve all patients
SELECT * FROM Patients;

-- 2. Retrieve all doctors with their specialization
SELECT doctor_id, name, specialization FROM Doctors;

-- 3. Get upcoming appointments for a specific patient
SELECT A.appointment_date, D.name AS doctor_name, A.reason
FROM Appointments A
JOIN Doctors D ON A.doctor_id = D.doctor_id
WHERE A.patient_id = 10 AND A.appointment_date > CURDATE()
ORDER BY A.appointment_date;

-- 4. Count the number of appointments per doctor
SELECT D.name, COUNT(A.appointment_id) AS total_appointments
FROM Doctors D
LEFT JOIN Appointments A ON D.doctor_id = A.doctor_id
GROUP BY D.name
ORDER BY total_appointments DESC;

-- 5. Find patients who have not had any appointments
SELECT P.patient_id, P.first_name, P.last_name
FROM Patients P
LEFT JOIN Appointments A ON P.patient_id = A.patient_id
WHERE A.appointment_id IS NULL;

-- 6. List all prescriptions with patient name
SELECT P.first_name, P.last_name, PR.medication_name, PR.dosage, PR.duration
FROM Prescriptions PR
JOIN MedicalRecords M ON PR.record_id = M.record_id
JOIN Patients P ON M.patient_id = P.patient_id
ORDER BY P.last_name;

-- 7. Search for patients by partial name (case-insensitive)
SELECT * FROM Patients
WHERE LOWER(first_name) LIKE '%john%' OR LOWER(last_name) LIKE '%john%';

-- 8. Get most recent medical record for each patient
SELECT M.*
FROM MedicalRecords M
JOIN (
  SELECT patient_id, MAX(date) AS latest
  FROM MedicalRecords
  GROUP BY patient_id
) AS Latest
ON M.patient_id = Latest.patient_id AND M.date = Latest.latest;

-- 9. Average number of appointments per doctor
SELECT ROUND(AVG(appointment_count), 2) AS avg_appointments_per_doctor
FROM (
  SELECT COUNT(*) AS appointment_count
  FROM Appointments
  GROUP BY doctor_id
) AS DoctorAppointments;

-- 10. Delete old appointments (older than 5 years)
DELETE FROM Appointments
WHERE appointment_date < CURDATE() - INTERVAL 5 YEAR;

-- 11. Number of patients per gender
SELECT gender, COUNT(*) AS total
FROM Patients
GROUP BY gender;

-- 12. Appointments count by month
SELECT MONTH(appointment_date) AS month, COUNT(*) AS appointments
FROM Appointments
GROUP BY MONTH(appointment_date)
ORDER BY month;

-- 13. Top 5 most prescribed medications
SELECT medication_name, COUNT(*) AS count
FROM Prescriptions
GROUP BY medication_name
ORDER BY count DESC
LIMIT 5;

-- 14. Window function: Rank doctors by appointment count
SELECT doctor_id, name, specialization,
       RANK() OVER (ORDER BY COUNT(A.appointment_id) DESC) AS rank_by_appointments
FROM Doctors D
LEFT JOIN Appointments A ON D.doctor_id = A.doctor_id
GROUP BY D.doctor_id;

-- 15. Patients with more than 5 appointments
SELECT P.patient_id, P.first_name, P.last_name, COUNT(A.appointment_id) AS total_appointments
FROM Patients P
JOIN Appointments A ON P.patient_id = A.patient_id
GROUP BY P.patient_id
HAVING total_appointments > 5;

-- 16. Get doctor with most appointments
SELECT D.name, COUNT(*) AS total_appointments
FROM Doctors D
JOIN Appointments A ON D.doctor_id = A.doctor_id
GROUP BY D.doctor_id
ORDER BY total_appointments DESC
LIMIT 1;

-- 17. List patients and their latest diagnosis
SELECT P.first_name, P.last_name, M.diagnosis, M.date
FROM Patients P
JOIN (
    SELECT patient_id, diagnosis, date,
           RANK() OVER (PARTITION BY patient_id ORDER BY date DESC) AS rk
    FROM MedicalRecords
) M ON P.patient_id = M.patient_id
WHERE M.rk = 1;

-- 18. Prescription history for a specific patient
SELECT PR.medication_name, PR.dosage, PR.duration, M.date
FROM Prescriptions PR
JOIN MedicalRecords M ON PR.record_id = M.record_id
WHERE M.patient_id = 42
ORDER BY M.date DESC;

-- 19. Number of medical records per year
SELECT YEAR(date) AS year, COUNT(*) AS record_count
FROM MedicalRecords
GROUP BY YEAR(date)
ORDER BY year DESC;

-- 20. Patients who received 'Paracetamol'
SELECT DISTINCT P.first_name, P.last_name
FROM Patients P
JOIN MedicalRecords M ON P.patient_id = M.patient_id
JOIN Prescriptions PR ON M.record_id = PR.record_id
WHERE LOWER(PR.medication_name) = 'paracetamol';
