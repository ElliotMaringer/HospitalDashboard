# Hospital Dashboard — SQL + Tableau

This repository transforms raw hospital datasets into three analysis-ready tables and a Tableau dashboard. All analytical datasets are generated with SQL Server queries (date conversions, aggregations, and joins) and exported for visualization.

---

## Repository Structure

**data/**
- `patients.xlsx` — Individual patient records with demographics, service type, arrival/departure dates, and satisfaction.
- `services_weekly.xlsx` — Weekly service-level metrics (patients requested/admitted/refused, available beds, staff morale, satisfaction, events).
- `staff.xlsx` — Staff master information (id, role, department).
- `staff_schedule.xlsx` — Staff schedules including service, week, role, and attendance.

**sql/**
- `HospitalQueries.sql` — All SQL used to normalize dates, compute patient stay length, classify age groups, derive admission/refusal/utilization rates, and join staffing data to service outcomes.

**tables/**
- `Table1.xlsx` — Patient utilization & experience by service and week.
- `Table2.xlsx` — Service demand, refusal/admission rates, and weekly/monthly breakdowns.
- `Table3.xlsx` — Staffing (doctors/nurses present) joined with refusals, admissions, and utilization metrics.

---

## Data Notes

Core fields across datasets include:
- Patients: `arrival_date`, `departure_date`, `StayLength`, `ArrivalWeek`, `AgeGroup`, `satisfaction`.
- Services Weekly: `patients_request`, `patients_admitted`, `patients_refused`, `available_beds`, `staff_morale`, `patient_satisfaction`, `week`, `month`.
- Staff: `staff_id`, `role`, `service`.
- Staff Schedule: `week`, `service`, `role`, `present`.

The SQL pipeline creates derived fields like:
- `StayLength = DATEDIFF(day, ArrivalDate, DepartureDate)`
- `ArrivalWeek = DATEPART(week, ArrivalDate)`
- `AgeGroup` buckets (`0–17`, `18–35`, `36–55`, `56–75`, `76+`)
- `AdmissionRate`, `RefusalRate`, `UtilizationRate`
- Staff present counts per role (`NumDoctors`, `NumNurses`)

---

## Outputs and What They Show

1. **Patient Utilization & Experience (Table1)**  
   Service-level weekly counts of patients, average stay length, and satisfaction statistics.  
   *Insight:* See which services handle the most patients and how satisfaction trends with stay length.

2. **Service Demand & Refusal Pressure (Table2)**  
   Monthly × weekly breakdown of requests, admissions, refusals, and bed availability.  
   *Insight:* Identify seasonal bottlenecks (e.g., spikes in Emergency refusals during flu season).

3. **Staffing vs Outcomes (Table3)**  
   Join of staff schedules with service demand: staff counts, refusal/admission rates, and utilization.  
   *Insight:* Show how staffing levels correlate with refusals and utilization efficiency.

---

## Design Choices

- Patient dates normalized with explicit `DATE` columns for clean grouping and week-of-year calculation.
- Age groups added directly in SQL for straightforward demographic breakdowns.
- Staff attendance (`present=1`) used to count only actual staff coverage.
- Rates (`RefusalRate`, `AdmissionRate`) computed from **SUMs** to avoid row-level bias.
- Tableau calculated fields (e.g., `Patients per Staff`, `WeekInMonth`) used to highlight efficiency and time patterns.






