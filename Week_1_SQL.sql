-- Week 1 SQL Assignment
-- SQL Server

-- Q1.1 Batch setup & rollback test
create table course_batches (
    batch_id int primary key,
    subject_id varchar(5) not null,
    batch_name varchar(40) not null,
    start_date date not null,
    capacity int check (capacity > 0),
    trainer varchar(40) null,
    status varchar(10) default 'Planned'
);

insert into course_batches (batch_id, subject_id, batch_name, start_date, capacity, trainer)
values 
    (1, 'S01', 'SQL Morning Batch', '2026-04-01', 30, null),
    (2, 'S02', 'Python Weekend Batch', '2026-04-05', 25, 'Ritu Sharma'),
    (3, 'S03', 'Visualization Evening', '2026-05-10', 20, null),
    (4, 'S01', 'SQL Evening Batch', '2026-03-20', 30, 'Amit Bansal');

-- Check invalid capacity
begin try
    insert into course_batches (batch_id, subject_id, batch_name, start_date, capacity, trainer)
    values (5, 'S04', 'Stats Crash Course', '2026-04-15', 0, null);
end try
begin catch
    print error_message();
end catch;

update course_batches set trainer = 'Neha Joshi' where batch_id = 1;
update course_batches set trainer = 'Ritu Sharma' where batch_id = 3;

begin tran;
    delete from course_batches where status = 'Planned';
rollback tran;

update course_batches
set status = 'Open'
where start_date <= '2026-04-01';

select * from course_batches order by batch_id;


-- Q1.2 Jaipur & delhi admissions list
create table students (
    student_id int primary key,
    student_name varchar(50),
    gender char(1),
    city varchar(30),
    email varchar(60),
    phone varchar(15),
    dob date,
    join_date date
);

insert into students values
(101, ' aarav sharma ', 'M', 'Jaipur', 'aarav.sharma@gmail.com', '9876543210', '2004-05-12', '2026-01-05'),
(102, 'Diya Patel', 'F', 'Ahmedabad', 'diya.patel@yahoo.com', null, '2003-11-23', '2026-01-10'),
(103, 'Kabir Singh', 'M', 'Delhi', null, '9812345678', '2004-02-02', '2026-01-18'),
(104, 'Meera Iyer', 'F', 'Chennai', 'meera.iyer@outlook.com', '9900112233', null, '2026-02-03'),
(105, 'rohan VERMA', 'M', 'Jaipur', 'rohan.verma@gmail.com', '9811122233', '2005-07-30', '2026-02-14'),
(106, 'Sana Khan', 'F', 'Delhi', null, null, null, '2026-02-20'),
(107, 'Ishaan Gupta', 'M', 'Pune', 'ishaan.gupta@gmail.com', '9822001100', '2004-09-09', '2026-03-01'),
(108, 'Ananya Rao', 'F', null, null, null, '2003-12-19', '2026-03-05'),
(109, 'Vikram Joshi', 'M', 'Jaipur', 'vikram.joshi@yahoo.com', '9876501234', '2004-01-25', '2026-03-11'),
(110, 'Neha Kapoor', 'F', 'Mumbai', 'neha.kapoor@gmail.com', '9800098000', '2005-03-14', '2026-03-20');

select student_id, student_name, city, join_date
from students
where (city = 'Jaipur' or city = 'Delhi')
  and join_date between '2026-02-01' and '2026-03-31'
order by join_date desc;

select distinct city
from students
where city is not null
order by city;


-- Q1.3 Contact string cleanup & masking
select 
    student_id,
    upper(ltrim(rtrim(student_name))) as clean_name,
    coalesce(substring(email, 1, nullif(charindex('@', email), 0) - 1), 'Not Provided') as email_user,
    coalesce(stuff(email, 1, charindex('@', email), ''), 'Not Provided') as email_domain,
    case when phone is null then 'Not Provided'
         else concat('XXXXXX', right(phone, 4)) end as masked_phone,
    datename(mm, join_date) as join_month,
    datediff(dd, join_date, '2026-10-01') as days_with_us
from students
order by student_id;


-- Q1.4 Handling nulls in student profiles & fees
create table fee_payments (
    payment_id varchar(10) primary key,
    student_id int,
    subject_id varchar(5),
    payment_date date,
    amount decimal(10, 2),
    status varchar(20)
);

insert into fee_payments values
('P01', 101, 'S01', '2026-01-06', 4000, 'Success'),
('P02', 101, 'S02', '2026-01-20', 5000, 'Success'),
('P03', 102, 'S01', '2026-01-11', 4000, 'Failed'),
('P04', 102, 'S01', '2026-01-12', 4000, 'Success'),
('P05', 103, 'S02', '2026-01-19', 2500, 'Success'),
('P06', 103, 'S03', '2026-02-01', 3500, 'Success'),
('P07', 104, 'S01', '2026-02-04', 4000, 'Success'),
('P08', 105, 'S02', '2026-02-15', 5000, 'Success'),
('P09', 105, 'S04', '2026-02-16', null, 'Pending'),
('P10', 103, 'S02', '2026-02-19', 2500, 'Success'),
('P11', 107, 'S01', '2026-03-02', 4000, 'Success'),
('P12', 107, 'S02', '2026-03-03', 5000, 'Refunded'),
('P13', 108, 'S03', '2026-03-06', 3500, 'Success'),
('P14', 109, 'S01', '2026-03-12', 4000, 'Success'),
('P15', 110, 'S05', '2026-03-21', 4500, 'Success');

select 
    student_id,
    ltrim(rtrim(student_name)) as student_name,
    iif(email is null, 1, 0) + iif(phone is null, 1, 0) + iif(city is null, 1, 0) + iif(dob is null, 1, 0) as missing_fields,
    case 
        when email is not null and phone is not null and city is not null and dob is not null then 'Complete'
        when email is null and phone is null then 'Contact Missing'
        else 'Partially Complete'
    end as profile_status
from students
order by student_id;

select 
    payment_id,
    student_id,
    amount,
    status,
    iif(amount is null, 'Amount Missing', iif(status <> 'Success', 'Not Collected', 'Collected')) as payment_class
from fee_payments
order by payment_id;

-- Compare average fees
select 
    convert(decimal(10, 2), round(avg(amount), 2)) as avg_amount_correct,
    convert(decimal(10, 2), round(avg(isnull(amount, 0)), 2)) as avg_amount_wrong
from fee_payments;


-- Q1.5 Subject enrollment demand
create table subjects (
    subject_id varchar(5) primary key,
    subject_name varchar(50),
    fee decimal(10, 2),
    max_seats int
);

insert into subjects values
('S01', 'SQL Fundamentals', 4000, 30),
('S02', 'Python Programming', 5000, 30),
('S03', 'Data Visualization', 3500, 20),
('S04', 'Statistics', 3000, 25),
('S05', 'Cloud Basics', 4500, 20),
('S06', 'Machine Learning', 6000, 15);

create table enrollments (
    enrollment_id varchar(10) primary key,
    student_id int,
    subject_id varchar(5),
    enroll_date date
);

insert into enrollments values
('E01', 101, 'S01', '2026-01-06'), ('E02', 101, 'S02', '2026-01-06'),
('E03', 102, 'S01', '2026-01-11'), ('E04', 103, 'S02', '2026-01-19'),
('E05', 103, 'S03', '2026-02-01'), ('E06', 104, 'S01', '2026-02-04'),
('E07', 105, 'S02', '2026-02-15'), ('E08', 105, 'S04', '2026-02-15'),
('E09', 107, 'S01', '2026-03-02'), ('E10', 107, 'S02', '2026-03-02'),
('E11', 108, 'S03', '2026-03-06'), ('E12', 109, 'S01', '2026-03-12'),
('E13', 110, 'S05', '2026-03-21'), ('E14', 112, 'S02', '2026-03-25');

-- Count valid enrollments
select 
    s.subject_id,
    s.subject_name,
    count(st.student_id) as enrolled_students,
    s.max_seats - count(st.student_id) as seats_left,
    case 
        when count(st.student_id) >= 4 then 'High'
        when count(st.student_id) >= 2 then 'Medium'
        when count(st.student_id) = 1 then 'Low'
        else 'No Demand'
    end as demand_level
from subjects s
left join enrollments e on s.subject_id = e.subject_id
left join students st on e.student_id = st.student_id
group by s.subject_id, s.subject_name, s.max_seats
order by enrolled_students desc, s.subject_id;


-- Q1.6 Monthly & subject revenue
select 
    left(convert(varchar(10), payment_date, 120), 7) as pay_month,
    count(iif(status = 'Success', 1, null)) as successful_payments,
    convert(int, sum(iif(status = 'Success', amount, 0))) as total_revenue,
    convert(int, avg(iif(status = 'Success', amount, null))) as avg_payment,
    count(iif(status <> 'Success', 1, null)) as other_payments
from fee_payments
group by left(convert(varchar(10), payment_date, 120), 7)
having sum(iif(status = 'Success', amount, 0)) >= 15000
order by pay_month;

select 
    s.subject_name,
    convert(int, sum(p.amount)) as total_revenue
from fee_payments p
join subjects s on p.subject_id = s.subject_id
where p.status = 'Success'
group by s.subject_name
having sum(p.amount) > 8000
order by total_revenue desc;


-- Q1.7 Finding unmatched records
create table store_customers (
    customer_id varchar(10) primary key,
    customer_name varchar(50),
    city varchar(30)
);

insert into store_customers values
('C01', 'Rahul Mehta', 'Jaipur'), ('C02', 'Priya Nair', 'Kochi'),
('C03', 'Arjun Das', 'Kolkata'), ('C04', 'Fatima Sheikh', 'Mumbai'),
('C05', 'Karan Malhotra', 'Delhi');

create table store_orders (
    order_id varchar(10) primary key,
    customer_id varchar(10),
    order_date date,
    amount int
);

insert into store_orders values
('O1001', 'C01', '2026-03-01', 1200), ('O1002', 'C02', '2026-03-02', 850),
('O1003', 'C01', '2026-03-05', 430), ('O1004', 'C07', '2026-03-06', 999),
('O1005', 'C04', '2026-03-08', 2100), ('O1006', null, '2026-03-09', 300);

select st.student_id, st.student_name, st.city
from students st
left join enrollments en on st.student_id = en.student_id
where en.enrollment_id is null;

select c.customer_id, c.customer_name, c.city
from store_customers c
where not exists (select 1 from store_orders o where o.customer_id = c.customer_id);

select 
    o.order_id,
    o.customer_id,
    o.amount,
    iif(o.customer_id is null, 'Guest order - no customer', 'Customer not found') as issue
from store_orders o
left join store_customers c on o.customer_id = c.customer_id
where c.customer_id is null;


-- Q1.8 Five-table order summary
create table customers (
    customer_id varchar(10) primary key,
    customer_name varchar(50),
    city varchar(30),
    signup_date date
);

insert into customers values
('C01','Rahul Mehta','Jaipur','2025-11-02'),('C02','Priya Nair','Kochi','2025-12-15'),
('C03','Arjun Das','Kolkata','2026-01-08'),('C04','Fatima Sheikh','Mumbai','2026-01-20'),
('C05','Karan Malhotra','Delhi','2026-02-11'),('C06','Sneha Kulkarni','Pune','2026-02-25');

create table products (
    product_id varchar(10) primary key,
    product_name varchar(50),
    category varchar(30),
    unit_price int
);

insert into products values
('P1','Wireless Mouse','Electronics',799),('P2','USB-C Hub','Electronics',1999),
('P3','Notebook A5','Stationery',120),('P4','Gel Pen Pack','Stationery',250),
('P5','Desk Lamp','Home',1499),('P6','Water Bottle','Home',499);

create table orders (
    order_id int primary key,
    customer_id varchar(10) references customers(customer_id),
    order_date date,
    status varchar(20)
);

insert into orders values
(1001,'C01','2026-03-02','Delivered'),(1002,'C02','2026-03-03','Delivered'),
(1003,'C01','2026-03-10','Delivered'),(1004,'C03','2026-03-12','Cancelled'),
(1005,'C04','2026-03-15','Shipped'),(1006,'C05','2026-03-18','Delivered'),
(1007,'C01','2026-04-01','Shipped'),(1008,'C06','2026-04-03','Pending');

create table order_items (
    order_id int,
    product_id varchar(10),
    qty int,
    unit_price int
);

insert into order_items values
(1001,'P1',2,799),(1001,'P3',5,120),(1002,'P2',1,1999),
(1003,'P4',2,250),(1003,'P6',1,499),(1004,'P5',1,1499),
(1005,'P1',1,799),(1005,'P2',1,1999),(1005,'P3',10,120),
(1006,'P6',3,499),(1007,'P5',1,1499),(1008,'P4',4,250);

create table payments (
    payment_id varchar(10) primary key,
    order_id int,
    payment_date date,
    amount int,
    method varchar(20)
);

insert into payments values
('PM01',1001,'2026-03-02',2198,'UPI'),('PM02',1002,'2026-03-03',1000,'Card'),
('PM03',1002,'2026-03-05',999,'Card'),('PM04',1003,'2026-03-10',500,'UPI'),
('PM05',1005,'2026-03-15',3998,'NetBanking'),('PM06',1006,'2026-03-18',1497,'UPI'),
('PM07',1009,'2026-04-02',750,'UPI'),('PM08',1004,'2026-03-12',1499,'Card');

-- Calculate totals separately to avoid duplicate rows
select 
    o.order_id,
    c.customer_name,
    o.order_date,
    o.status,
    isnull(li.item_count, 0) as item_count,
    isnull(li.order_value, 0) as order_value,
    isnull(pm.paid_amount, 0) as paid_amount,
    isnull(li.order_value, 0) - isnull(pm.paid_amount, 0) as balance,
    case 
        when isnull(pm.paid_amount, 0) >= isnull(li.order_value, 0) then 'Paid'
        when isnull(pm.paid_amount, 0) > 0 then 'Partially Paid'
        else 'Unpaid'
    end as payment_status
from orders o
join customers c on o.customer_id = c.customer_id
left join (
    select oi.order_id, sum(oi.qty) as item_count, sum(oi.qty * oi.unit_price) as order_value
    from order_items oi
    join products pr on oi.product_id = pr.product_id
    group by oi.order_id
) li on o.order_id = li.order_id
left join (
    select order_id, sum(amount) as paid_amount
    from payments
    group by order_id
) pm on o.order_id = pm.order_id
order by o.order_id;


-- Q1.9 Order vs payment reconciliation
select 
    isnull(o.order_id, p.order_id) as order_id,
    o.status as order_status,
    o.order_value,
    isnull(p.paid_amount, 0) as paid_amount,
    case 
        when o.order_id is null then 'Unknown Order'
        when o.status = 'Cancelled' and isnull(p.paid_amount, 0) > 0 then 'Refund Required'
        when o.status <> 'Cancelled' and isnull(p.paid_amount, 0) = 0 then 'Payment Missing'
        when isnull(p.paid_amount, 0) < o.order_value then 'Short Paid'
    end as recon_status
from (
    select ord.order_id, ord.status, sum(oi.qty * oi.unit_price) as order_value
    from orders ord
    left join order_items oi on ord.order_id = oi.order_id
    group by ord.order_id, ord.status
) o
full outer join (
    select order_id, sum(amount) as paid_amount
    from payments
    group by order_id
) p on o.order_id = p.order_id
where o.order_id is null
   or (o.status = 'Cancelled' and isnull(p.paid_amount, 0) > 0)
   or (o.status <> 'Cancelled' and isnull(p.paid_amount, 0) = 0)
   or isnull(p.paid_amount, 0) < o.order_value
order by order_id;


-- Q1.10 Employee directory & empty departments
create table departments (
    dept_id int primary key,
    dept_name varchar(30),
    location varchar(30)
);

insert into departments values
(10,'Leadership','Jaipur'),(20,'Engineering','Bengaluru'),
(30,'Analytics','Pune'),(40,'Finance','Mumbai'),(50,'Legal','Delhi');

create table employees (
    emp_id varchar(10) primary key,
    emp_name varchar(50),
    dept_id int,
    manager_id varchar(10),
    salary decimal(10,2),
    hire_date date
);

insert into employees values
('E01','Asha Verma',10,null,150000,'2018-04-01'),
('E02','Ravi Kumar',20,'E01',95000,'2019-06-15'),
('E03','Meena Pillai',20,'E02',72000,'2021-01-10'),
('E04','John Mathew',20,'E02',72000,'2022-03-01'),
('E05','Sara Ali',30,'E01',98000,'2019-09-20'),
('E06','Vivek Rao',30,'E05',64000,'2023-02-14'),
('E07','Pooja Shah',30,'E05',58000,'2024-07-01'),
('E08','Nikhil Jain',20,'E03',55000,'2025-01-06'),
('E09','Tara Menon',40,'E01',88000,'2020-11-11'),
('E10','Imran Qureshi',null,'E01',61000,'2025-08-18');

select 
    e.emp_id,
    e.emp_name,
    coalesce(m.emp_name, 'No Manager') as manager_name,
    coalesce(d.dept_name, 'Not Assigned') as dept_name,
    coalesce(d.location, 'Not Assigned') as location
from employees e
left join employees m on e.manager_id = m.emp_id
left join departments d on e.dept_id = d.dept_id
order by e.emp_id;

select d.dept_id, d.dept_name, d.location
from employees e
right join departments d on e.dept_id = d.dept_id
where e.emp_id is null;


-- Q1.11 Salary benchmark subqueries
select distinct convert(int, salary) as fourth_highest_salary
from employees a
where 3 = (
    select count(distinct b.salary)
    from employees b
    where b.salary > a.salary
);

select 
    e.emp_name,
    e.dept_id,
    convert(int, e.salary) as salary,
    (select convert(decimal(10, 2), round(avg(salary), 2)) from employees where dept_id = e.dept_id) as dept_avg_salary
from employees e
where e.dept_id is not null
  and e.salary > (select avg(salary) from employees where dept_id = e.dept_id)
order by e.dept_id, e.salary desc;

select 
    m.emp_id,
    m.emp_name,
    (select count(*) from employees r where r.manager_id = m.emp_id) as direct_reports
from employees m
where exists (select 1 from employees r where r.manager_id = m.emp_id)
order by m.emp_id;


-- Q1.12 Crm vs billing customer set operations
create table crm_customers (customer_id varchar(10), email varchar(50));
insert into crm_customers values
('C01','rahul.mehta@mail.com'),('C02','priya.nair@mail.com'),
('C02','priya.nair@mail.com'),('C03','arjun.das@mail.com'),
('C04','fatima.s@mail.com');

create table billing_customers (customer_id varchar(10), email varchar(50));
insert into billing_customers values
('C02','priya.nair@mail.com'),('C04','fatima.s@mail.com'),
('C05','karan.m@mail.com'),('C06','sneha.k@mail.com');

select customer_id, email from crm_customers
intersect
select customer_id, email from billing_customers;

select customer_id, email from crm_customers
except
select customer_id, email from billing_customers;

select customer_id, email from billing_customers
except
select customer_id, email from crm_customers;

select 
    (select count(*) from (select customer_id, email from crm_customers union select customer_id, email from billing_customers) x) as union_rows,
    (select count(*) from (select customer_id, email from crm_customers union all select customer_id, email from billing_customers) y) as union_all_rows;
