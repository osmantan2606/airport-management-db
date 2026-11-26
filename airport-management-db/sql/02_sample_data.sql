-- ============================================================================
-- SkyPort Havalimanı ve Uçuş Yönetim Sistemi - Örnek Test Verileri (DML)
-- ============================================================================

USE skyport_db;

-- 1. Havayolu Şirketleri
INSERT INTO AIRLINE (airline_name, iata_code, country) VALUES
('Turkish Airlines', 'TK', 'Türkiye'),
('SkyPort Express', 'SP', 'Türkiye'),
('Lufthansa', 'LH', 'Germany');

-- 2. Pilotlar (Özyinelemeli hiyerarşi: 1 numaralı pilot baş kaptan)
INSERT INTO PILOT (first_name, last_name, license_no, flight_hours, supervisor_id) VALUES
('Ahmet', 'Yılmaz', 'TR-ATPL-1001', 14500, NULL),
('Elif', 'Kaya', 'TR-ATPL-1042', 8200, 1),
('Can', 'Demir', 'TR-ATPL-1089', 5400, 1);

-- 3. Yolcular
INSERT INTO PASSENGER (first_name, last_name, passport_no, email, phone) VALUES
('Zeynep', 'Arslan', 'U12345678', 'zeynep.arslan@example.com', '+905551112233'),
('Mert', 'Özkan', 'U87654321', 'mert.ozkan@example.com', '+905554445566'),
('Selin', 'Aydın', 'U11223344', 'selin.aydin@example.com', '+905557778899');

-- 4. Uçaklar
INSERT INTO AIRCRAFT (model, registration_no, capacity, manufacture_year, airline_id) VALUES
('Boeing 737-800', 'TC-JFH', 189, 2019, 1),
('Airbus A321neo', 'TC-LSA', 220, 2022, 1),
('Boeing 777-300ER', 'TC-SPX', 349, 2021, 2);

-- 5. Uçuş Seferleri
INSERT INTO FLIGHT (flight_number, origin_airport, destination_airport, departure_time, arrival_time, flight_status, aircraft_id, pilot_id) VALUES
('TK2150', 'IST', 'ESB', '2026-12-01 08:30:00', '2026-12-01 09:40:00', 'Scheduled', 1, 1),
('TK1985', 'IST', 'LHR', '2026-12-01 13:15:00', '2026-12-01 16:30:00', 'Scheduled', 2, 2),
('SP402', 'AYT', 'ADB', '2026-12-02 18:00:00', '2026-12-02 19:05:00', 'Scheduled', 3, 3);

-- 6. Biletler
INSERT INTO TICKET (seat_number, ticket_class, price, flight_id, passenger_id) VALUES
('14A', 'Economy', 2450.00, 1, 1),
('02C', 'Business', 7800.00, 2, 2),
('19F', 'Economy', 1850.00, 3, 3),
('14B', 'Economy', 2450.00, 1, 2);
