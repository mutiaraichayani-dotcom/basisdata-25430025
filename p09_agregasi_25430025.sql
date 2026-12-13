```sql
-- =========================================
-- F. TUGAS MANDIRI - MILESTONE PROYEK 9
-- Nama : Mutiara Icha Yani
-- NIM  : 25430025
-- Database : kopma_dumy
-- =========================================

-- Mengaktifkan ONLY_FULL_GROUP_BY
SET SESSION sql_mode = CONCAT_WS(
    ',',
    @@SESSION.sql_mode,
    'ONLY_FULL_GROUP_BY'
);

-- Memeriksa mode SQL
SELECT FIND_IN_SET(
    'ONLY_FULL_GROUP_BY',
    @@SESSION.sql_mode
) AS status_mode;


-- =========================================
-- KI-01: LAPORAN OMZET PENJUALAN PER HARI
-- =========================================

SELECT
    DATE(p.tgl_penjualan) AS tanggal,
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
    SUM(d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
GROUP BY DATE(p.tgl_penjualan)
ORDER BY tanggal;


-- =========================================
-- KI-02: OMZET PER KATEGORI BARANG
-- MENGGUNAKAN WITH ROLLUP
-- =========================================

SELECT
    DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
    b.kategori_barang,
    SUM(d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
JOIN barang b
    ON b.id_barang = d.id_barang
GROUP BY
    DATE_FORMAT(p.tgl_penjualan, '%Y-%m'),
    b.kategori_barang
WITH ROLLUP;


-- =========================================
-- KI-03: BARANG YANG PALING BANYAK TERJUAL
-- MENGGUNAKAN HAVING
-- =========================================

SELECT
    b.kode_barang,
    b.nama_barang,
    b.kategori_barang,
    SUM(d.qty_detail_penjualan) AS total_terjual
FROM barang b
JOIN detail_penjualan d
    ON d.id_barang = b.id_barang
GROUP BY
    b.id_barang,
    b.kode_barang,
    b.nama_barang,
    b.kategori_barang
HAVING SUM(d.qty_detail_penjualan) >= 10
ORDER BY total_terjual DESC;


-- =========================================
-- KI-04: JUMLAH NOTA BERDASARKAN PETUGAS
-- =========================================

SELECT
    pt.kode_petugas,
    pt.nama_petugas,
    pt.peran_petugas,
    COUNT(p.id_penjualan) AS jumlah_nota
FROM petugas pt
JOIN penjualan p
    ON p.id_petugas = pt.id_petugas
GROUP BY
    pt.id_petugas,
    pt.kode_petugas,
    pt.nama_petugas,
    pt.peran_petugas
ORDER BY jumlah_nota DESC;


-- =========================================
-- KI-05: TOTAL PEMBELIAN BERDASARKAN PEMASOK
-- =========================================

SELECT
    ps.id_pemasok,
    ps.nama_pemasok,
    COUNT(DISTINCT pb.id_pembelian) AS jumlah_pembelian,
    SUM(dp.qty_detail_pembelian *
        dp.harga_beli_detail_pembelian) AS total_pembelian
FROM pemasok ps
JOIN pembelian pb
    ON pb.id_pemasok = ps.id_pemasok
JOIN detail_pembelian dp
    ON dp.id_pembelian = pb.id_pembelian
GROUP BY
    ps.id_pemasok,
    ps.nama_pemasok
ORDER BY total_pembelian DESC;
```
