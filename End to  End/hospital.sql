CREATE DATABASE HospitalDB;
USE HospitalDB;

CREATE TABLE Hospital_Data
(
    Patient_Name VARCHAR(100),
    Age INT,
    Gender VARCHAR(20),
    Blood_Type VARCHAR(5),
    Medical_Condition VARCHAR(100),
    Date_of_Admission DATE,
    Doctor VARCHAR(100),
    Hospital VARCHAR(150),
    Insurance_Provider VARCHAR(100),
    Billing_Amount DECIMAL(12,2),
    Room_Number INT,
    Admission_Type VARCHAR(20),
    Discharge_Date DATE,
    Medication VARCHAR(100),
    Test_Results VARCHAR(20),
    Length_of_Stay INT,
    Age_Group VARCHAR(20),
    Admission_Year INT,
    Admission_Month VARCHAR(20)
);
select count(*) from Hospital_Data;

select * from hospital_data limit 5;

CREATE TABLE Dim_Patient
(
Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
Patient_Name VARCHAR(100),
Age INT,
Gender VARCHAR(20),
Blood_Type VARCHAR(5),
Age_Group VARCHAR(20)
);

CREATE TABLE Dim_Doctor
(
Doctor_ID INT AUTO_INCREMENT PRIMARY KEY,
Doctor_Name VARCHAR(100)
);

CREATE TABLE Dim_Hospital
(
Hospital_ID INT AUTO_INCREMENT PRIMARY KEY,
Hospital_Name VARCHAR(150)
);

CREATE TABLE Dim_Insurance
(
Insurance_ID INT AUTO_INCREMENT PRIMARY KEY,
Insurance_Provider VARCHAR(100)
);

CREATE TABLE Dim_Medical
(
Medical_ID INT AUTO_INCREMENT PRIMARY KEY,
Medical_Condition VARCHAR(100),
Medication VARCHAR(100),
Test_Results VARCHAR(20)
);

CREATE TABLE Dim_Date
(
Date_ID INT AUTO_INCREMENT PRIMARY KEY,
Admission_Date DATE,
Discharge_Date DATE,
Admission_Year INT,
Admission_Month VARCHAR(20),
Length_of_Stay INT
);

INSERT INTO Dim_Patient
(
Patient_Name,
Age,
Gender,
Blood_Type,
Age_Group
)
SELECT DISTINCT
Patient_Name,
Age,
Gender,
Blood_Type,
Age_Group
FROM Hospital_Data;
SELECT count(*) FROM Dim_Patient;

INSERT INTO Dim_Doctor
(
Doctor_Name
)
SELECT DISTINCT
Doctor
FROM Hospital_Data;
SELECT COUNT(*) FROM Dim_Doctor;

INSERT INTO Dim_Hospital
(
Hospital_Name
)
SELECT DISTINCT
Hospital
FROM Hospital_Data;
SELECT COUNT(*) FROM Dim_Hospital;

INSERT INTO Dim_Insurance
(
Insurance_Provider
)
SELECT DISTINCT
Insurance_Provider
FROM Hospital_Data;
SELECT COUNT(*) FROM Dim_Insurance;

INSERT INTO Dim_Medical
(
Medical_Condition,
Medication,
Test_Results
)
SELECT DISTINCT
Medical_Condition,
Medication,
Test_Results
FROM Hospital_Data;
SELECT COUNT(*) FROM Dim_Medical;

INSERT INTO Dim_Date
(
Admission_Date,
Discharge_Date,
Admission_Year,
Admission_Month,
Length_of_Stay
)
SELECT DISTINCT
Date_of_Admission,
Discharge_Date,
Admission_Year,
Admission_Month,
Length_of_Stay
FROM Hospital_Data;
SELECT COUNT(*) FROM Dim_Date;
SELECT * FROM Dim_Date;

CREATE TABLE Fact_Hospital
(
Fact_ID INT AUTO_INCREMENT PRIMARY KEY,

Patient_ID INT,
Doctor_ID INT,
Hospital_ID INT,
Insurance_ID INT,
Medical_ID INT,
Date_ID INT,

Room_Number INT,
Admission_Type VARCHAR(20),
Billing_Amount DECIMAL(12,2),

FOREIGN KEY (Patient_ID) REFERENCES Dim_Patient(Patient_ID),
FOREIGN KEY (Doctor_ID) REFERENCES Dim_Doctor(Doctor_ID),
FOREIGN KEY (Hospital_ID) REFERENCES Dim_Hospital(Hospital_ID),
FOREIGN KEY (Insurance_ID) REFERENCES Dim_Insurance(Insurance_ID),
FOREIGN KEY (Medical_ID) REFERENCES Dim_Medical(Medical_ID),
FOREIGN KEY (Date_ID) REFERENCES Dim_Date(Date_ID)
);

INSERT INTO Fact_Hospital
(
Patient_ID,
Doctor_ID,
Hospital_ID,
Insurance_ID,
Medical_ID,
Date_ID,
Room_Number,
Admission_Type,
Billing_Amount
)

SELECT

p.Patient_ID,
d.Doctor_ID,
h.Hospital_ID,
i.Insurance_ID,
m.Medical_ID,
dt.Date_ID,

hd.Room_Number,
hd.Admission_Type,
hd.Billing_Amount

FROM Hospital_Data hd

JOIN Dim_Patient p

ON hd.Patient_Name=p.Patient_Name
AND hd.Age=p.Age
AND hd.Gender=p.Gender
AND hd.Blood_Type=p.Blood_Type
AND hd.Age_Group=p.Age_Group

JOIN Dim_Doctor d

ON hd.Doctor=d.Doctor_Name

JOIN Dim_Hospital h

ON hd.Hospital=h.Hospital_Name

JOIN Dim_Insurance i

ON hd.Insurance_Provider=i.Insurance_Provider

JOIN Dim_Medical m

ON hd.Medical_Condition=m.Medical_Condition
AND hd.Medication=m.Medication
AND hd.Test_Results=m.Test_Results

JOIN Dim_Date dt

ON hd.Date_of_Admission=dt.Admission_Date
AND hd.Discharge_Date=dt.Discharge_Date;

SELECT *
FROM Fact_Hospital
LIMIT 5;

----------------------------------------------------------------------------------------

SELECT
SUM(Billing_Amount) AS Total_Revenue
FROM Fact_Hospital;

SELECT
h.Hospital_Name,
SUM(f.Billing_Amount) AS Revenue
FROM Fact_Hospital f
JOIN Dim_Hospital h
ON f.Hospital_ID=h.Hospital_ID
GROUP BY h.Hospital_Name
ORDER BY Revenue DESC;

SELECT
i.Insurance_Provider,
SUM(f.Billing_Amount) Revenue
FROM Fact_Hospital f
JOIN Dim_Insurance i
ON f.Insurance_ID=i.Insurance_ID
GROUP BY i.Insurance_Provider;

SELECT
Gender,
COUNT(*) Patients
FROM Dim_Patient
GROUP BY Gender;

SELECT
Medical_Condition,
COUNT(*) Patients
FROM Dim_Medical
GROUP BY Medical_Condition
ORDER BY Patients DESC;

SELECT
AVG(Billing_Amount)
FROM Fact_Hospital;

SELECT
AVG(Length_of_Stay)
FROM Dim_Date;

SELECT
Admission_Month,
COUNT(*) Admissions
FROM Dim_Date
GROUP BY Admission_Month;

SELECT
Age_Group,
COUNT(*) Patients
FROM Dim_Patient
GROUP BY Age_Group;

SELECT
d.Doctor_Name,
COUNT(*) Patients
FROM Fact_Hospital f
JOIN Dim_Doctor d
ON f.Doctor_ID=d.Doctor_ID
GROUP BY d.Doctor_Name
ORDER BY Patients DESC
LIMIT 10;


SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Hospital) AS Distinct_Hospitals
FROM Hospital_Data;

SELECT
    Hospital,
    COUNT(*) AS Patients,
    ROUND(AVG(Length_of_Stay),2) AS Avg_Stay
FROM Hospital_Data
GROUP BY Hospital
ORDER BY Patients DESC
LIMIT 20;

ALTER TABLE fact_hospital
ADD COLUMN Length_of_Stay INT;

UPDATE fact_hospital f
JOIN dim_date d
ON f.Date_ID = d.Date_ID
SET f.Length_of_Stay = d.Length_of_Stay;







