-- MEMERIKSA MASING-MASING TABLE
SELECT*FROM rakamin-kf-analytics-june26.kimia_farma.kf_final_transaction LIMIT 10;
SELECT*FROM rakamin-kf-analytics-june26.kimia_farma.kf_inventory LIMIT 10;
SELECT*FROM rakamin-kf-analytics-june26.kimia_farma.kf_kantor_cabang LIMIT 10;
SELECT*FROM rakamin-kf-analytics-june26.kimia_farma.kf_product LIMIT 10;

-- GABUNG TABLE 
SELECT
t.transaction_id,
t.date,
t.branch_id,
c.branch_name,
c.kota,
c.provinsi,
c.rating AS rating_cabang,
t.customer_name,
t.product_id,
p.product_name,
p.price AS actual_price,
t.discount_percentage,
-- percentage gross laba (perhitungan)
CASE
  WHEN p.price<=50000 THEN 0.10
  WHEN p.price>50000 AND p.price<=100000 THEN 0.15
  WHEN p.price>100000 AND p.price<=300000 THEN 0.20
  WHEN p.price<300000 AND p.price<=500000 THEN 0.25
  ELSE 0.30
END AS persentase_gross_laba,
-- nett sales (perhitungan)
p.price*(1-t.discount_percentage) AS nett_sales,
-- nett profit (perhitungan)
p.price*(1-t.discount_percentage)*(
CASE
  WHEN p.price<=50000 THEN 0.10
  WHEN p.price>50000 AND p.price<=100000 THEN 0.15
  WHEN p.price>100000 AND p.price<=300000 THEN 0.20
  WHEN p.price<300000 AND p.price<=500000 THEN 0.25
  ELSE 0.30
END
) AS nett_profit,
t.rating AS rating_transaksi
FROM rakamin-kf-analytics-june26.kimia_farma.kf_final_transaction t
LEFT JOIN rakamin-kf-analytics-june26.kimia_farma.kf_kantor_cabang c
ON t.branch_id=c.branch_id
LEFT JOIN rakamin-kf-analytics-june26.kimia_farma.kf_product p
ON t.product_id=p.product_id;

-- DATA CHECKING
---- MISSING VALUE
SELECT*FROM rakamin-kf-analytics-june26.kimia_farma.kf_analisa;

SELECT 
  COUNTIF(transaction_ID IS NULL) AS transaction_ID,
  COUNTIF(date IS NULL) AS date,
  COUNTIF(branch_id IS NULL) AS branch_id,
  COUNTIF(branch_name IS NULL) AS branch_name,
  COUNTIF(kota IS NULL) AS kota,
  COUNTIF(provinsi IS NULL) AS provinsi,
  COUNTIF(rating_cabang IS NULL) AS rating_cabang,
  COUNTIF(customer_name IS NULL) AS customer_name,
  COUNTIF(product_id IS NULL) AS product_id,
  COUNTIF(product_name IS NULL) AS product_name,
  COUNTIF(actual_price IS NULL) AS actual_price,
  COUNTIF(discount_percentage IS NULL) AS discount_percentage,
  COUNTIF(persentase_gross_laba IS NULL) AS persentase_gross_laba,
  COUNTIF(nett_sales IS NULL) AS net_sales,
  COUNTIF(nett_profit IS NULL) AS nett_profit,
  COUNTIF(rating_transaksi IS NULL) AS rating_transaksi
FROM rakamin-kf-analytics-june26.kimia_farma.kf_analisa;
---- interpretasi: masing-masing kolom tidak memiliki missing value

-- DUPLICATE DATA
SELECT 
  COUNT(*) AS jumlah_baris,
  COUNT(DISTINCT transaction_id) AS jumlah_transaction_id,
  COUNT(*)-COUNT(DISTINCT transaction_id) AS jumlah_dupicate_data
FROM rakamin-kf-analytics-june26.kimia_farma.kf_analisa;
---- interpretasi: tidak terdapat duplicate data pada table kf_analisa