1--the patients who visited more than one doctor

select PatientID , count(DoctorID) as "totalDoctor"
from Appointments
group by PatientID
having count(doctorID) > 1



---------------------------------------------

2--the doctor with the highest average treatment cost

with "DoctorAverages" AS (
select Doctors.DoctorID ,avg(treatments.Cost) as "avgcost"
from Doctors
inner join Appointments on Appointments.DoctorID=Doctors.DoctorID
inner join Treatments on Treatments.AppointmentID = Appointments.AppointmentID
group by doctors.doctorid
)
select DoctorID , avgcost
from DoctorAverages
where avgcost =(select max(avgcost) from DoctorAverages);


------------------------------------------------

3--patients whose total treatment cost exceeds the average spending of all patients  

With "PatientTotal" AS (
select PatientID , sum(cost) as "SumCost"
from Appointments
inner join Treatments
on Appointments.AppointmentID = Treatments.AppointmentID
group by PatientID
)
select PatientID , patienttotal.SumCost
from PatientTotal
where SumCost > (select avg(SumCost) from PatientTotal);


-----------------------------------------------

4--doctors who have more appointments than the average doctor

with "DocAPP" AS (
select DoctorID , count(appointmentID) as "CountApp"
from Appointments
group by DoctorID
)
select DocAPP.CountApp , DocAPP.DoctorID
from DocAPP
where CountApp >(select avg(CountApp) from docapp);

-----------------------------------------------

5--monthly appointment counts using a CTE to identify the busiest month

With "CountMonthDate" AS (
select count(appointmentid) as "CountApp" ,month(appointmentDate) as "CMD"
from Appointments
group by month(appointmentDate)
)
select top 1 CMD , CountApp
from CountMonthDate
order by CountApp desc;

---------------------------------------------
6--treatment cost alongside the average treatment cost for that patient
--without using GROUP BY (using AVG() OVER())

select PatientID,TreatmentName , Treatments.Cost ,
avg(cost)over(partition by patientID) AS "AvgCost"
from Treatments 
inner join Appointments on Treatments.AppointmentID = Appointments.AppointmentID


-----------------------------------------------
7--previous appointment date for each patient using LAG()

select AppointmentDate , 
lag(appointmentdate,1) over(partition by patientID order by appointmentDate) as LagAppDate
from Appointments


----------------------------------------
8--next appointment date for each patient using LEAD()

select AppointmentDate , lead(appointmentDate , 1 ) over(partition by patientID order by AppointmentDate)
from Appointments

-------------------------------------

9--the first appointment for every patient using ROW_NUMBER()

select patients.PatientID ,Appointments.AppointmentDate , 
row_number() over (partition by patients.patientid order by appointmentDate) "RowAppDate"
from Patients inner join Appointments on Patients.PatientID = Appointments.PatientID



-----------------------------------------------
10--percentage contribution of each patient's spending to total revenue 
--using SUM() OVER()

With PercentageContribution AS (
select DISTINCT Appointments.PatientID , sum(treatments.cost) over(partition by Appointments.patientID) as "PatientCost" ,
sum(treatments.cost) over() as " TotalHospitalRevenue"
from Treatments inner join Appointments
on Treatments.AppointmentID = Appointments.AppointmentID
)
select PatientID, PatientCost , [ TotalHospitalRevenue],
(PatientCost * 100.0 / [ TotalHospitalRevenue] ) as ContributionPercentage
from PercentageContribution;


-----------------------------------------------
11--patient spending leaderboard (Rank, Patient Name, Total Spending, Percentage of Total Revenue)

with " patient spending leaderboard " AS (
select Patients.FirstName , sum(treatments.Cost) as "sumCost",
rank() over (order by Sum(Treatments.Cost) DESC) as "RankPatient",
(select sum(treatments.cost) from Treatments )as "TotalHospitalCost"
from Patients inner join Appointments
on Patients.PatientID = Appointments.PatientID 
inner join Treatments 
on Appointments.AppointmentID = Treatments.AppointmentID
group by Patients.FirstName 
)
select FirstName ,RankPatient , TotalHospitalCost ,
(sumCost * 100.0 / TotalHospitalCost) as "Percentage of Total Revenue"
from [ patient spending leaderboard ] ;






----------------------------------------------

12--"loyal patients" who visited at least 3 times and spent more than the average patient

with "loyalPatients" AS (
select Patients.PatientID,Patients.FirstName,sum(cost) as "PatientSumCost" ,
count(appointments.AppointmentID) as "VisitCount"
from patients inner join Appointments
on Patients.PatientID = Appointments.PatientID 
inner join Treatments 
on Appointments.AppointmentID = Treatments.AppointmentID
group by Patients.PatientID , Patients.FirstName
)
select PatientID, FirstName , PatientSumCost , VisitCount
from loyalPatients
where VisitCount >=3 and PatientSumCost >(select Avg(patientSumCost) from loyalPatients);

---------------------------------------------

13--doctor performance report (Doctor, Number of Patients, Number of Appointments, Revenue Generated, Revenue Rank)


select Doctors.FirstName , Count( DISTINCT Appointments.PatientID) as "CountPatients",
Count(Appointments.AppointmentID) as "CountApp",
sum(cost) as "RevenueGenerated",
rank() over(order by Sum(Cost) desc ) AS "Revenue Rank "
from Doctors
inner join Appointments on Doctors.DoctorID = Appointments.DoctorID
inner join Treatments on Treatments.AppointmentID = Appointments.AppointmentID
group by Doctors.FirstName;



-----------------------------

14--top doctor by revenue for each department using CTE and ROW_NUMBER()
with "DoctorDEP" AS (
select  DoctorDepartments.DoctorID ,DoctorDepartments.DepartmentID , sum(treatments.cost) as "TotalRevenue"
from DoctorDepartments inner join Appointments 
on DoctorDepartments.DoctorID = Appointments.DoctorID
inner join Treatments on Treatments.AppointmentID=Appointments.AppointmentID
group by DoctorDepartments.DoctorID , DoctorDepartments.DepartmentID
)
select DoctorID,DepartmentID,TotalRevenue, 
row_number() over (partition by departmentid order by totalrevenue desc) as "RN"
from DoctorDEP;




-----------------------------------
15--patient lifetime value (LTV) including total visits, treatments, prescriptions, and spending

select Patients.PatientID, Patients.FirstName , count(distinct appointments.AppointmentID) as "TotalVisits",
count(DISTINCT treatments.treatmentid) AS "CountTreatment" , count(DISTINCT PrescriptionID) as "CountPrescripion" ,
sum(DISTINCT treatments.cost) as "SumCost"
from Patients left join Appointments on Patients.PatientID = Appointments.PatientID
left join Treatments on Treatments.AppointmentID = Appointments.AppointmentID
left join Prescriptions on Prescriptions.AppointmentID = Treatments.AppointmentID
group by Patients.PatientID , Patients.FirstName;


-----------------------------------------
16--executive dashboard query returning totals for patients, doctors, appointments, treatments, revenue,
--and average revenue per patient


select
(select count(*) from Patients) as TotalPatients,
(select count(*) from Doctors)as TotalDoctors,
(select count(*) from Appointments)as TotalAppointments,
(select count(*) from Treatments)as TotalTreatments,
(select sum(cost) from Treatments)as TotalRevenue,
(select sum(Cost) from Treatments) * 1.0 / (select count(*) from Patients) as "avgrevenuePerPatient"





