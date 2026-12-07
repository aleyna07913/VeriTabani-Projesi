use otel_db;
drop procedure if exists sp_odeme_al;
delimiter $$
create procedure sp_odeme_al(in p_rezervasyon_id int, in p_odeme_yontemi varchar(30) )
begin
declare v_giris date;
declare v_cikis date;
declare v_gece int default 0;
declare v_oda_tutari decimal(10,2) default 0.00;
declare v_hizmet_tutari decimal(10,2) default 0.00;
declare v_toplam_tutar decimal(10,2) default 0.00;
declare exit handler for sqlexception
begin
   rollback;
   resignal;
end;
select giris_tarihi, cikis_tarihi
into v_giris, v_cikis
from rezervasyon
where rezervasyon_id = p_rezervasyon_id;
if v_giris is null or v_cikis is null then
signal sqlstate '45000' set message_text='rezervasyon bulunamadi';
end if;
set v_gece= datediff(v_cikis, v_giris);
if v_gece<= 0 then 
signal sqlstate '45000' set message_text= 'gecerli bir konaklama süresi bulunamadi';
end if;
select coalesce(sum(ro.uygulanan_fiyat), 0.00)* v_gece
into v_oda_tutari
from rezervasyon_oda ro
where ro.rezervasyon_id = p_rezervasyon_id;
select coalesce(sum(hk.adet*hk.birim_fiyat), 0.00)
into v_hizmet_tutari
from hizmet_kullanım hk
where hk.rezervasyon_id= v_rezervasyon_id;
set v_toplam_tutar = v=oda_tutari + v_hizmet_tutari;
start transaction;
insert into odeme(rezervasyon_id, tutar, odeme_yontemi)
values (p_rezervasyon_id, v_toplam_tutar, p_odeme_yontemi);
commit;
select v_gece as gece_sayisi,
v_oda_tutari as oda_tutari,
v_hizmet_tutari as hizmet_tutari,
v_toplam_tutar as toplam_tutar;
end$$
delimiter ;