USE otel_db;

CREATE INDEX idx_rezervasyon_oda_tarih
    ON rezervasyon (oda_id, giris_tarihi, cikis_tarihi, durum);

CREATE INDEX idx_rezervasyon_misafir
    ON rezervasyon (misafir_id, durum);

CREATE INDEX idx_sezonfiyati_tip_tarih
    ON sezonfiyati (oda_tipi_id, baslangic_tarihi, bitis_tarihi);

CREATE INDEX idx_konaklama_cikis
    ON konaklama (gercek_cikis, giris_personel_id);

CREATE INDEX idx_konaklamahizmeti_konaklama
    ON konaklamahizmeti (konaklama_id, hizmet_id);

CREATE INDEX idx_odeme_konaklama_tarih
    ON odeme (konaklama_id, odeme_tarihi);

CREATE INDEX idx_temizlikkaydi_oda_durum
    ON temizlikkaydi (oda_id, durum, temizleme_tarihi);

CREATE INDEX idx_islemlog_tablo_tarih
    ON islemlog (tablo_adi, tarih);
