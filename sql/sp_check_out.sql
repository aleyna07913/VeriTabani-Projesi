CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_check_out`(in p_rezervasyon_id int)
begin 
declare v_adet int default 0;
select count(*)
into v_adet
from rezervasyon
where rezervasyon_id= p_rezervasyon_id;
if v_adet = 0 then
signal sqlstate '45000' set message_text= ' rezervasyon bulunamadi';
end if;
update rezervasyon 
set durum= 'tamamlandi'
where rezervasyon_id = p_rezervasyon_id;
update oda o
join rezervasyon_oda ro on ro.oda_id= o.oda_id
set o.durum = 'temizlik'
where ro.rezervasyon_id= p_rezervasyon_id ;
END;
