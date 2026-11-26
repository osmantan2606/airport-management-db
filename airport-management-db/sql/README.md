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
Operasyon birimi sisteme yeni bir **Havayolu Şirketi** (*SkyPort Airlines*) ve bu şirkete bağlı bir **Uçak** (*Boeing 737-800*) kaydeder. Filodaki kıdemli bir **Pilot**, yardımcı pilotların yöneticisi olarak tanımlanır ve akşam yapılacak İstanbul–Ankara **Uçuş Seferine** sorumlu kaptan olarak atanır. Ardından bir **Yolcu** sisteme kayıt olur ve ilgili uçuş için *14A* koltuğuna bir **Bilet** satın alır.

---

## 2. Kısım: ER-Diyagramı (Entity-Relationship Diagram)

Veritabanı kavramsal modeli **Crow's Foot** notasyonu kullanılarak tasarlanmıştır. Primary Key alanları `*` ile işaretlenmiş, zorunluluk (*optionality*) ve çokluk (*cardinality*) kuralları ilişki uçlarında belirtilmiştir.

![SkyPort ER Diagram](diagrams/er_diagram.png)

---

## 3. Kısım: Normalizasyon – 3. Normal Form (3NF) Kanıtı

Tasarlanan 6 tablonun tamamı doğrudan **3. Normal Form (3NF)** kurallarına uygun olarak oluşturulmuştur. Tabloların normalizasyon şartlarını sağlama gerekçeleri aşağıda açıklanmıştır:

### 3.1. Birinci Normal Form (1NF) Uygunluğu
* Tüm tablolardaki her hücre **atomik (bölünemez)** tek bir değer içermektedir (örneğin yolcu adı ve soyadı `first_name` ve `last_name` olarak ayrı kolonlarda tutulmuştur).
* Tablolarda tekrarlayan kolon grupları (*repeating groups* — ör. `ticket_1`, `ticket_2` gibi alanlar) bulunmamaktadır.
* Her tablonun satırlarını benzersiz şekilde tanımlayan bir **Primary Key** alanı mevcuttur.

### 3.2. İkinci Normal Form (2NF) Uygunluğu
* Veritabanındaki tüm tablolar **1NF** şartını sağlamaktadır.
* Tüm tablolar tek sütunlu birincil anahtar (*Single-Column Primary Key*: `airline_id`, `aircraft_id`, `pilot_id`, `flight_id`, `passenger_id`, `ticket_id`) kullandığı için **kısmi bağımlılık (partial dependency)** oluşması mümkün değildir; anahtar olmayan tüm nitelikler birincil anahtarın tamamına tam bağımlıdır.

### 3.3. Üçüncü Normal Form (3NF) Uygunluğu
* Tüm tablolar **2NF** şartını sağlamaktadır ve anahtar olmayan nitelikler arasında **geçişli bağımlılık (transitive dependency)** bulunmamaktadır:
  * **AIRLINE:** `airline_name`, `iata_code` ve `country` alanları yalnızca `airline_id` anahtarına bağlıdır; birbirlerinden türetilemezler.
  * **AIRCRAFT:** Uçağın `model`, `registration_no`, `capacity` ve `manufacture_year` bilgileri doğrudan `aircraft_id` anahtarına bağlıdır. Havayolu şirketine ait isim veya ülke bilgisi bu tabloda tekrarlanmayıp `airline_id` (FK) ile ayrılmıştır.
  * **PILOT:** `first_name`, `last_name`, `license_no` ve `flight_hours` alanları yalnızca `pilot_id` anahtarına bağlıdır.
  * **FLIGHT:** Uçuş numarası, kalkış/varış havalimanları ve saat bilgileri yalnızca `flight_id` anahtarına bağlıdır. Uçak kapasitesi veya pilot adı gibi veriler bu tabloya eklenmeyerek geçişli bağımlılık önlenmiştir.
  * **PASSENGER:** `first_name`, `last_name`, `passport_no`, `email` ve `phone` bilgileri doğrudan `passenger_id` anahtarına bağlıdır.
  * **TICKET:** `seat_number`, `ticket_class`, `price` ve `booking_date` alanları yalnızca ilgili bilete (`ticket_id`) bağlıdır. Yolcu veya uçuş detayları tekrarlanmayıp yabancı anahtarlarla (`flight_id`, `passenger_id`) ilişkilendirilmiştir.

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

---

## 5. Kısım: Veritabanı Oluşturma SQL Kodu (MySQL)

Veritabanı tabloları, yabancı anahtar kısıtlarında (*Foreign Key Constraints*) hata oluşmaması için önce ana tablolar (**Parent Tables**: `AIRLINE`, `PILOT`, `PASSENGER`), ardından bağımlı alt tablolar (**Child Tables**: `AIRCRAFT`, `FLIGHT`) ve son olarak ara tablo (`TICKET`) sırasıyla oluşturulmuştur. Tam kaynak kodlar `sql/01_schema.sql` ve `sql/02_sample_data.sql` dosyalarında yer almaktadır.

```sql
CREATE DATABASE IF NOT EXISTS skyport_db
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

-- 2. Parent Table: PILOT (Recursive relationship included)
CREATE TABLE PILOT (
    pilot_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    license_no VARCHAR(30) NOT NULL UNIQUE,
    flight_hours INT NOT NULL DEFAULT 0,
    supervisor_id INT NULL,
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
    CONSTRAINT fk_flight_aircraft
        FOREIGN KEY (aircraft_id) REFERENCES AIRCRAFT(aircraft_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_flight_pilot
        FOREIGN KEY (pilot_id) REFERENCES PILOT(pilot_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- 6. Intermediate Table: TICKET (Resolves M:N between FLIGHT and PASSENGER)
CREATE TABLE TICKET (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    seat_number VARCHAR(5) NOT NULL,
    ticket_class VARCHAR(20) NOT NULL DEFAULT 'Economy',
    price DECIMAL(10, 2) NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    flight_id INT NOT NULL,
    passenger_id INT NOT NULL,
    CONSTRAINT fk_ticket_flight
        FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_passenger
        FOREIGN KEY (passenger_id) REFERENCES PASSENGER(passenger_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT uq_flight_seat UNIQUE (flight_id, seat_number)
);