CREATE DATABASE Nikhil05

select * from employee_data

-- emp_id 
select emp_id  from employee_data  where 
isnumeric(emp_id)=0 or emp_id  is null  or emp_id = ''



-- emp_name 
select emp_name from employee_data
-- either [a-z][A-Z] [ ] 

CREATE  FUNCTION CLEANAPLHABETSONLY (@INPUT NVARCHAR(MAX))
RETURNS  NVARCHAR(MAX)
AS 
BEGIN 
     WHILE PATINDEX('%[^a-zA-Z ]%', @input)>0
	   set @INPUT = stuff(@input,PATINDEX('%[^a-zA-Z ]%', @input),1,'')
	       -- stuff(@inpout, position , lenth, replacement)
	   return trim(@input)
END

select dbo.CLEANAPLHABETSONLY(emp_name) from employee_data

update employee_data 
set  emp_name=  dbo.CLEANAPLHABETSONLY(emp_name)

select * from employee_data


---- 
-- DEPT-ROLE 
ALTER TABLE EMPLOYEE_DATA 
ADD DEPARTMENT VARCHAR(100), ROLE VARCHAR(100)

SELECT DISTINCT DEPT_ROLE FROM EMPLOYEE_DATA

-- NORMALIZE TO  '-'
UPDATE  EMPLOYEE_DATA 
SET DEPT_ROLE =  REPLACE(REPLACE(DEPT_ROLE ,'&', '-'), ' - ','-')

SELECT DISTINCT DEPT_ROLE FROM EMPLOYEE_DATA


SELECT * FROM EMPLOYEE_DATA

SELECT TRIM(LEFT(DEPT_ROLE, CHARINDEX('-', DEPT_ROLE)-1)) 'DEPARTMENT' FROM EMPLOYEE_DATA
SELECT TRIM(SUBSTRING(DEPT_ROLE , CHARINDEX('-' , DEPT_ROLE )+1, LEN(DEPT_ROLE))) AS 'ROLE' FROM EMPLOYEE_DATA
     -- SUBSTRING(VALUE , STARTING ,LEN)
	SELECT SUBSTRING('Ajay Sati', 5, 100)


UPDATE EMPLOYEE_DATA
SET 
  DEPARTMENT = TRIM(LEFT(DEPT_ROLE, CHARINDEX('-', DEPT_ROLE)-1)),
  ROLE =TRIM(SUBSTRING(DEPT_ROLE , CHARINDEX('-' , DEPT_ROLE )+1, LEN(DEPT_ROLE)))

SELECT * FROM EMPLOYEE_DATA



----- ********************---
-- contact_info

alter table  employee_data 
add email varchar(100), phone_number varchar(20)

select * from employee_data


select CHARINDEX('|',REPLACE(REPLACE(REPLACE(CONTACT_INFO, '/','|'), ';','|'),'&','|')) AS CNT FROM EMPLOYEE_DATA
 
UPDATE EMPLOYEE_DATA 
SET CONTACT_INFO = REPLACE(REPLACE(REPLACE(CONTACT_INFO, '/','|'), ';','|'),'&','|')

SELECT * FROM EMPLOYEE_DATA


UPDATE EMPLOYEE_DATA
SET 
  email = TRIM(LEFT(CONTACT_INFO, CHARINDEX('|', CONTACT_INFO)-1)),
  Phone_number =TRIM(SUBSTRING(CONTACT_INFO , CHARINDEX('|' , CONTACT_INFO )+1, LEN(CONTACT_INFO)))

select * from employee_data



-- phone -number column
create function  cleannumericonly (@input  nvarchar(max))
returns nvarchar(100)
as
begin 
   while  PATINDEX('%[^0-9]%', @input)>0
       set @input =  STUFF(@input, PATINDEX('%[^0-9]%',@input), 1, '')
	RETURN @INPUT
end


UPDATE EMPLOYEE_DATA 
SET PHONE_NUMBER = dbo.cleannumericonly(PHONE_NUMBER)

SELECT * FROM EMPLOYEE_DATA



--- SKILLS



-- PROJECTS 

SELECT DISTINCT PROJECTS FROM EMPLOYEE_DATA

UPDATE EMPLOYEE_DATA 
SET  PROJECTS  = REPLACE(REPLACE(PROJECTS , '_',''),'-','')

SELECT * FROM EMPLOYEE_DATA


-- RAMARKS
    -- PROMOTED , TRANSFERRED ,  ACTIVE , NEED LEARNING , LEFT
	-- CREATE TWO COLLUMNS -- ONE FOR STORING THE VALUES OF TRANSFERRED DATA , TRAINING 

ALTER TABLE EMPLOYEE_DATA
ADD TRANSFERRED_TO_DEPARTMENT  VARCHAR(100),
   TRAINING_REQUIRED VARCHAR(100)

SELECT * FROM Employee_DATA

SELECT trim(substring(remarks, CHARINDEX('TO' , REMARKS)+3, LEN(remarks))) FROM Employee_DATA   WHERE  REMARKS LIKE '%Transferred to%'
 
 update Employee_data 
 set  TRANSFERRED_TO_DEPARTMENT= trim(substring(remarks, CHARINDEX('TO' , REMARKS)+3, LEN(remarks)))
 WHERE  REMARKS LIKE '%Transferred to%'


 -- training 
 SELECT trim(substring(remarks, CHARINDEX(',' , REMARKS)+1, LEN(remarks))) FROM Employee_DATA   WHERE  REMARKS LIKE '%Needs Training%'

 update Employee_data 
 set TRAINING_REQUIRED= trim(substring(remarks, CHARINDEX(',' , REMARKS)+1, LEN(remarks)))
 WHERE  REMARKS LIKE '%Needs Training%'


 select * from employee_data

 update employee_data 
 set remarks = 'Transferred'
 where remarks like 'Transferred to%'


  update employee_data 
 set remarks = 'Need Training'
 where remarks like 'Needs Training%'

 update employee_data 
 set remarks = 'Promoted'
 where remarks like 'Promoted%'


 update employee_data 
 set remarks = 'Left'
 where remarks like '%left%'


 update employee_data 
 set remarks = 'Active'
 where remarks like '%active%'

 select * from Employee_data

 select distinct remarks from employee_data



 -----





 select column_name  from INFORMATION_SCHEMA.COLUMNS where TABLE_NAME = 'employee_data'



 select * from Employee_data



 -- DATABASE CREATION 


-- department
CREATE TABLE DEPARTMENT 
(
   DEPARTMENT_ID  INT IDENTITY(1,1) PRIMARY KEY,
   Department_Name  varchar(100) unique not null
)
-- insert 
insert into DEPARTMENT(Department_Name)
select distinct DEPARTMENT from employee_data
select * from DEPARTMENT






-- role 
CREATE TABLE Role (
    Role_ID INT IDENTITY(1,1) PRIMARY KEY,
    Role_Name VARCHAR(100) UNIQUE NOT NULL
);
-- insert 
insert into role(role_Name) 
select distinct role from employee_data
select * from Role 



-- employee table 
CREATE TABLE Employee (
    Emp_ID INT PRIMARY KEY,
    Emp_Name VARCHAR(100) NOT NULL,
    Department_ID INT,
    Role_ID INT,
    Joining_Date DATE,
    Email VARCHAR(150),
    Phone_Number VARCHAR(20),
    Salary decimal(10,2),
    Employee_Status VARCHAR(50),
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID),
    FOREIGN KEY (Role_ID) REFERENCES Role(Role_ID)
);
-- insert
insert into Employee(Emp_ID,Emp_Name,Department_ID,Role_ID,Joining_Date,Email,Phone_Number,Salary,Employee_Status)
select Em.emp_id , Em.emp_name, d.DEPARTMENT_ID, r.Role_ID,em.joining_date, em.email, Em.phone_number, Em.salary, Em.remarks
from Employee_data as em join DEPARTMENT as d on Em.Department= d.Department_Name
join Role as r on Em.role = r.Role_Name

select * from Employee





-- skill
CREATE TABLE Skill (
    Skill_ID INT IDENTITY(1,1) PRIMARY KEY,
    Skill_Name VARCHAR(100) UNIQUE NOT NULL
);
-- insert 
insert into Skill(Skill_Name)
select distinct(value) from Employee_data cross apply  string_split(skills, ',')
select * from skill










-- employee_skill
CREATE TABLE Employee_Skill (
    Emp_ID INT,
    Skill_ID INT,
    PRIMARY KEY (Emp_ID, Skill_ID),
    FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
);
-- insert 
insert into Employee_Skill(Emp_ID, Skill_ID)
select emp_id , Skill_ID from 
(
select emp_id ,value from Employee_data cross apply  string_split(skills, ',')
)s 
join Skill as  sk on s.value= sk.Skill_Name

select * from Employee_Skill



-- project 
CREATE TABLE Project (
    Project_ID INT IDENTITY(1,1) PRIMARY KEY,
    Project_Name VARCHAR(100) UNIQUE NOT NULL
);
insert into Project (Project_Name)
select distinct(value) from Employee_data cross apply  string_split(projects, ',')



-- employee project 
CREATE TABLE Employee_Project (
    Emp_ID INT,
    Project_ID INT,
    PRIMARY KEY (Emp_ID, Project_ID),
    FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID),
    FOREIGN KEY (Project_ID) REFERENCES Project(Project_ID)
);
-- insert 
insert into Employee_Project(Emp_ID, Project_ID)
select emp_id , Project_ID from 
(
select emp_id ,value from Employee_data cross apply  string_split(projects, ',')
)s 
join project as p  on s.value= p.Project_Name

select * from Employee_Project


-- tranfer history 
CREATE TABLE Employee_Transfer (
    Transfer_ID INT IDENTITY(1,1) PRIMARY KEY,
    Emp_ID INT,
    To_Department_ID INT,
    FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID),
    FOREIGN KEY (To_Department_ID) REFERENCES Department(Department_ID)
);






-- employee training
CREATE TABLE Employee_Training (
    Training_ID INT IDENTITY(1,1) PRIMARY KEY,
    Emp_ID INT,
    Training_Note VARCHAR(255),
    FOREIGN KEY (Emp_ID) REFERENCES Employee(Emp_ID)
);

insert into Employee_Training(Emp_ID, Training_Note)
select emp_id , training_required from employee_data where training_required is not null

select * from Employee_Training
select * from employee_data