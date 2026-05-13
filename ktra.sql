create database CAR_RENTAL_MANAGEMENT;
use CAR_RENTAL_MANAGEMENT;

create table Vehicles (
	vehicle_id varchar(5) primary key,
    vehicle_name varchar(100) not null,
    vehicle_type varchar(10) not null,
    daily_rate int check (daily_rate > 0),
    status varchar(15)
);

create table Clients (
	client_id varchar(5) primary key,
    full_name varchar(255) not null,
    citizen_id varchar(50) unique,
    phone_number varchar(10) not null,
    register_date date default current_timestamp
);

create table Rentals (
	rental_id varchar(5) primary key,
    client_id varchar(5) not null,
    vehicle_id varchar(5) not null,
    start_date date,
    expected_return_date date,
    total_amount int check (total_amount > 0),
    status varchar(15),
    foreign key (client_id) references Clients (client_id),
	foreign key (vehicle_id) references Vehicles (vehicle_id)
);

create table Payments (
	payment_id varchar(5) primary key,
    rental_id varchar(5) not null,
    payment_date datetime,
    amount int check (amount > 0),
    method varchar(15)
);

create table Maintenance_Logs (
	log_id int primary key auto_increment,
    vehicle_id varchar(5),
    description varchar(255),
    maintenance_date datetime,
    cost int default 0 check (cost >= 0)
);

insert into Vehicles (vehicle_id, vehicle_name, vehicle_type, daily_rate, status)
values
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Túcon', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

insert into Clients (client_id, full_name, citizen_id, phone_number, register_date)
values
('C001', 'Nguyen Van An', '001199900001', 0901112223, '2024-01-15'),
('C002', 'Tran Thi Bich', '001199900002', 0988877766, '2024-06-20'),
('C003', 'Le Hoang Nam', '001199900003', 0903334445, '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199900004', 0355556667, '2023-12-05'),
('C005', 'Pham Thu Ha', '001199900005', 0779998881, '2026-01-01');

insert into Rentals (rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status)
values
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

insert into Payments (payment_id, rental_id, payment_date, amount, method)
values
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Cash'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

insert into Maintenance_Logs (vehicle_id, description, maintenance_date, cost)
values
('V004', 'Bao duong dong co', '2025-12-01', 1500000),
('V001', 'Thay dau may', '2023-11-15', 300000),
('V003', 'Kiem tra phanh', '2024-05-20', 700000),
('V005', 'Ve sinh noi that', '2023-10-10', 200000),
('V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- tăng giá thuê 10% cho xe SUV
update Vehicles 
set daily_rate = daily_rate * 1.1
where vehicle_type = 'SUV';

-- Xoá nhật ký có chi phí nhỏ hơn 500000 và trước năm 2024
delete from Maintenance_Logs
where cost < 500000 and maintenance_date < '2024-01-01';

-- Phần 2
-- Câu 1: Liệt kê danh sách các đơn thuê có ngày thuê trong quý 1 năm 2025
select * from Rentals
where start_date > '2025-01-01' and  start_date < '2025-03-31';

-- Câu 2: Lấy thông tin khách
select full_name, phone_number from Clients
where full_name like 'Nguyen %' and register_date < '2025-01-01';

-- Câu 3: Sắp xếp danh sách hóa đơn Payments theo số tiền giảm dần, 
-- bỏ qua 2 bản ghi đầu tiên và lấy 4 bản ghi tiếp theo
select * from Payments 
order by amount desc
limit 4 offset 2;

-- Phần 3
-- Câu 1: Sử dụng LEFT JOIN hiển thị danh sách tất cả các xe và thông tin đơn thuê 
select v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
from Vehicles v
left join Rentals r on v.vehicle_id = r.vehicle_id;

-- Câu 2: Thống kê tổng số tiền đã thanh toán cho từng khách hàng
select c.full_name, c.phone_number, p.amount
from Clients c
join Rentals r on c.client_id = r.client_id
join Payments p on r.rental_id = p.rental_id
where p.amount > 20000000 ;

-- Câu 3: Tìm loại xe được khách hàng thuê nhiều nhất.
select v.vehicle_type, count(r.rental_id) 'tong luot thue'
from Vehicles v
join Rentals r on v.vehicle_id = r.vehicle_id
group by v.vehicle_type;

-- Phần 4
-- Câu 1: Tạo Composite Index tên idx_rental_dates trên bảng Rentals
create index idx_rental_dates on Rentals  (start_date, expected_return_date);

-- Câu 2: Tạo View tên vw_vehicle_status_summary 
create view vw_vehicle_status_summary as (
	select v.vehicle_name, v.vehicle_type, 
    count(r.rental_id) 'tong luot thue', sum(p.amount) 'Tong doanh thu'
    from Vehicles v
    left join Rentals r on v.vehicle_id = r.vehicle_id
    left join Payments p on r.rental_id = p.rental_id
    group by v.vehicle_name, v.vehicle_type
);

select * from vw_vehicle_status_summary;

-- Phần 5
-- Câu 1: Viết Trigger trg_after_payment_insert
delimiter //

create trigger trg_after_payment_insert
after insert on Payments
for each row
begin
	update Rentals
    set status = 'Completed'
    where rental_id = new.rental_id;
    
    update Vehicles v
    join Rentals r on r.vehicle_id = v.vehicle_id
    set status = 'Available'
    where rental_id = new.rental_id;
    
end //

delimiter ;

-- Câu 2: Viết Trigger trg_prevent_delete_active_client.
-- Ngăn chặn việc xóa khách hàng nếu khách hàng đó đang có đơn thuê chưa hoàn tất
delimiter //

create trigger trg_prevent_delete_active_client
before delete on Rentals
for each row
begin
	if old.status = 'Active' then
		signal sqlstate '45000'
		set message_text = 'Lỗi khách hàng có đơn thuê chư hoàn tất';
    end if;

end //

delimiter ;

delete from Rentals 
where rental_id = 'R001';

-- Phần 6
-- Câu 1: Viết Procedure sp_get_vehicle_availability.h
delimiter //

create procedure sp_get_vehicle_availability (in p_vehicle_id varchar(10), out p_message varchar(10))
begin
	

end //

delimiter ;