-- soal 1
/*
a. jadi customer address punya lebih dari 1 alamat. data alamat dipisahkan ke dalam tabel customer_addresses
b. tipe data kolom discontinue bisa enum atau boolean dibanding integer
c. employees bisa dipecah menjadi 2 table yaitu employee berisikan first_name, last_name, birth_date, hire_date, job_title_id (FK), reports_to (FK) khusus untuk menangani orders customers.
lalu ada employee_address berisikan eemployee_id (FK), address, city, region, postal_code, country berisikan data pribadi employee.
*/
-- soal 2
-- sudah menjalankan ddl-oe dan dml-oe


-- soal 3
select a.product_name, 
sum(b.quantity) as quantity,
sum (b.unit_price) as unit_price,
sum (unit_price * quantity) as subtotal
from oe.product_information as a
inner join oe.order_items as b
on a.product_id=b.product_id 
where b.order_id = 5
group by a.product_name


-- soal 4
select a.country_id,
count(c.customer_id) as jumlah_pelanggan
from oe.customers as c
inner join hr.locations as a
on a.location_id = c.location_id
group by a.country_id
order by jumlah_pelanggan desc


-- soal 5
select a.customer_id, 
a.cust_first_name || ' ' || a.cust_last_name as customer_name, 
d.country_id,
count(b.order_id) as jumlah_order,
sum (b.order_total) as total_belanja
from oe.customers as a
inner join oe.orders as b on a.customer_id=b.customer_id
inner join hr.locations as c on a.location_id = c.location_id
inner join hr.countries as d on c.country_id=d.country_id
group by
a.customer_id,
a.cust_first_name,
a.cust_last_name,
d.country_id
order by total_belanja desc