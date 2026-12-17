use otel_db;
create or replace view v_fatura_ozeti as select t.*,
(t.oda_ucreti + t.hizmet_ucreti - t.odenen) as bakiye from (
  select r.rezervasyon_id, 
  concat(m.ad, ' ', m.soyad) as misafir, r.durum,
  datediff(r.cikis_tarihi, r.giris_tarihi) as gece,
  (select ifnull(sum(ro.uygulanan_fiyat), 0)
  from rezervasyon_oda ro where ro.rezervasyon_id = r.rezervasyon_id)
  *datediff(r.cikis_tarihi, r.giris_tarihi) as oda_ucreti,
  (select ifnull(sum(h.birim_fiyat * hk.adet), 0)
  from hizmet_kullanım hk join hizmet h on h.hizmet_id= hk.hizmet_id
  where hk.rezervasyon_id= r.rezervasyon_id) as hizmet_ucreti,
  (select ifnull(sum(od.tutar), 0)
  from odeme od
  where od.rezervasyon_id= r.rezervasyon_id) as odenen
  from rezervasyon r join misafir m on m.misafir_id= r.misafir_id) t;
  create or replace view view_fatura_ozeti as 
  select * from v_fatura_ozeti;
  
  