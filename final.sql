create database insurance_management;
use insurance_management;

create table customers (
    customer_id varchar(10) primary key,
    full_name varchar(100) not null,
    phone_number varchar(15) unique not null,
    email varchar(100),
    join_date date default (current_date)
);

create table insurance_packages (
    package_id varchar(10) primary key,
    package_name varchar(100) not null,
    max_limit decimal(18,0) check (max_limit > 0),
    base_premium decimal(18,0) not null
);

create table policies (
    policy_id varchar(10) primary key,
    customer_id varchar(10),
    package_id varchar(10),
    start_date date,
    end_date date,
    status varchar(20) check (status in ('active','expired','cancelled')),
    foreign key (customer_id) references customers(customer_id),
    foreign key (package_id) references insurance_packages(package_id)
);

create table claims (
    claim_id varchar(10) primary key,
    policy_id varchar(10),
    claim_date date,
    claim_amount decimal(18,0) check (claim_amount > 0),
    status varchar(20) check (status in ('pending','approved','rejected')),
    foreign key (policy_id) references policies(policy_id)
);

create table claim_processing_log (
    log_id varchar(10) primary key,
    claim_id varchar(10),
    action_detail varchar(255),
    recorded_at datetime default current_timestamp,
    processor varchar(50),
    foreign key (claim_id) references claims(claim_id)
);

insert into customers values
('c001','nguyen hoang long','0901112223','long.nh@gmail.com','2024-01-15'),
('c002','tran thi kim anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('c003','le hoang nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('c004','pham minh duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('c005','hoang thu thao','0779998881','thao.ht@gmail.com','2026-01-01');

insert into insurance_packages values
('pkg01','bao hiem suc khoe gold',500000000,5000000),
('pkg02','bao hiem o to liberty',1000000000,15000000),
('pkg03','bao hiem nhan tho an binh',2000000000,25000000),
('pkg04','bao hiem du lich quoc te',100000000,1000000),
('pkg05','bao hiem tai nan 24/7',200000000,2500000);

insert into policies values
('pol101','c001','pkg01','2024-01-15','2025-01-15','expired'),
('pol102','c002','pkg02','2024-03-10','2026-03-10','active'),
('pol103','c003','pkg03','2025-05-20','2035-05-20','active'),
('pol104','c004','pkg04','2025-08-12','2025-09-12','expired'),
('pol105','c005','pkg01','2026-01-01','2027-01-01','active');

insert into claims values
('clm901','pol102','2024-06-15',12000000,'approved'),
('clm902','pol103','2025-10-20',50000000,'pending'),
('clm903','pol101','2024-11-05',5500000,'approved'),
('clm904','pol105','2026-01-15',2000000,'rejected'),
('clm905','pol102','2025-02-10',120000000,'approved');

insert into claim_processing_log values
('l001','clm901','da nhan ho so hien truong','2024-06-15 09:00','admin_01'),
('l002','clm901','chap nhan boi thuong xe tai nan','2024-06-20 14:30','admin_01'),
('l003','clm902','dang tham dinh ho so benh an','2025-10-21 10:00','admin_02'),
('l004','clm904','tu choi do loi co y cua khach hang','2026-01-16 16:00','admin_03'),
('l005','clm905','da thanh toan qua chuyen khoan','2025-02-15 08:30','accountant_01');

update insurance_packages
set base_premium = base_premium * 1.15
where max_limit > 500000000;

delete from claim_processing_log
where recorded_at < '2025-06-20';

select * from policies
where status = 'active'
and year(end_date) = 2026;

select full_name,email from customers
where full_name like '%hoang%'
and year(join_date) >= 2025;

select * from claims
order by claim_amount desc
limit 3 offset 1;

select c.full_name,i.package_name,p.start_date,cl.claim_amount
from customers c
join policies p on c.customer_id = p.customer_id
join insurance_packages i on p.package_id = i.package_id
left join claims cl on p.policy_id = cl.policy_id;

select c.full_name,sum(cl.claim_amount) as total_paid
from customers c
join policies p on c.customer_id = p.customer_id
join claims cl on p.policy_id = cl.policy_id
where cl.status = 'approved'
group by c.full_name
having sum(cl.claim_amount) > 50000000;

select i.package_name,count(distinct p.customer_id) as total_customers
from insurance_packages i
join policies p on i.package_id = p.package_id
group by i.package_name
order by total_customers desc
limit 1;

create index idx_policy_status_date
on policies(status,start_date);

create view vw_customer_summary as
select c.full_name,
count(p.policy_id) as total_policies,
sum(i.base_premium) as total_premium
from customers c
left join policies p on c.customer_id = p.customer_id
left join insurance_packages i on p.package_id = i.package_id
group by c.full_name;

