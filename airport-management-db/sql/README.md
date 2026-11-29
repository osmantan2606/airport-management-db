# ✈️ SkyPort Havalimanı ve Uçuş Yönetim Sistemi (Veritabanı Tasarımı)

Bu proje, bir havalimanı ve havayolu operasyon merkezinin uçuş, uçak filosu, personel, yolcu ve biletleme süreçlerini yönetmek amacıyla sıfırdan tasarlanmış ilişkisel veritabanı (RDBMS) projesidir.

---

## 1. Kısım: Gereksinim Analizi (Requirements Analysis)

### 1.1. Müşteri Görüşme Notları ve Sistem Amacı
**Müşteri:** SkyPort Havacılık ve Terminal İşletmeleri A.Ş.  
**Görüşme Özeti:** Müşteri; terminaldeki havayolu şirketlerini, bu şirketlere ait uçakları, uçuş seferlerini, görevli pilot hiyerarşisini, yolcu kayıtlarını ve bilet satışlarını tek bir merkezi veritabanında tutmak istemektedir. Sistemde veri tekrarının önlenmesi, bir yolcunun farklı veya aynı uçuşlarda birden fazla bilet alabilmesi, bir uçağın birden fazla sefer yapabilmesi ve baş/kaptan pilotların yardımcı pilotları denetleyebilmesi (yönetim hiyerarşisi) talep edilmektedir.

### 1.2. Sistemdeki Temel Varlıklar (Entities) ve Nitelikler (Attributes)
1. **AIRLINE (Havayolu Şirketi):** `airline_id` (PK), `airline_name`, `iata_code`, `country`
2. **AIRCRAFT (Uçak):** `aircraft_id` (PK), `model`, `registration_no`, `capacity`, `manufacture_year`
3. **PILOT (Pilot):** `pilot_id` (PK), `first_name`, `last_name`, `license_no`, `flight_hours`
4. **FLIGHT (Uçuş Seferi):** `flight_id` (PK), `flight_number`, `origin_airport`, `destination_airport`, `departure_time`, `arrival_time`, `flight_status`
5. **PASSENGER (Yolcu):** `passenger_id` (PK), `first_name`, `last_name`, `passport_no`, `email`, `phone`
6. **TICKET (Bilet - Ara Varlık):** `ticket_id` (PK), `seat_number`, `ticket_class`, `price`, `booking_date`

### 1.3. İş Kuralları (Business Rules)
* **Havayolu – Uçak İlişkisi (1:N):** Bir havayolu şirketi sıfır veya birden fazla uçağa sahip olabilir (*may own zero or many*). Her uçak mutlaka yalnızca bir havayolu şirketine ait olmalıdır (*must belong to one and only one*).
* **Pilot – Pilot İlişkisi (Özyinelemeli / Recursive 1:N):** Bir baş/kaptan pilot sıfır veya birden fazla yardımcı pilotu yönetebilir (*may supervise zero or many*). Her pilot en fazla bir baş pilota bağlı olabilir (*may be supervised by zero or one* — en üst kaptan pilotun yöneticisi yoktur).
* **Uçak – Uçuş İlişkisi (1:N):** Bir uçak sıfır veya birden fazla uçuş seferine atanabilir (*may be assigned to zero or many*). Her uçuş seferi mutlaka yalnızca bir uçak ile gerçekleştirilmelidir (*must be operated by one and only one*).
* **Pilot – Uçuş İlişkisi (1:N):** Bir pilot sıfır veya birden fazla uçuşta sorumlu kaptan olarak görev alabilir (*may command zero or many*). Her uçuşun mutlaka yalnızca bir sorumlu kaptan pilotu olmalıdır (*must be commanded by one and only one*).
* **Yolcu – Bilet – Uçuş İlişkisi (M:N Çözümü):** Bir yolcu sıfır veya birden fazla bilet satın alabilir (*may purchase zero or many*). Bir uçuşta sıfır veya birden fazla bilet satılabilir (*may have zero or many*). Her bilet mutlaka yalnızca bir yolcuya ve yalnızca bir uçuşa ait olmalıdır (*must belong to one and only one*).

### 1.4. Kullanım Senaryosu (Use Case)
Operasyon birimi sisteme yeni bir **Havayolu Şirketi** (*Turkish Airlines*) ve bu şirkete bağlı bir **Uçak** (*Boeing 737-800*) kaydeder. Filodaki kıdemli bir **Pilot**, yardımcı pilotların yöneticisi olarak tanımlanır ve sabah yapılacak İstanbul–Ankara **Uçuş Seferine** sorumlu kaptan olarak atanır. Ardından bir **Yolcu** sisteme kayıt olur ve ilgili uçuş için *14A* koltuğuna bir **Bilet** satın alır.

---

## 2. Kısım: ER-Diyagramı (Entity-Relationship Diagram)

Veritabanı kavramsal modeli **Crow's Foot** notasyonu kullanılarak tasarlanmıştır. Primary Key alanları `*` ile işaretlenmiş, zorunluluk (*optionality*) ve çokluk (*cardinality*) kuralları ilişki uçlarında belirtilmiştir.

![SkyPort ER Diagram](diagrams/er_diagram.png)

---

## 3. Kısım: Normalizasyon Süreci (UNF → 1NF → 2NF → 3NF)

Veri tekrarını (*data redundancy*) ve ekleme/güncelleme/silme anomalilerini (*insert, update, delete anomalies*) önlemek amacıyla sistem tek bir normalleştirilmemiş tablodan başlanarak adım adım **3. Normal Forma (3NF)** dönüştürülmüştür.

### 3.1. Normalleştirilmemiş Form (UNF — Unnormalized Form)
Sistem başlangıçta tüm operasyonel kayıtların tek bir düz tabloda (`SKYPORT_UNF`) tutulduğu varsayımıyla ele alınmıştır:

> **SKYPORT_UNF** (`passenger_full_name`, `passport_no`, `email`, `phone`, `seat_numbers`, `ticket_class`, `price`, `booking_date`, `flight_number`, `origin_airport`, `destination_airport`, `departure_time`, `arrival_time`, `flight_status`, `aircraft_model`, `registration_no`, `capacity`, `manufacture_year`, `airline_name`, `iata_code`, `country`, `pilot_full_name`, `license_no`, `flight_hours`, `supervisor_name`)

**UNF Problemleri:**
* `passenger_full_name` ve `pilot_full_name` alanları bileşik (*composite*) değerler içermektedir.
* Bir yolcunun aynı rezervasyonda aldığı birden fazla koltuk (`seat_numbers`: *"14A, 14B"*) tek hücrede tekrarlayan grup oluşturmaktadır.
* Aynı uçuştaki tüm yolcular için havayolu, uçak ve pilot bilgileri satır bazında tekrarlanmaktadır.

### 3.2. Birinci Normal Form (1NF)
**Uygulanan İşlem:**
1. Tekrarlayan gruplar kaldırılmış, her satırda yalnızca tek bir koltuk/bilet kaydı (`seat_number`) tutulacak şekilde atomiklik sağlanmıştır.
2. Bileşik isim alanları bölünerek atomik hale getirilmiştir (`first_name`, `last_name`).
3. İlk aşamada satırları benzersiz tanımlamak üzere `(flight_id, passenger_id, seat_number)` doğal bileşik anahtarı (*composite key*) belirlenmiştir.

### 3.3. İkinci Normal Form (2NF)
**Uygulanan İşlem (Kısmi Bağımlılıkların Kaldırılması):**
* İlk tasarımdaki `(flight_id, passenger_id, seat_number)` bileşik anahtarı üzerinden bakıldığında; `first_name`, `passport_no`, `email` ve `phone` nitelikleri yalnızca `passenger_id`'ye, `flight_number`, `departure_time` ve `origin_airport` nitelikleri ise yalnızca `flight_id`'ye kısmi bağımlı (*partial dependency*) kalmaktadır.
* Bu kısmi bağımlılıkları ortadan kaldırmak için **PASSENGER**, **FLIGHT** ve **TICKET** bağımsız tablolar olarak ayrılmıştır. Bileşik anahtar yerine her tabloya tek sütunlu vekil anahtar (*surrogate key*: `passenger_id`, `flight_id`, `ticket_id`) atanmış, aynı uçuşta aynı koltuğun iki kez satılmaması için `TICKET` üzerinde `UNIQUE (flight_id, seat_number)` kısıtı tanımlanmıştır.

### 3.4. Üçüncü Normal Form (3NF)
**Uygulanan İşlem (Geçişli Bağımlılıkların Kaldırılması):**
* **FLIGHT** tablosu içinde `aircraft_id` üzerinden gelen `model`, `registration_no`, `capacity` bilgileri ile `pilot_id` üzerinden gelen `first_name`, `license_no` bilgileri geçişli bağımlılık (*transitive dependency*) oluşturmaktadır (`flight_id → aircraft_id → model`). Bu nedenle **AIRCRAFT** ve **PILOT** tabloları ayrıştırılmıştır.
* **AIRCRAFT** tablosu içinde `airline_id` üzerinden gelen `airline_name`, `iata_code` ve `country` nitelikleri geçişli bağımlılık yarattığı için (`aircraft_id → airline_id → airline_name`) **AIRLINE** tablosu bağımsız bir üst tablo olarak ayrılmıştır.
* UNF tablosundaki `supervisor_name` alanı ise metin olarak tekrarlanmak yerine **PILOT** tablosunda `supervisor_id` (özyinelemeli FK → `PILOT.pilot_id`) şeklinde çözülmüş; böylece yönetici pilot adı değiştiğinde güncelleme anomalisi oluşması engellenmiştir.

### 3.5. Tablo Bazında 1NF / 2NF / 3NF Doğrulaması
* **AIRLINE:** Tüm alanlar atomiktir (1NF); `airline_id` tek sütunlu PK olduğundan kısmi bağımlılık yoktur (2NF); `airline_name`, `iata_code` ve `country` yalnızca `airline_id`'ye bağlıdır (3NF).
* **AIRCRAFT:** Tüm alanlar atomiktir (1NF); `aircraft_id` tek sütunlu PK'dir (2NF); havayolu bilgileri `airline_id` (FK) ile ayrıldığı için geçişli bağımlılık yoktur (3NF).
* **PILOT:** Ad/soyad atomiktir (1NF); `pilot_id` tek sütunlu PK'dir (2NF); yönetici bilgisi `supervisor_id` (özyinelemeli FK) ile tutulduğundan anahtar dışı nitelikler arası bağımlılık yoktur (3NF).
* **FLIGHT:** Tüm alanlar atomiktir (1NF); `flight_id` tek sütunlu PK'dir (2NF); uçak ve pilot detayları FK'ler (`aircraft_id`, `pilot_id`) ile ayrılmıştır (3NF).
* **PASSENGER:** Tüm alanlar atomiktir (1NF); `passenger_id` tek sütunlu PK'dir (2NF); tüm iletişim ve kimlik bilgileri yalnızca `passenger_id`'ye bağlıdır (3NF).
* **TICKET:** Her satır tek koltuk/bilet içerir (1NF); `ticket_id` tek sütunlu PK olduğu için kısmi bağımlılık yoktur (2NF); yolcu ve uçuş verileri FK'ler (`flight_id`, `passenger_id`) ile ayrılmıştır (3NF).

---

## 4. Kısım: Relational Database Schema (RDS)

Kavramsal ER modeli mantıksal şemaya (RDS) dönüştürülmüştür. Ders kuralları gereği **Primary Key** alanlarının <u>altı çizilmiş</u>, **Foreign Key** alanları `(FK)` ile belirtilmiş ve ER diyagramında zorunlu (*mandatory*) olan yabancı anahtarlar *italik* yazılarak `NOT NULL` kısıtı vurgulanmıştır:

* **AIRLINE** (<u>airline_id</u>, airline_name, iata_code, country)
* **AIRCRAFT** (<u>aircraft_id</u>, model, registration_no, capacity, manufacture_year, *airline_id* (FK))
* **PILOT** (<u>pilot_id</u>, first_name, last_name, license_no, flight_hours, supervisor_id (FK))
  *(Not: `supervisor_id` alanı özyinelemeli ilişkide opsiyonel (0..1) olduğu için italik değildir; NULL değer alabilir.)*
* **FLIGHT** (<u>flight_id</u>, flight_number, origin_airport, destination_airport, departure_time, arrival_time, flight_status, *aircraft_id* (FK), *pilot_id* (FK))
* **PASSENGER** (<u>passenger_id</u>, first_name, last_name, passport_no, email, phone)
* **TICKET** (<u>ticket_id</u>, seat_number, ticket_class, price, booking_date, *flight_id* (FK), *passenger_id* (FK))
  *(Not: `FLIGHT`–`PASSENGER` arasındaki M:N ilişki `TICKET` ara tablosuyla çözülmüştür. Şemada bileşik birincil anahtar (composite key) yerine `ticket_id` vekil anahtar (surrogate PK) olarak tercih edilmiş, koltuk tekilliği `(flight_id, seat_number)` üzerinde `UNIQUE` kısıtı ile sağlanmıştır.)*

---

## 5. Kısım: Veritabanı Oluşturma SQL Kodu (MySQL)

SQL betiklerinin çalıştırma sırası:
1. `sql/01_schema.sql` — Veritabanını, tabloları, indeksleri ve `CHECK` / `FOREIGN KEY` kısıtlarını oluşturur (**DDL**).
2. `sql/02_sample_data.sql` — Tüm tablolara 8–10 adet örnek test verisi ekler (**DML**, atomik `TRANSACTION` ile).
3. `sql/03_queries.sql` — `JOIN`, `GROUP BY`, alt sorgu (*subquery*) ve özyinelemeli hiyerarşi sorgularını çalıştırır.

*(Not: `CHECK` kısıtları **MySQL 8.0.16+**, `WITH RECURSIVE` sorgusu ise **MySQL 8.0+** sürümlerinde aktif olarak çalışır.)*

```sql
-- ============================================================================
-- SkyPort Havalimanı ve Uçuş Yönetim Sistemi - Veritabanı Şeması (DDL)
-- Çalıştırma Sırası: 1. Adım (MySQL 8.0.16+ uyumlu — CHECK kısıtları için)
-- ============================================================================

DROP DATABASE IF EXISTS skyport_db;
CREATE DATABASE skyport_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE skyport_db;

-- 1. Parent Table: AIRLINE
CREATE TABLE AIRLINE (
    airline_id INT AUTO_INCREMENT PRIMARY KEY,
    airline_name VARCHAR(100) NOT NULL,
    iata_code CHAR(2) NOT NULL UNIQUE,
    country VARCHAR(60) NOT NULL
);

-- 2. Parent Table: PILOT (Self-referencing / Recursive FK: supervisor_id)
CREATE TABLE PILOT (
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
CREATE TABLE PASSENGER (
    passenger_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    passport_no VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(25) NOT NULL
);

-- 4. Child Table: AIRCRAFT
CREATE TABLE AIRCRAFT (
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
CREATE TABLE FLIGHT (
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
CREATE TABLE TICKET (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    seat_number VARCHAR(5) NOT NULL,
    ticket_class VARCHAR(20) NOT NULL DEFAULT 'Economy',
    price DECIMAL(10, 2) NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    flight_id INT NOT NULL,
    passenger_id INT NOT NULL,
    CONSTRAINT uq_flight_seat UNIQUE (flight_id, seat_number),
    CONSTRAINT chk_ticket_