use otel_db;
create index idx_rezervasyon_durum_tarih
on rezervasyon (durum, giris_tarihi, cikis_tarihi);
create index idx_odeme_rezervasyon_id
on odeme (rezervasyon_id);
create index idx_hizmet_kullanım_rezervasyon_id
on hizmet_kullanım (rezervasyon_id);
explain select * from rezervasyon where durum = 'onayli' 
and giris_tarihi >= '2026-06-01'
and cikis_tarihi <= '2026-06-30';
explain select * from view_fatura_ozeti;