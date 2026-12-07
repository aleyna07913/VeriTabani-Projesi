use otel_db;
set foreign_key_checks=0;
truncate table hizmet_kullanım;
truncate table odeme;
truncate table rezervasyon_oda;
truncate table rezervasyon;
truncate table oda;
truncate table misafir;
truncate table personel;
truncate table hizmet;
truncate table oda_tipi;
set foreign_key_checks=1;
insert into oda_tipi(ad, gecelik_fiyat, kapasite)
values ('cift kisilik', 1500.00, 2),
       ('suit', 3200.00, 4);
insert into misafir(ad, soyad, tc_pasaport_no)
values ('medine', 'ayman', '11111111111'),
       ('ayse', 'calısgan', '22222222222');
insert into personel (ad, soyad, gorev)
values ('arif', 'cilli', 'resepsiyon');
insert into oda(oda_no, kat, tip_id)
values ('100', 1, 1),
	   ('101', 1, 1),
       ('102', 2, 2);