create database emergency_room;
use emergency_room;

create table Patients(
	Patient_ID char(5) primary key,
    Full_Name varchar(100) not null,
    Admission_Time datetime default current_timestamp
);

create table Vitals_Logs(
	Log_ID int primary key auto_increment,
	Patient_ID char(5),
    Heart_Rate int check (Heart_Rate > 0),
    Blood_Pressure varchar(10),
    Record_Time datetime default current_timestamp,
    foreign key (Patient_ID) references Patients(Patient_ID)
);

insert into Patients (Patient_ID, Full_Name)
values
	('BN001', 'Nguyen Van A'),
	('BN002', 'Tran Thi B'),
	('BN003', 'Le Van C'),
	('BN004', 'Pham Thi D');
    
insert into Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
values
	('BN001', 85, '120/80', '2026-05-05 08:00:00'),
	('BN001', 130, '140/90', '2026-05-05 09:00:00'),
	('BN002', 75, '110/70', '2026-05-05 08:30:00'),
	('BN003', 45, '100/60', '2026-05-05 07:50:00');

create index idx_patient_record_time
on Vitals_Logs(Patient_ID, Record_Time desc);

create view ER_Dashboard_View as
select 
	p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    ifnull(v1.Heart_Rate, 'Pending') as Heart_Rate,
    v1.Blood_Pressure,
    v1.Record_Time,
	case 
        when v1.Heart_Rate > 120 or v1.Heart_Rate < 50 then 'CRITICAL'
        when v1.Heart_Rate is null then 'Pending'
        else 'STABLE'
    end as Urgency_Level
from Patients p
left join Vitals_Logs v1 on v1.Patient_ID = p.Patient_ID
	and v1.Record_Time = (
        select MAX(v2.Record_Time)
        from Vitals_Logs v2
        where v2.Patient_ID = p.Patient_ID
	);

select * from ER_Dashboard_View;

update ER_Dashboard_View
set Heart_Rate = 80
where Patient_ID = 'BN001';
-- Hệ thống chặn hành vi thay đổi sữ liệu
	