USE otel_db;

delimiter $$

DROP TRIGGER IF EXISTS trg_rez_cakisma_ekle$$

CREATE TRIGGER trg_rez_cakisma_ekle
BEFORE INSERT ON rezervasyon
FOR EACH ROW
BEGIN
DECLARE v_cakisma INT DEFAULT 0;
DECLARE v_oda_durum VARCHAR(20);

IF NEW.Cikis_tarihi<= NEW.giris_tarihi THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT= 'Çıkış tarihi giriş tarihinden sonra olmalıdır';
END IF;

SELECT COUNT(*) INTO v_cakisma
FROM rezervasyon
WHERE oda_id=NEW.oda_id
AND durum<> 'iptal'
AND NEW.giris_tarihi< cikis_tarihi
AND NEW.cikis_tarihi> giris_tarihi;

IF v_cakisma>0 THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT='Bu oda seçilen tarihlerde dolu';
END IF;

SELECT durum INTO v_oda_durum
FROM oda
WHERE oda_id=NEW.oda_id;

IF v_oda_durum = 'bakimda' THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT ='Oda bakımda olduğundan rezervasyon yapılamaz';
END IF;
END$$

DROP TRIGGER IF EXISTS trg_rez_cakisma_guncelle$$

CREATE TRIGGER trg_rez_cakisma_guncelle
BEFORE UPDATE ON rezervasyon
FOR EACH ROW
BEGIN
DECLARE v_cakisma INT DEFAULT 0;

IF NEW.durum<>'iptal'
AND (NEW.oda_id<>old.oda_id
OR NEW.giris_tarihi<>OLD.giris_tarihi
OR NEW.cikis_tarihi<>OLD.cikis_tarihi)
THEN

IF NEW.cikis_tarihi<= NEW.giris_tarihi
THEN SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT ='Çıkış tarihi giriş tarihinden sonra olmalıdır.';
END IF;

SELECT COUNT(*) INTO v_cakisma
FROM rezervasyon
WHERE oda_id=new.oda_id
AND rezervasyon_id <> new.rezervasyon_id
AND durum<>'iptal'
AND NEW.giris_tarihi< NEW.cikis_tarihi
AND NEW.cikis_tarihi> NEW.giris_tarihi;
 
 IF v_cakisma>0 THEN
 SIGNAL SQLSTATE '45000'
 SET MESSAGE_TEXT ='Bu oda seçilen tarihlerde zaten rezerve edilmiş';
 END IF;
 END IF;
 END$$
DROP TRIGGER IF EXISTS trg_rez_kapasite_ekle$$

CREATE TRIGGER trg_rez_kapasite_ekle
 BEFORE INSERT ON rezervasyon
 FOR EACH ROW 
 BEGIN
 DECLARE v_kapasite INT;

SELECT ot.kapasite INTO v_kapasite
FROM oda o
JOIN odatipi ot ON ot.oda_tipi_id=o.oda_tipi_id 
WHERE o.oda_id = NEW.oda_id;

IF NEW.kisi_sayisi>v_kapasite THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT ='Kişi sayısı oda kapasitesini aşıyor.';
END IF;
END$$

DROP TRIGGER IF EXISTS trg_rez_kapasite_guncelle$$

CREATE TRIGGER trg_rez_kapasite_guncelle
BEFORE UPDATE ON rezervasyon
FOR EACH ROW
BEGIN
DECLARE v_kapasite INT;

IF NEW.kisi_sayisi<>OLD.kisi_sayisi OR NEW.oda_id<>OLD.oda_id THEN
SELECT ot.kapasite INTO v_kapasite
FROM oda o
JOIN odatipi ot ON ot.oda_tipi_id=o.oda_tipi_id
WHERE o.oda_id=new.oda_id;

IF new.kisi_sayisi>v_kapasite THEN
SIGNAL SQLSTATE '45000'
SET MESSAGE_TEXT ='Kişi sayısı oda kapasitesini aşıyor.';
END IF;
END IF;
END$$

DROP TRIGGER IF EXISTS trg_rez_checkin_oda$$

CREATE TRIGGER trg_rez_checkin_oda
AFTER UPDATE ON konaklama
FOR EACH ROW
BEGIN
UPDATE oda o 
JOIN rezervasyon r ON r.oda_id=o.oda_id
SET o.durum='dolu'
WHERE r.rezervasyon_id=NEW.rezervasyon_id;
END$$

DROP TRIGGER IF EXISTS trg_rez_checkout_oda$$

CREATE TRIGGER trg_rez_checkout_oda
AFTER UPDATE ON konaklama
FOR EACH ROW
BEGIN
IF old.gercek_cikis IS NULL AND new.gercek_cikis IS NOT NULL THEN
UPDATE oda o 
JOIN rezervasyon r ON r.oda_id = o.oda_
SET o.durum = 'temizlikte'
WHERE r.rezervasyon_id=new.rezervasyon_id;

UPDATE rezervasyon
SET durum='tamamlandi'
WHERE rezervasyon_id=new.rezervasyon_id;
END IF;
END$$

DROP TRIGGER IF EXISTS trg_temizlik_tamamlandi_ekle$$
CREATE TRIGGER trg_temizlik_tamamlandi_ekle
AFTER INSERT ON temizlikkaydi
FOR EACH ROW
BEGIN
IF new.durum='temizlendi'
THEN
UPDATE oda
SET durum='bos'
WHERE oda_id=new.oda_id AND durum='temizlikte';
END IF;
END$$

DROP TRIGGER IF EXISTS trg_temizlik_tamamlandi_guncelle$$
CREATE TRIGGER trg_temizlik_tamamlandi_guncelle
AFTER UPDATE ON temizlikkaydi
FOR EACH ROW
BEGIN
IF new.durum='temizlendi' AND old.durum<>'temizlendi'
THEN
UPDATE oda
SET durum='bos'
WHERE oda_id=new.oda_id AND durum='temizlikte';
END IF;
END$$

DROP TRIGGER IF EXISTS trg_islemlog_insert$$
CREATE TRIGGER trg_islemlog_insert
AFTER INSERT ON rezervasyon
FOR EACH ROW
BEGIN
INSERT into islemlog(tablo_adi,islem,aciklama)
VALUES('rezervasyon','INSERT',
CONCAT(
    'rezervasyon_id=',NEW.rezervasyon_id,
    '| oda_id=', new.oda_id,
    '| misafir_id=',new.misafir_id,
    '| tarih=',new.giris_tarihi,'/', new.cikis_tarihi,
    '| kisi_sayisi=',new.kisi_sayisi,
    '| durum=',new.durum
  )
);
END$$

DROP TRIGGER IF EXISTS trg_islemlog_update$$
CREATE TRIGGER trg_islemlog_update
AFTER UPDATE ON rezervasyon
FOR EACH ROW
BEGIN
INSERT into islemlog(tablo_adi,islem,aciklama)
VALUES('rezervasyon','UPDATE',
CONCAT(
    'rezervasyon_id=',NEW.rezervasyon_id,
    '| oda_id=', old.oda_id,'->',new.oda_id,
    '| misafir_id=',old.misafir_id,'->',new.misafir_id,
    '| tarih=',old.giris_tarihi,'/', old.cikis_tarihi,'->',new.giris_tarihi,'/', new.cikis_tarihi,
    '| kisi_sayisi=',old.kisi_sayisi,'->',new.kisi_sayisi,
    '| durum=',old.durum,'->',new.durum
  )
);
END$$

DROP TRIGGER IF EXISTS trg_islemlog_delete$$
CREATE TRIGGER trg_islemlog_delete
AFTER DELETE ON rezervasyon
FOR EACH ROW
BEGIN
INSERT into islemlog(tablo_adi,islem,aciklama)
VALUES('rezervasyon','INSERT',
CONCAT(
    'rezervasyon_id=',old.rezervasyon_id,
    '| oda_id=', old.oda_id,
    '| misafir_id=',old.misafir_id,
    '| tarih=',old.giris_tarihi,'/', old.cikis_tarihi,
    '| kisi_sayisi=',old.kisi_sayisi,
    '| durum=',old.durum
  )
);
END$$

DROP TRIGGER IF EXISTS trg_odeme_insert$$
CREATE TRIGGER trg_odeme_insert
AFTER INSERT ON odeme
FOR EACH ROW
BEGIN
INSERT INTO islemlog(tablo_adi,islem,aciklama)
VALUES(
    'odeme','INSERT',
    CONCAT('odeme_id=',new.odeme_id,
    '| konaklama_id=', new.konaklama_id,
    '| tutar=', new.tutar,
    '| odeme_turu=',new.odeme_turu)
);
END$$

DROP TRIGGER IF EXISTS trg_odeme_update$$
CREATE TRIGGER trg_odeme_update
AFTER UPDATE ON odeme
FOR EACH ROW
BEGIN
INSERT INTO islemlog(tablo_adi,islem,aciklama)
VALUES(
    'odeme','UPDATE',
    CONCAT('odeme_id=',old.odeme_id,'->',new.odeme_id,
    '| konaklama_id=', old.konaklama_id,'->',new.konaklama_id,
    '| tutar=', old.tutar,'->',new.tutar,
    '| odeme_turu=',old.odeme_turu,'->',new.odeme_turu)
);
END$$

DROP TRIGGER IF EXISTS trg_odeme_delete$$
CREATE TRIGGER trg_odeme_delete
AFTER DELETE ON odeme
FOR EACH ROW
BEGIN
INSERT INTO islemlog(tablo_adi,islem,aciklama)
VALUES(
    'odeme','DELETE',
    CONCAT('odeme_id=',old.odeme_id,
    '| konaklama_id=', old.konaklama_id,
    '| tutar=', old.tutar,
    '| odeme_turu=',old.odeme_turu)
);
END$$




