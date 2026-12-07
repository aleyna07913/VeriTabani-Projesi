use otel_db;
drop procedure if exists sp_rezervasyon_olustur;
delimiter $$
create procedure sp_rezervasyon_olustur( in p_misafir_id int , in p_personel_id int , in p_oda_id int , in p_giris date , in p_cıkıs date )
begin 
declare v_fiyat decimal(10,2);
declare v_rez_id int;
declare exit handler for sqlexception 
begin 
 rollback;
 resignal;
end;
if p_cikis <= p_giris then
signal sqlstate '45000'
set message_text= 'cikis tarihi giris tarihinden önce olamaz';
end if;
select ot.gecelik_fiyat
into v_fiyat
from oda o
join oda_tipi ot on ot.tip_id=o.tip_id
where o.oda_id=p_oda_id;
if v_fiyat is null then 
signal sqlstate '45000'
set message_text= 'oda bulunamadi';
end if;
start transaction ;
insert into rezervasyon(misafir_id, personel_id, giris_tarihi,cikis_tarihi)
values (p_misafir_id, p_personel_id, p_giris, p_cikis);
set v_rez_id= last_insert_id();
insert into rezervasyon_oda( rezervasyon_id, oda_id, uygulanan_fiyat)
values(v_rez_id, p_oda_id, v_fiyat);
commit;
select v_rez_id as rezervasyon_id;
end $$ 
delimiter ;





