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

> **SKYPORT_UNF** (`ticket_id`, `passenger_full_name`, `passport_no`, `email`, `phone`, `seat_numbers`, `ticket_class`, `price`, `booking_date`, `flight_number`, `origin_airport`, `destination_airport`, `departure_time`, `arrival_time`, `flight_status`, `aircraft_model`, `registration_no`, `capacity`, `manufacture_year`, `airline_name`, `iata_code`, `country`, `pilot_full_name`, `license_no`, `flight_hours`, `supervisor_name`)

**UNF Problemleri:**
* `passenger_full_name` ve `pilot_full_name` gibi alanlar bileşik (*composite*) değerler içermektedir.
* Bir yolcunun aynı rezervasyonda aldığı birden fazla koltuk (`seat_numbers`: *"14A, 14B"*) tek hücrede tekrarlayan grup oluşturmaktadır.
* Aynı uçuştaki 150 yolcu için havayolu, uçak ve pilot bilgileri 150 kez tekrarlanmaktadır.

### 3.2. Birinci Normal Form (1NF)
**Uygulanan İşlem:**
1. Tekrarlayan gruplar kaldırılmış, her satırda yalnızca tek bir bilet kaydı tutulacak şekilde atomiklik sağlanmıştır.
2. Bileşik isim alanları bölünerek atomik hale getirilmiştir (`first_name`, `last_name`).
3. Tekrarlayan varlık grupları (Yolcu, Uçuş, Bilet) birbirinden ayrılmaya başlanmış ve her tabloya benzersiz bir **Primary Key** atanmıştır.

### 3.3. İkinci Normal Form (2NF)
**Uygulanan İşlem (Kısmi Bağımlılıkların Kaldırılması):**
* Bilet–Uçuş–Yolcu ilişkisi başlangıçta bileşik anahtar `(flight_id, passenger_id, seat_number)` üzerinden düşünüldüğünde; `first_name`, `passport_no` gibi yolcu nitelikleri yalnızca `passenger_id`'ye, `departure_time` ve `origin_airport` gibi uçuş nitelikleri ise yalnızca `flight_id`'ye kısmi bağımlı (*partial dependency*) kalmaktadır.
* Bu kısmi bağımlılıkları ortadan kaldırmak için **PASSENGER**, **FLIGHT** ve **TICKET** tabloları bağımsız varlıklar olarak ayrılmış; her tabl