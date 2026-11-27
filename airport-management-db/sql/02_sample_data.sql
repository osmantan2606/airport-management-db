-- ============================================================================
-- SkyPort Havalimanı ve Uçuş Yönetim Sistemi - Örnek Test Verileri (DML)
-- Çalıştırma Sırası: 2. Adım (01_schema.sql çalıştırıldıktan sonra)
-- ============================================================================

USE skyport_db;

START TRANSACTION;

-- 1. Havayolu Şirketleri (8 Kayıt)
INSERT INTO AIRLINE (airline_name, iata_code, country) VALUES
('Turkish Airlines', 'TK', 'Türkiye'),
('SkyPort Express', 'SP', 'Türkiye'),
('Pegasus Airlines', 'PC', 'Türkiye'),
('Lufthansa', 'LH', 'Germany'),
('British Airways', 'BA', 'United Kingdom'),
('Emirates', 'EK', 'UAE'),
('Qatar Airways', 'QR', 'Qatar'),
('KLM Royal Dutch', 'KL', 'Netherlands');

-- 2. Pilotlar (8 Kayıt — Çok katmanlı özyinelemeli yönetim hiyerarşisi)
INSERT INTO PILOT (first_name, last_name, license_no, flight_hours, supervisor_id) VALUES
('Ahmet', 'Yılmaz', 'TR-ATPL-1001', 15200, NULL),
('Mehmet', 'Öztürk', 'TR-ATPL-1005', 13800, NULL),
('Elif', 'Kaya', 'TR-ATPL-1042', 8400, 1),
('Can', 'Demir', 'TR-ATPL-1089', 5600, 1),
('Zeynep', 'Çelik', 'TR-ATPL-1102', 6100, 1),
('Burak', 'Şahin', 'TR-ATPL-1120', 9100, 2),
('Selin', 'Koç', 'TR-ATPL-1145', 4300, 2),
('Emre', 'Arslan', 'TR-ATPL-1180', 3200, 3);

-- 3. Yolcular (9 Kayıt)
INSERT INTO PASSENGER (first_name, last_name, passport_no, email, phone) VALUES
('Zeynep', 'Arslan', 'U12345678', 'zeynep.arslan@example.com', '+905551112233'),
('Mert', 'Özkan', 'U87654321', 'mert.ozkan@example.com', '+905554445566'),
('Selin', 'Aydın', 'U11223344', 'selin.aydin@example.com', '+905557778899'),
('Kerem', 'Yıldız', 'U22334455', 'kerem.yildiz@example.com', '+905552223344'),
('Deniz', 'Korkmaz', 'U33445566', 'deniz.korkmaz@example.com', '+905553334455'),
('Ece', 'Polat', 'U44556677', 'ece.polat@example.com', '+905556667788'),
('Oğuz', 'Güneş', 'U55667788', 'oguz.gunes@example.com', '+905558889900'),
('İrem', 'Aksoy', 'U66778899', 'irem.aksoy@example.com', '+905559990011'),
('Tolga', 'Kurt', 'U77889900', 'tolga.kurt@example.com', '+905551234567');

-- 4. Uçaklar (8 Kayıt)
INSERT INTO AIRCRAFT (model, registration_no, capacity, manufacture_year, airline_id) VALUES
('Boeing 737-800', 'TC-JFH', 189, 2019, 1),
('Airbus A321neo', 'TC-LSA', 220, 2022, 1),
('Boeing 777-300ER', 'TC-SPX', 349, 2021, 2),
('Airbus A320neo', 'TC-NBE', 186, 2020, 3),
('Airbus A350-900', 'D-AIXA', 293, 2021, 4),
('Boeing 787-9', 'G-ZBKA', 216, 2018, 5),
('Airbus A380-800', 'A6-EEU', 517, 2017, 6),
('Boeing 787-10', 'PH-BKA', 344, 2020, 8);

-- 5. Uçuş Seferleri (8 Kayıt)
INSERT INTO FLIGHT (flight_number, origin_airport, destination_airport, departure_time, arrival_time, flight_status, aircraft_id, pilot_id) VALUES
('TK2150', 'IST', 'ESB', '2026-12-01 08:30:00', '2026-12-01 09:40:00', 'Scheduled', 1, 1),
('TK1985', 'IST', 'LHR', '2026-12-01 13:15:00', '2026-12-01 16:30:00', 'Scheduled', 2, 3),
('SP402', 'AYT', 'ADB', '2026-12-02 18:00:00', '2026-12-02 19:05:00', 'Scheduled', 3, 4),
('PC2010', 'SAW', 'AYT', '2026-12-02 10:00:00', '2026-12-02 11:15:00', 'Boarding', 4, 5),
('LH1305', 'IST', 'FRA', '2026-12-03 14:20:00', '2026-12-03 16:45:00', 'Scheduled', 5, 2),
('BA675', 'IST', 'LHR', '2026-12-03 17:10:00', '2026-12-03 20:20:00', 'Scheduled', 6, 6),
('EK122', 'IST', 'DXB', '2026-12-04 20:05:00', '2026-12-05 01:30:00', 'Scheduled', 7, 1),
('KL1614', 'IST', 'AMS', '2026-12-04 11:45:00', '2026-12-04 14:30:00', 'Delayed', 8, 7);

-- 6. Biletler (10 Kayıt)
INSERT INTO TICKET (seat_number, ticket_class, price, flight_id, passenger_id) VALUES
('14A', 'Economy', 2450.00, 1, 1),
('14B', 'Economy', 2450.00, 1, 2),
('02A', 'Business', 5200.00, 1, 4),
('02C', 'Business', 8900.00, 2, 2),
('18D', 'Economy', 4600.00, 2, 5),
('19F', 'Economy', 1850.00, 3, 3),
('07A', 'Economy', 1950.00, 4, 6),
('01K', 'First', 19500.00, 7, 7),
('12C', 'Business', 11200.00, 5, 8),
('22B', 'Economy', 5100.00, 8, 9);

COMMIT;