-- ============================================================================
-- SkyPort Havalimanı ve Uçuş Yönetim Sistemi - Analiz ve Raporlama Sorguları
-- Çalıştırma Sırası: 3. Adım (02_sample_data.sql çalıştırıldıktan sonra)
-- Not: Sorgu 6 (WITH RECURSIVE) MySQL 8.0 ve üzeri gerektirir.
-- ============================================================================

USE skyport_db;

-- 1. Çoklu JOIN: Yolcu, Bilet, Uçuş, Uçak ve Havayolu bilgilerinin tam listesi
SELECT
    t.ticket_id,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    al.airline_name,
    f.flight_number,
    CONCAT(f.origin_airport, ' -> ', f.destination_airport) AS route,
    a.model AS aircraft_model,
    t.seat_number,
    t.ticket_class,
    t.price
FROM TICKET t
INNER JOIN PASSENGER p ON t.passenger_id = p.passenger_id
INNER JOIN FLIGHT f ON t.flight_id = f.flight_id
INNER JOIN AIRCRAFT a ON f.aircraft_id = a.aircraft_id
INNER JOIN AIRLINE al ON a.airline_id = al.airline_id
ORDER BY t.ticket_id;

-- 2. GROUP BY & LEFT JOIN: Uçuş başına satılan bilet sayısı ve toplam gelir
-- (PK f.flight_id üzerinden gruplanarak ONLY_FULL_GROUP_BY altında verimli çalışır)
SELECT
    f.flight_number,
    f.origin_airport,
    f.destination_airport,
    f.flight_status,
    COUNT(t.ticket_id) AS sold_tickets,
    COALESCE(SUM(t.price), 0.00) AS total_revenue
FROM FLIGHT f
LEFT JOIN TICKET t ON f.flight_id = t.flight_id
GROUP BY f.flight_id
ORDER BY total_revenue DESC;

-- 3. GROUP BY & HAVING: Birden fazla bilet satın alan sadık yolcular
SELECT
    p.passenger_id,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    p.email,
    COUNT(t.ticket_id) AS ticket_count,
    SUM(t.price) AS total_spent
FROM PASSENGER p
INNER JOIN TICKET t ON p.passenger_id = t.passenger_id
GROUP BY p.passenger_id
HAVING COUNT(t.ticket_id) > 1;

-- 4. Alt Sorgu (Subquery): Filodaki en yüksek uçuş saatine sahip kaptan pilot
-- (idx_pilot_flight_hours indeksi sayesinde hızlı MAX çözümü)
SELECT
    pilot_id,
    CONCAT(first_name, ' ', last_name) AS pilot_name,
    license_no,
    flight_hours
FROM PILOT
WHERE flight_hours = (
    SELECT MAX(flight_hours)
    FROM PILOT
);

-- 5. Özyinelemeli İlişki (Self-Join): Pilotlar ve bağlı oldukları baş kaptan pilotlar
SELECT
    p.pilot_id,
    CONCAT(p.first_name, ' ', p.last_name) AS pilot_name,
    p.flight_hours,
    COALESCE(CONCAT(s.first_name, ' ', s.last_name), 'Baş Kaptan (Üst Yönetici Yok)') AS supervisor_name
FROM PILOT p
LEFT JOIN PILOT s ON p.supervisor_id = s.pilot_id
ORDER BY p.supervisor_id ASC, p.pilot_id ASC;

-- 6. Recursive CTE (WITH RECURSIVE — MySQL 8.0+): Derinlik korumalı pilot yönetim hiyerarşisi
WITH RECURSIVE PilotHierarchy AS (
    SELECT
        pilot_id,
        CONCAT(first_name, ' ', last_name) AS pilot_name,
        supervisor_id,
        1 AS hierarchy_level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(1000)) AS command_chain
    FROM PILOT
    WHERE supervisor_id IS NULL

    UNION ALL

    SELECT
        p.pilot_id,
        CONCAT(p.first_name, ' ', p.last_name),
        p.supervisor_id,
        ph.hierarchy_level + 1,
        CONCAT(ph.command_chain, ' -> ', p.first_name, ' ', p.last_name)
    FROM PILOT p
    INNER JOIN PilotHierarchy ph ON p.supervisor_id = ph.pilot_id
    WHERE ph.hierarchy_level < 15
)
SELECT
    pilot_id,
    pilot_name,
    hierarchy_level,
    command_chain
FROM PilotHierarchy
ORDER BY hierarchy_level, pilot_id;