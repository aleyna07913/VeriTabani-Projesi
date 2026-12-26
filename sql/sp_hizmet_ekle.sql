CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_hizmet_ekle`(in p_rezervasyon_id int, in p_hizmet_id int, in p_adet int)
begin 
 declare v_rez_sayisi int default 0;
 declare v_fiyat decimal(10,2);
 declare exit handler for sqlexception 
 begin
    rollback;
    resignal;
end;
if p_adet is null or p_adet<= 0 then
signal sqlstate '45000' set message_text= 'hizmet adedi 0 dan buyuk olmal─▒';
end if;
select count(*)
into v_rez_sayisi
from rezervasyon
where rezervasyon_id = p_rezervasyon_id;
if v_rez_sayisi=0 then 
signal sqlstate '45000' set message_text= 'rezervasyon bulunamadi';
end if;
select fiyat 
into v_fiyat 
from hizmet
where hizmet_id= p_hizmet_id;
if v_fiayt is null then
signal sqlstate '45000' set message_text= 'hizmet bulunamadi';
end if;
start transaction;
insert into hizmet_kullan─▒m(rezervasyon_id, hizmet_id, adet, birim_fiyat)
values (p_rezervasyon_id, p_hizmet_id, p_adet, v_fiyat);
commit;
END;
