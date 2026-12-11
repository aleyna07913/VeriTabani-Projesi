use otel_db;
create or replace view v_oda_doluluk as select o.oda_no,
o.kat, ot.ad as oda_tipi, o.durum, concat(m.ad, ' ', m.soyad) as misafir,
r.giris_tarihi,
r.cikis_tarihi
from oda o 
join oda_tipi ot on ot.tip_id = o.tip_id
left join (rezervasyon_oda ro
     join rezervasyon r
     on r.rezervasyon_id = ro.rezervasyon_id
     and r.durum='check-in' ) 
 on ro.oda_id = o.oda_id
left join misafir m on m.misafir_id = r.misafir_id;

