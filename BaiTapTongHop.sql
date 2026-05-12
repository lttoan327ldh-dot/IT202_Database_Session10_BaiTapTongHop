CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT PRIMARY KEY AUTO_INCREMENT,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

INSERT INTO Patients (Patient_ID, Full_Name) VALUES ('BN001', 'Nguyen Van A'), ('BN002', 'Tran Thi B');
INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure) VALUES 
('BN001', 75, '120/80'), 
('BN001', 130, '140/90'); 

CREATE INDEX idx_patient_vitals_time ON Vitals_Logs (Patient_ID, Record_Time);

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID, 
    p.Full_Name, 
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Latest_Heart_Rate,
    v.Blood_Pressure,
    v.Record_Time,
    CASE 
        WHEN v.Heart_Rate IS NULL THEN 'WAITING'
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN (
    SELECT vl1.*
    FROM Vitals_Logs vl1
    INNER JOIN (
        SELECT Patient_ID, MAX(Record_Time) as MaxTime
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) vl2 ON vl1.Patient_ID = vl2.Patient_ID AND vl1.Record_Time = vl2.MaxTime
) v ON p.Patient_ID = v.Patient_ID;

SELECT * FROM ER_Dashboard_View;

UPDATE ER_Dashboard_View 
SET Latest_Heart_Rate = 80 
WHERE Patient_ID = 'BN001';