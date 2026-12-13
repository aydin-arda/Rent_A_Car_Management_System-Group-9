CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS app_users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(10) NOT NULL CHECK (role IN ('ADMIN','CUSTOMER')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS branches (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    address VARCHAR(200) NOT NULL,
    phone VARCHAR(25) NOT NULL UNIQUE
);
 
CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE REFERENCES app_users(user_id) ON DELETE SET NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(25) NOT NULL UNIQUE,
    driver_license_no VARCHAR(40) NOT NULL UNIQUE,
    license_expiry DATE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vehicles (
    vehicle_id SERIAL PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    plate_no VARCHAR(15) NOT NULL UNIQUE,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(60) NOT NULL,
    model_year INTEGER NOT NULL CHECK (model_year BETWEEN 1990 AND 2035),
    category VARCHAR(30) NOT NULL,
    transmission VARCHAR(15) NOT NULL CHECK (transmission IN ('MANUAL','AUTOMATIC')),
    daily_rate NUMERIC(10,2) NOT NULL CHECK (daily_rate > 0),
    status VARCHAR(15) NOT NULL DEFAULT 'AVAILABLE'
        CHECK (status IN ('AVAILABLE','RENTED','MAINTENANCE','INACTIVE'))
);

CREATE TABLE IF NOT EXISTS bookings (
    booking_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE RESTRICT,
    pickup_branch_id INTEGER NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    return_branch_id INTEGER NOT NULL REFERENCES branches(branch_id) ON DELETE RESTRICT,
    pickup_date DATE NOT NULL,
    return_date DATE NOT NULL,
    booking_status VARCHAR(15) NOT NULL DEFAULT 'PENDING'
        CHECK (booking_status IN ('PENDING','CONFIRMED','COMPLETED','CANCELLED')),
    total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (return_date > pickup_date)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL UNIQUE REFERENCES bookings(booking_id) ON DELETE CASCADE,
    payment_date DATE NOT NULL,
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(20) NOT NULL CHECK (payment_method IN ('CARD','CASH','BANK_TRANSFER')),
    payment_status VARCHAR(15) NOT NULL CHECK (payment_status IN ('PAID','PENDING','REFUNDED'))
);

CREATE TABLE IF NOT EXISTS maintenance_records (
    maintenance_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    service_date DATE NOT NULL,
    description VARCHAR(250) NOT NULL,
    cost NUMERIC(10,2) NOT NULL CHECK (cost >= 0),
    next_service_date DATE
);


INSERT INTO branches(branch_name, city, address, phone) VALUES
('Kizilay Branch','Ankara','Ataturk Bulvari No: 45, Cankaya','0312-400-1001'),
('Cankaya Branch','Ankara','Bestekar Sokak No: 18, Cankaya','0312-400-1002'),
('Eskisehir Road Branch','Ankara','Eskisehir Yolu No: 120, Cankaya','0312-400-1003')
ON CONFLICT DO NOTHING;

INSERT INTO vehicles(branch_id,plate_no,brand,model,model_year,category,transmission,daily_rate,status) VALUES
(1,'06 ABC 101','Toyota','Corolla',2023,'SEDAN','AUTOMATIC',1800,'AVAILABLE'),
(1,'06 DEF 202','Renault','Clio',2022,'ECONOMY','MANUAL',1200,'AVAILABLE'),
(2,'06 GHI 303','Hyundai','Tucson',2024,'SUV','AUTOMATIC',2600,'AVAILABLE'),
(2,'06 JKL 404','Fiat','Egea',2021,'SEDAN','MANUAL',1350,'MAINTENANCE'),
(3,'06 MNO 505','Volkswagen','Golf',2023,'HATCHBACK','AUTOMATIC',2100,'AVAILABLE'),
(3,'06 PRS 606','Peugeot','2008',2024,'SUV','AUTOMATIC',2450,'RENTED')
ON CONFLICT DO NOTHING;

INSERT INTO customers(first_name,last_name,email,phone,driver_license_no,license_expiry) VALUES
('Aylin','Demir','aylin.demir@example.com','0532-111-2201','TR-ANK-10001','2029-05-31'),
('Mert','Kaya','mert.kaya@example.com','0533-222-3302','TR-ANK-10002','2028-08-15'),
('Deniz','Yilmaz','deniz.yilmaz@example.com','0534-333-4403','TR-ANK-10003','2030-01-20')
ON CONFLICT DO NOTHING;

INSERT INTO bookings(customer_id,vehicle_id,pickup_branch_id,return_branch_id,pickup_date,return_date,booking_status,total_amount) VALUES
(1,1,1,1,'2026-12-01','2026-12-04','CONFIRMED',5400),
(2,3,2,2,'2026-12-05','2026-12-07','PENDING',5200),
(3,5,3,1,'2026-11-10','2026-11-13','COMPLETED',6300)
ON CONFLICT DO NOTHING;

INSERT INTO payments(booking_id,payment_date,amount,payment_method,payment_status) VALUES
(1,'2026-11-20',5400,'CARD','PAID'),
(2,'2026-11-20',5200,'BANK_TRANSFER','PENDING'),
(3,'2026-11-10',6300,'CARD','PAID')
ON CONFLICT DO NOTHING;

INSERT INTO maintenance_records(vehicle_id,service_date,description,cost,next_service_date) VALUES
(4,'2026-10-15','Periodic oil and filter change',4200,'2027-04-15'),
(1,'2026-08-01','Brake inspection and replacement',6800,'2027-02-01'),
(5,'2026-09-12','Tire replacement',9500,'2027-03-12')
ON CONFLICT DO NOTHING;
