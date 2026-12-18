use otel_db;
select rezervasyon_id, misafir_id, personel_id, giris_tarihi, cikis_tarihi, durum
from rezervasyon
order by rezervasyon_id;
start transaction;
insert into rezervasyon(misafir_id, personel_id, giris_tarihi, cikis_tarihi, durum)
values (1, 1, '2026-07-10', '2026-07-12', 'onayli');
select row_count() as etkilenen_satir_islem_icinde;
rollback;
select rezervasyon_id, misafir_id, giris_tarihi, cikis_tarihi, durum
from rezervasyon
where durum in ('onayli', 'check-in')
and giris_tarihi < '2026-07-15'
and cikis_tarihi > '2026-07-01';
start transaction;
insert into rezervasyon (misafir_id, personel_id, giris_tarihi, cikis_tarihi, durum)
values (999, 1, '2026-08-01', '2026-08-05', 'onayli');
rollback;
