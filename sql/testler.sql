use otel_db;
select * from oda;
-- oda kontrolü yaptık
call sp_rezervasyon_olustur(1, 1, 1, '2027-01-10', '2027-01-15');
-- normal rezervasyon denedim
call sp_rezervasyon(1, 1, 2, '2027-01-20', '2027-01-18');
-- giris tarihi cikis tarihinden sonra hatası sorgulama
call sp_rezervasyon_olustur(1, 1, 99, '2027-01-20', '2027-01-22');
-- olmayan oda hatası
select * from rezervasyon;
select * from rezervasyon_oda;
-- sonuc kontrolü yaptık
call sp_rezervasyon_olustur(2, 1, 1, '2027-01-12', '2027-01-14');
 -- cakısma testi
