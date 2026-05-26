create database bai_cuoi_mon;
use bai_cuoi_mon;

create table Shippers(
	shipper_id int primary key auto_increment,
    full_name varchar(255) not null,
    phone_number char(10) unique,
    license_type varchar(2), 
    rating_score decimal(2,1) check(rating_score>=0 and rating_score<=5) default(5)
);

create table Vehicle_Details (
	vehicle_id char(3) primary key,
    shipper_id int,
    license_plate char(10) unique,
    vehicle_type enum('Tải','Xe máy','Container'),
    max_payload int check(max_payload >0),
    foreign key (shipper_id) references Shippers(shipper_id)
);

create table Shipments (
	shipment_id char(4) primary key,
    goods_name varchar(255),
    actual_weight decimal(5,1) check(actual_weight >0),
    goods_value decimal(10,0),
    shipment_status enum('In Transit','Delivered','Returned')
);

create table Delivery_Orders (
	order_id char(4) primary key,
    shipment_id char(4),
    shipper_id int,
    dispatch_time timestamp default(current_timestamp()),
    shipping_fee decimal(10,0),
    order_status enum('Pending','Processing','Finished'),
    foreign key (shipment_id) references Shipments(shipment_id),
    foreign key (shipper_id) references Shippers(shipper_id)
);

-- Câu 1
insert into shippers(full_name,phone_number,license_type,rating_score) values
('Nguyen Van An', '0901234567','C',4.8),
('Tran Thi Binh', '0912345678','A2',5.0),
('Le Hoang Nam', '0983456789','FC',4.2),
('Pham Minh Duc', '0354567890','B2',4.9),
('Hoang Quoc Viet', '0775678901','C',4.7);

insert into vehicle_details values
('101',1,'29C-12345','Tải',3500),
('102',2,'59A-88888','Xe máy',500),
('103',3,'215R-99999','Container',32000),
('104',4,'30F-11122','Tải',1500),
('105',5,'43C-44455','Tải',5000);

insert into shipments values
('5001','Smart TV Samsung 55 inch',25.5,15000000,'In Transit'),
('5002','Laptop Dell XPS',2.5,35000000,'Delivered'),
('5003','May nen khi cong nghiep',450.0,120000000,'In Transit'),
('5004','Thung trai cay nhap khau',15.0,2500000,'Returned'),
('5005','May giat LG Inverted',70.0,9500000,'In Transit'),
('5006','May moc demo',99.0,200000,'Returned');

insert into delivery_orders values 
('9001','5001',1,'2024-05-20 08:00:00',2000000,'Processing'),
('9002','5002',2,'2024-05-20 09:30:00',3500000,'Finished'),
('9003','5003',3,'2024-05-20 10:15:00',2500000,'Processing'),
('9004','5004',4,'2024-05-21 07:00:00',1500000,'Finished'),
('9005','5005',5,'2024-05-21 08:45:00',2500000,'Pending');

-- Câu 2
update delivery_orders
set shipping_fee = shipping_fee + 150000
where shipper_id = 3;

-- Câu 3
delete from shipments
where shipment_status = 'Returned'
and goods_value < 1000000;

-- TRUY VẤN CƠ BẢN
-- Câu 1
select license_plate,vehicle_type,max_payload
from vehicle_details
where max_payload > 5000
or (
	vehicle_type = 'Container'
    and max_payload < 2000
);

-- Câu 2
select full_name,phone_number
from shippers
where rating_score between 4.5 and 5.0
and phone_number like '090%';

-- Câu 3
select d.shipment_id,d.order_id,d.shipper_id,d.dispatch_time,d.shipping_fee,d.order_status, s.goods_value from delivery_orders d
join shipments s
on d.shipment_id = s.shipment_id
group by d.shipment_id, d.order_id
order by s.goods_value desc
limit 2 offset 2;

-- TRUY VẤN NÂNG CAO
-- Câu 1
select sp.shipper_id,sp.full_name,d.order_id,sm.goods_name,d.shipping_fee,d.dispatch_time
from shippers sp
join delivery_orders d
on sp.shipper_id = d.shipper_id
join shipments sm
on sm.shipment_id = d.shipment_id;

-- Câu 2
select s.shipper_id,s.full_name,sum(d.shipping_fee) as total_fee
from shippers s
join delivery_orders d
on s.shipper_id = d.shipper_id
group by d.shipper_id
having sum(d.shipping_fee) > 3000000;

-- Câu 3
select shipper_id,full_name,rating_score
from shippers
where rating_score = (
	select max(rating_score)
    from shippers
);

-- VIEW VÀ INDEX
-- Câu 1
create index idx_shipment_status_value on Shipments(shipment_status,goods_value);

-- Câu 2
create view vw_driver_performance as
select full_name, count(order_id) as total_order, sum(shipping_fee)
from shippers s
join delivery_orders d
on s.shipper_id = d.shipper_id
group by s.shipper_id;

select * from vw_driver_performance;

-- TRIGGER 
delimiter //
create trigger trg_update_driver_rating 
after update on delivery_orders 
for each row
begin
	declare id int;
    set id = shipper_id;
	if order_status = 'Finished'
		then update shippers 
        set rating_score = rating_score + 0.1
        where shipper_id = id;
	end if;
end //
delimiter ;

-- STORED PROCEDURE
delimiter //
create procedure sp_check_payload_status(in p_vehicle_id char(3), out p_message text)
begin
	if
end //



