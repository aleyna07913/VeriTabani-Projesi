USE otel_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_rezervasyon_olustur$$
CREATE PROCEDURE sp_rezervasyon_olustur(
    IN p_oda_id INT,
    IN p_misafir_id INT,
    IN p_giris_tarihi DATE,
    IN p_cikis_tarihi DATE,
    IN p_kisi_sayisi INT
)
BEGIN
    DECLARE v_kapasite INT DEFAULT 0;
    DECLARE v_cakisma INT DEFAULT 0;

    IF p_cikis_tarihi <= p_giris_tarihi THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cikis tarihi giris tarihinden buyuk olmalidir.';
    END IF;

    SELECT ot.kapasite INTO v_kapasite
    FROM oda o
    JOIN odatipi ot ON ot.oda_tipi_id = o.tip_id
    WHERE o.oda_id = p_oda_id;

    IF v_kapasite = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gecersiz oda_id.';
    END IF;

    IF p_kisi_sayisi > v_kapasite THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kisi sayisi oda kapasitesini asiyor.';
    END IF;

    SELECT COUNT(*) INTO v_cakisma
    FROM rezervasyon
    WHERE oda_id = p_oda_id
      AND durum IN ('beklemede', 'onayli')
      AND NOT (p_cikis_tarihi <= giris_tarihi OR p_giris_tarihi >= cikis_tarihi);

    IF v_cakisma > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Secilen tarihlerde oda icin cakisan rezervasyon var.';
    END IF;

    INSERT INTO rezervasyon (oda_id, misafir_id, giris_tarihi, cikis_tarihi, kisi_sayisi, durum)
    VALUES (p_oda_id, p_misafir_id, p_giris_tarihi, p_cikis_tarihi, p_kisi_sayisi, 'beklemede');

    SELECT LAST_INSERT_ID() AS rezervasyon_id;
END$$

DROP PROCEDURE IF EXISTS sp_checkin_yap$$
CREATE PROCEDURE sp_checkin_yap(
    IN p_rezervasyon_id INT,
    IN p_personel_id INT
)
BEGIN
    DECLARE v_oda_id INT;
    DECLARE v_durum VARCHAR(30);

    SELECT oda_id, durum INTO v_oda_id, v_durum
    FROM rezervasyon
    WHERE rezervasyon_id = p_rezervasyon_id;

    IF v_oda_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rezervasyon bulunamadi.';
    END IF;

    IF v_durum = 'iptal' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Iptal edilmis rezervasyona giris yapilamaz.';
    END IF;

    IF EXISTS (SELECT 1 FROM konaklama WHERE rezervasyon_id = p_rezervasyon_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bu rezervasyon icin zaten konaklama kaydi var.';
    END IF;

    START TRANSACTION;
        INSERT INTO konaklama (rezervasyon_id, gercek_giris, giris_personel_id)
        VALUES (p_rezervasyon_id, NOW(), p_personel_id);

        UPDATE rezervasyon
        SET durum = 'onayli'
        WHERE rezervasyon_id = p_rezervasyon_id;

        UPDATE oda
        SET durum = 'dolu'
        WHERE oda_id = v_oda_id;
    COMMIT;

    SELECT LAST_INSERT_ID() AS konaklama_id;
END$$

DROP PROCEDURE IF EXISTS sp_checkout_yap$$
CREATE PROCEDURE sp_checkout_yap(
    IN p_konaklama_id INT,
    IN p_personel_id INT,
    IN p_odeme_turu ENUM('nakit', 'kart')
)
BEGIN
    DECLARE v_rezervasyon_id INT;
    DECLARE v_oda_id INT;
    DECLARE v_kalan DECIMAL(10, 2);

    SELECT k.rezervasyon_id, r.oda_id
    INTO v_rezervasyon_id, v_oda_id
    FROM konaklama k
    JOIN rezervasyon r ON r.rezervasyon_id = k.rezervasyon_id
    WHERE k.konaklama_id = p_konaklama_id;

    IF v_rezervasyon_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Konaklama bulunamadi.';
    END IF;

    SELECT kalan_bakiye INTO v_kalan
    FROM v_konaklama_hesap_ozeti
    WHERE konaklama_id = p_konaklama_id;

    START TRANSACTION;
        IF COALESCE(v_kalan, 0) > 0 THEN
            INSERT INTO odeme (konaklama_id, tutar, odeme_tarihi, odeme_turu)
            VALUES (p_konaklama_id, v_kalan, CURDATE(), p_odeme_turu);
        END IF;

        UPDATE konaklama
        SET gercek_cikis = NOW(),
            cikis_personel_id = p_personel_id
        WHERE konaklama_id = p_konaklama_id;

        UPDATE rezervasyon
        SET durum = 'tamamlandi'
        WHERE rezervasyon_id = v_rezervasyon_id;

        UPDATE oda
        SET durum = 'temizlikte'
        WHERE oda_id = v_oda_id;

        INSERT INTO temizlikkaydi (oda_id, temizleyen_personel_id, durum)
        VALUES (v_oda_id, p_personel_id, 'temizlenmedi');
    COMMIT;

    SELECT p_konaklama_id AS konaklama_id, COALESCE(v_kalan, 0) AS tahsil_edilen_tutar;
END$$

DROP PROCEDURE IF EXISTS sp_ek_hizmet_ekle$$
CREATE PROCEDURE sp_ek_hizmet_ekle(
    IN p_konaklama_id INT,
    IN p_hizmet_id INT,
    IN p_adet INT
)
BEGIN
    DECLARE v_fiyat DECIMAL(10, 2);

    IF p_adet <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Adet 0 dan buyuk olmalidir.';
    END IF;

    SELECT birim_fiyat INTO v_fiyat
    FROM ekhizmet
    WHERE hizmet_id = p_hizmet_id;

    IF v_fiyat IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ek hizmet bulunamadi.';
    END IF;

    INSERT INTO konaklamahizmeti (konaklama_id, hizmet_id, adet, birim_fiyat)
    VALUES (p_konaklama_id, p_hizmet_id, p_adet, v_fiyat);

    SELECT LAST_INSERT_ID() AS kayit_id, (p_adet * v_fiyat) AS satir_tutari;
END$$

DELIMITER ;
