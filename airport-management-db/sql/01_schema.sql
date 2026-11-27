-- ============================================================================
-- SkyPort Havalimanı ve Uçuş Yönetim Sistemi - Optimize Edilmiş Veritabanı Şeması (DDL)
-- Çalıştırma Sırası: 1. Adım
-- ============================================================================

CREATE DATABASE IF NOT EXISTS skyport_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE skyport_db;

-- 1. Parent Table: AIRLINE
CREATE TABLE IF NOT EXISTS AIRLINE (
    airline_id INT AUTO_INCREMENT PRIMARY KEY,
    airline_name VARCHAR(100) NOT NULL,
    iata_code CHAR(2) NOT NULL UNIQUE,
    country VARCHAR(60) NOT NULL
);

-- 2. Parent Table: PILOT (Self-referencing / Recursive FK: supervisor_id)
CREATE TABLE IF NOT EXISTS PILOT (
    pilot_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    license_no VARCHAR(30) NOT NULL UNIQUE,
    flight_hours INT NOT NULL DEFAULT 0,
    supervisor_id INT NULL,
    INDEX idx_pilot_flight_hours (flight_hours),
    CONSTRAINT chk_pilot_hours CHECK (flight_hours >= 0),
    CONSTRAINT fk_pilot_supervisor
        FOREIGN KEY (supervisor_id) REFERENCES PILOT(pilot_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- 3. Parent Table: PASSENGER
CREATE TABLE IF NOT EXISTS PASSENGER (
    passenger_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    passport_no VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(25) NOT NULL
);

-- 4. Child Table: AIRCRAFT
CREATE TABLE IF NOT EXISTS AIRCRAFT (
    aircraft_id INT AUTO_INCREMENT PRIMARY KEY,
    model VARCHAR(60) NOT NULL,
    registration_no VARCHAR(20) NOT NULL UNIQUE,
    capacity INT NOT NULL,
    manufacture_year YEAR NOT NULL,
    airline_id INT NOT NULL,
    CONSTRAINT chk_aircraft_capacity CHECK (capacity > 0),
    CONSTRAINT fk_aircraft_airline
        FOREIGN KEY (airline_id) REFERENCES AIRLINE(airline_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 5. Child Table: FLIGHT
CREATE TABLE IF NOT EXISTS FLIGHT (
    flight_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_number VARCHAR(15) NOT NULL,
    origin_airport CHAR(3) NOT NULL,
    destination_airport CHAR(3) NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    flight_status VARCHAR(25) NOT NULL DEFAULT 'Scheduled',
    aircraft_id INT NOT NULL,
    pilot_id INT NOT NULL,
    INDEX idx_flight_route_dep (origin_airport, destination_airport, departure_time),
    INDEX idx_flight_status_dep (flight_status, departure_time),
    CONSTRAINT chk_flight_times CHECK (arrival_time > departure_time),
    CONSTRAINT chk_flight_airports CHECK (origin_airport <> destination_airport),
    CONSTRAINT fk_flight_aircraft
        FOREIGN KEY (aircraft_id) REFERENCES AIRCRAFT(aircraft_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_flight_pilot
        FOREIGN KEY (pilot_id) REFERENCES PILOT(pilot_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 6. Intermediate Table: TICKET (uq_flight_seat leftmost prefix covers fk_ticket_flight)
CREATE TABLE IF NOT EXISTS TICKET (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    seat_number VARCHAR(5) NOT NULL,
    ticket_class VARCHAR(20) NOT NULL DEFAULT 'Economy',
    price DECIMAL(10, 2) NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    flight_id INT NOT NULL,
    passenger_id INT NOT NULL,
    CONSTRAINT uq_flight_seat UNIQUE (flight_id, seat_number),
    CONSTRAINT chk_ticket_price CHECK (price >= 0),
    CONSTRAINT fk_ticket_flight
        FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_passenger
        FOREIGN KEY (passenger_id) REFERENCES PASSENGER(passenger_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);