USE otel_db;

CREATE OR REPLACE VIEW v_oda_durum_ozeti AS
SELECT
    o.oda_id,
    o.oda_no,
    o.kat,
    o.durum AS oda_durumu,
    ot.oda_tipi_id,
    ot.tip_ad,
    ot.kapasite,
    ot.gecelik_fiyat AS baz_gecelik_fiyat,
    (
        SELECT sf.gecelik_ucret
        FROM sezonfiyati sf
        WHERE sf.oda_tipi_id = o.tip_id
          AND CURDATE() BETWEEN sf.baslangic_tarihi AND sf.bitis_tarihi
        ORDER BY sf.baslangic_tarihi DESC
        LIMIT 1
    ) AS aktif_sezon_fiyati
FROM oda o
JOIN odatipi ot ON ot.oda_tipi_id = o.tip_id;

CREATE OR REPLACE VIEW v_rezervasyon_detay AS
SELECT
    r.rezervasyon_id,
    r.oda_id,
    o.oda_no,
    ot.tip_ad,
    r.misafir_id,
    CONCAT(m.ad, ' ', m.soyad) AS misafir_ad_soyad,
    m.tc,
    m.telefon,
    m.email,
    r.giris_tarihi,
    r.cikis_tarihi,
    DATEDIFF(r.cikis_tarihi, r.giris_tarihi) AS gece_sayisi,
    r.kisi_sayisi,
    r.durum,
    k.konaklama_id,
    k.gercek_giris,
    k.gercek_cikis
FROM rezervasyon r
JOIN oda o ON o.oda_id = r.oda_id
JOIN odatipi ot ON ot.oda_tipi_id = o.tip_id
JOIN misafir m ON m.misafir_id = r.misafir_id
LEFT JOIN konaklama k ON k.rezervasyon_id = r.rezervasyon_id;

CREATE OR REPLACE VIEW v_konaklama_hesap_ozeti AS
SELECT
    k.konaklama_id,
    k.rezervasyon_id,
    r.misafir_id,
    CONCAT(m.ad, ' ', m.soyad) AS misafir_ad_soyad,
    o.oda_no,
    k.gercek_giris,
    k.gercek_cikis,
    GREATEST(DATEDIFF(r.cikis_tarihi, r.giris_tarihi), 1) AS gece_sayisi,
    ot.gecelik_fiyat AS baz_gecelik_fiyat,
    GREATEST(DATEDIFF(r.cikis_tarihi, r.giris_tarihi), 1) * ot.gecelik_fiyat AS oda_tutari,
    COALESCE(h.ek_hizmet_tutari, 0.00) AS ek_hizmet_tutari,
    (
        GREATEST(DATEDIFF(r.cikis_tarihi, r.giris_tarihi), 1) * ot.gecelik_fiyat
        + COALESCE(h.ek_hizmet_tutari, 0.00)
    ) AS toplam_borc,
    COALESCE(p.odenen_tutar, 0.00) AS odenen_tutar,
    (
        GREATEST(DATEDIFF(r.cikis_tarihi, r.giris_tarihi), 1) * ot.gecelik_fiyat
        + COALESCE(h.ek_hizmet_tutari, 0.00)
        - COALESCE(p.odenen_tutar, 0.00)
    ) AS kalan_bakiye
FROM konaklama k
JOIN rezervasyon r ON r.rezervasyon_id = k.rezervasyon_id
JOIN misafir m ON m.misafir_id = r.misafir_id
JOIN oda o ON o.oda_id = r.oda_id
JOIN odatipi ot ON ot.oda_tipi_id = o.tip_id
LEFT JOIN (
    SELECT konaklama_id, SUM(adet * birim_fiyat) AS ek_hizmet_tutari
    FROM konaklamahizmeti
    GROUP BY konaklama_id
) h ON h.konaklama_id = k.konaklama_id
LEFT JOIN (
    SELECT konaklama_id, SUM(tutar) AS odenen_tutar
    FROM odeme
    GROUP BY konaklama_id
) p ON p.konaklama_id = k.konaklama_id;
