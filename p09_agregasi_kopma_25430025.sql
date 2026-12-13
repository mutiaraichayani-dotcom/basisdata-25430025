-- =====================================================
-- MODUL 9 - AGREGASI DATA KOPMA
-- Nama : Mutiara Icha Yani
-- NIM  : 25430025
-- Kelas: A
-- Database: kopma_dumy
-- =====================================================


-- =====================================================
-- D.1 MENGAKTIFKAN ONLY_FULL_GROUP_BY
-- =====================================================

SET SESSION sql_mode = CONCAT(@@SESSION.sql_mode, ',ONLY_FULL_GROUP_BY');

-- Mengecek apakah ONLY_FULL_GROUP_BY aktif
SELECT
    @@SESSION.sql_mode AS mode_sql,
    FIND_IN_SET('ONLY_FULL_GROUP_BY', @@SESSION.sql_mode) AS status_mode;


-- Menghitung jumlah nota, tanggal awal, dan tanggal akhir
SELECT
    COUNT(*) AS jumlah_nota,
    MIN(tgl_penjualan) AS tanggal_awal,
    MAX(tgl_penjualan) AS tanggal_akhir
FROM penjualan;


-- =====================================================
-- D.2 MENGHITUNG TOTAL SATU NOTA
-- =====================================================

-- Menghitung total belanja berdasarkan nomor nota
SELECT
    p.no_nota_penjualan,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY
    p.id_penjualan,
    p.no_nota_penjualan;


-- Pengujian GROUP BY tanpa kolom no_nota_penjualan
SELECT
    p.no_nota_penjualan,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY
    p.id_penjualan;


-- =====================================================
-- D.3 LAPORAN OMZET HARIAN DAN BULANAN
-- =====================================================

-- KI-01: Menghitung omzet harian minggu pertama September
SELECT
    DATE(p.tgl_penjualan) AS tanggal,
    COUNT(DISTINCT p.id_penjualan) AS nota,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;


-- KI-01: Menghitung omzet berdasarkan bulan
SELECT
    DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
    COUNT(DISTINCT p.id_penjualan) AS nota,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m')
WITH ROLLUP;


-- =====================================================
-- TITIK ANALISIS 2: PERBANDINGAN COUNT DISTINCT DAN COUNT
-- =====================================================

-- Menghitung nota menggunakan COUNT(DISTINCT)
SELECT
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-10-01';


-- Menghitung baris detail menggunakan COUNT(*)
SELECT
    COUNT(*) AS jumlah_baris_detail
FROM penjualan p
JOIN detail_penjualan d
    ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-10-01';


-- =====================================================
-- D.4 MENYARING KELOMPOK MENGGUNAKAN HAVING
-- =====================================================

-- Menampilkan petugas yang menangani lebih dari 20 nota
SELECT
    pt.kode_petugas,
    pt.nama_petugas,
    COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt
    ON pt.id_petugas = p.id_petugas
GROUP BY
    pt.id_petugas,
    pt.kode_petugas,
    pt.nama_petugas
HAVING COUNT(*) > 20;


-- Menampilkan barang yang total terjualnya kurang dari 10
SELECT
    b.kode_barang,
    b.nama_barang,
    SUM(d.qty_detail_penjualan) AS total_terjual
FROM barang b
JOIN detail_penjualan d
    ON d.id_barang = b.id_barang
GROUP BY
    b.id_barang,
    b.kode_barang,
    b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10;


-- =====================================================
-- TITIK ANALISIS 3: RATA-RATA BELANJA NOTA ANGGOTA
-- =====================================================

-- Menghitung rata-rata belanja per nota khusus anggota
SELECT
    ROUND(AVG(t.total), 0) AS rata_belanja_per_nota_anggota
FROM (
    SELECT
        p.id_penjualan,
        SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
    FROM penjualan p
    JOIN detail_penjualan d
        ON d.id_penjualan = p.id_penjualan
    WHERE p.id_anggota IS NOT NULL
    GROUP BY p.id_penjualan
) AS t;


-- =====================================================
-- AKHIR FILE MODUL 9
-- =====================================================