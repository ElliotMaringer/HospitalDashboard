-- View the current Patients table
Select *
from Hospital..Patients


-- Add a new column ArrivalDate (Date type) to store arrival dates in proper format
Alter Table Hospital..Patients
ADD ArrivalDate Date;

-- Populate ArrivalDate by converting from the existing arrival_date column
Update Hospital..Patients
Set ArrivalDate = Convert(Date, arrival_date)

-- Add a new column DepartureDate (Date type) to store departure dates
Alter table Hospital..Patients
Add DepartureDate Date;

-- Populate DepartureDate by converting from the existing departure_date column
Update Hospital..Patients
Set DepartureDate = Convert(Date, departure_date)

-- Add a new column StayLength (int) to store length of stay in days
Alter table Hospital..Patients
Add StayLength INT

-- Calculate StayLength as the difference in days between arrival and departure
Update Hospital..Patients
Set StayLength = DATEDIFF(day, ArrivalDate, DepartureDate)

-- Add a new column ArrivalWeek (int) to store the week number of arrival
Alter table Hospital..Patients
Add ArrivalWeek INT;

-- Populate ArrivalWeek using DATEPART function
Update Hospital..Patients
Set ArrivalWeek = DATEPART(week, ArrivalDate)

-- Add a new column AgeGroup (varchar) to categorize patients into age buckets
Alter table Hospital..Patients
Add AgeGroup VarChar(10);

-- Populate AgeGroup based on age ranges
Update Hospital..Patients
Set AgeGroup = Case
	When age < 18 then '0-17'
	When age Between 18 and 35 then '0-35'
	When age Between 36 and 55 then '36-55'
	When age between 56 and 75 then '56-75'
	Else '76+'
End

-- Aggregate query: shows number of patients, average satisfaction, and stay length per service
Select 
	service, 
	Count(patient_id) as NumPatients, 
	AVG(Satisfaction) as AvgSatisfaction, 
	AVG(StayLength) as AvgStayLength
From Hospital..Patients
Group by service;


-- CTE to count doctors and nurses present each week per service
With StaffPresent AS (
	Select
		sc.service,
		sc.week,
		Count(Distinct Case When sc.role = 'doctor' AND sc.present = 1 then sc.staff_id end) as NumDoctors,
		Count(Distinct Case When sc.role = 'nurse' AND sc.present = 1 then sc.staff_id end) as NumNurses
	From Hospital..StaffSchedule as sc
	Group by sc.service, sc.week
) 
-- Join WeeklyServices with StaffPresent to compare staff, beds, patients, and rates
Select 
	s.service,
	s.week,
	s.month,
	sp.NumDoctors,
	sp.NumNurses,
	sp.NumDoctors + sp.NumDoctors as AvailableStaff,   -- NOTE: adds doctors twice; may be intended as doctors + nurses
	s.available_beds,
	s.patients_request,
	s.patients_admitted,
	s.patients_refused,
	CAST(s.patients_refused as float) / s.patients_request as RefusalRate,
	CAST(s.patients_admitted as float) / s.patients_request as AdmissionRate,
	CAST(s.patients_admitted as float) / s.available_beds as UtilizationRate
From Hospital..WeeklyServices as s
Left Join StaffPresent as sp
	on sp.service = s.service
	and sp.week = s.week
order by s.service, s.week


-- Aggregate query: refusal/admission rates and requests per service, month, and week-in-month
SELECT
    s.service,
    s.month,
    ((CAST(s.week AS int) - 1) % 4) + 1 AS WeekInMonth,   -- Maps week number into 1-4 within each month
    SUM(s.patients_request) AS PatientsRequested,
    SUM(s.patients_refused) AS PatientsRefused,
    CAST(SUM(s.patients_refused)  AS float) / NULLIF(SUM(s.patients_request), 0) AS RefusalRate,
    CAST(SUM(s.patients_admitted) AS float) / NULLIF(SUM(s.patients_request), 0)       AS AdmissionRate,
    SUM(s.available_beds) AS AvailableBeds
FROM Hospital..WeeklyServices AS s
GROUP BY
    s.service,
    s.month,
    ((CAST(s.week AS int) - 1) % 4) + 1
ORDER BY
    s.service, s.month, WeekInMonth;
