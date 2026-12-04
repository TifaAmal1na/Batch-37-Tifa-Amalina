-- 1. Buat table mapping terlebih dulu (e.g: oe.customer_mapping), table mapping adalah table mediator antara table source (oe.customers) dan table target (hr.location & hr.countries). Di table mapping tambahkan kolom location_id dan country_id

CREATE TABLE oe.customer_mapping ( 
customer_id INTEGER PRIMARY KEY,
location_id INTEGER, 
country_id VARCHAR(2));

-- 2. Pindahkan informasi cust_street_address,cust_postal_code,cust_city, cust_state_province dari table oe.customers ke table hr.locations.

-- Tabel hr.countries berisi 25 negara, tetapi belum memiliki ID (Indonesia). Tabel hr.regions memiliki region_id = 3 dengan nama region Asia. Jadi, kita perlu menambahkan data Indonesia ke tabel master hr.countries terlebih dahulu.

INSERT INTO hr.countries (
    country_id,
    country_name,
    region_id
)
VALUES (
    'ID',
    'Indonesia',
    3
);

-- baru pindahkan data oe.customers ke hr.locations

insert into hr.locations (
	street_address,
    postal_code,
    city,
    state_province,
    country_id
)
select distinct
	c.cust_street_address,
    c.cust_postal_code,
    c.cust_city,
    c.cust_state_province,
    c.country_id
from oe.customers c
where not exists (
	select 1 
	from hr.locations l
	where l.street_address is not distinct from c.cust_street_address
      and l.postal_code is not distinct from c.cust_postal_code
      and l.city is not distinct from c.cust_city
      and l.state_province is not distinct from c.cust_state_province
      and l.country_id is not distinct from c.country_id
);


-- 3. Pindahkan informasi country_id dari table oe.customers ke table hr.countires

insert into oe.customer_mapping (
    customer_id,
    location_id,
    country_id
)
select
    c.customer_id,
    l.location_id,
    c.country_id
from oe.customers c
join hr.locations l
    on l.street_address is not distinct from c.cust_street_address
   and l.postal_code is not distinct from c.cust_postal_code
   and l.city is not distinct from c.cust_city
   and l.state_province is not distinct from c.cust_state_province
   and l.country_id is not distinct from c.country_id

-- Jika proses migrasi data sudah selesai :

-- 4. Buat relasi FK antara table hr.location dengann oe.customer

alter table oe.customers
add column  location_id INTEGER,
add constraint fk_customers_locations
    foreign key (location_id)
    references hr.locations(location_id);

-- Update data berdasarkan mapping

update oe.customers c
set location_id = m.location_id
from oe.customer_mapping m
where c.customer_id = m.customer_id

-- 5. Hapus kolom cust_street_address,cust_postal_code,cust_city, cust_state_province dan country_id.

alter table oe.customers
drop column cust_street_address,
drop column cust_postal_code,
drop column cust_city,
drop column cust_state_province,
drop column country_id