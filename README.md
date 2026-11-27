# 🏥 Healthcare & Hospital Operations Analytics (SQL)

## 📌 Project Overview
A structured SQL analytical query suite for a hospital and clinical operations database covering **Patients, Doctors, Appointments, Treatments, DoctorDepartments, and Prescriptions**. It answers core operational, financial, and patient-retention questions using analytical SQL patterns.

## 🗄️ Key Entities Analyzed
* **Patients & Appointments:** Visit frequency, multi-doctor visits, first visit tracking, and previous/next appointment intervals.
* **Doctors & Departments:** Appointment workload, revenue generation, rankings per department, and highest average treatment cost.
* **Treatments, Prescriptions & Revenue:** Spending distribution, revenue share percentage, high-value/loyal patients, and patient lifetime value (LTV).

## 🛠️ SQL Techniques Used
* **Common Table Expressions (CTEs):** Multi-step aggregations and comparative benchmarking against averages.
* **Window Functions:** `AVG() OVER()`, `SUM() OVER()`, `LAG()`, `LEAD()`, `ROW_NUMBER()`, and `RANK()`.
* **Aggregations & Joins:** `INNER JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`, and subqueries for KPI reporting.

## 📂 Repository Contents
* `hospital_analytics_queries.sql` — Complete set of 16 analytical SQL queries covering patient behavior, doctor performance, revenue contribution, and executive KPIs.
