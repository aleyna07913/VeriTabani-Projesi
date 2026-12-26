CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rezervasyon_iptal`(in p_rezervasyon_id int)
begin declare v_durum varchar(20); declare v_konaklama int default 0;
declare exit handler for sqlexception 
begin 
rollback;
resignal;
end;
select durum into v_durum from rezervasyon where rezervasyon_id = p_rezervasyon_id;
if v_durum is null then signal sqlstate '45000' set message_text = 'rezervasyon bulunamadi.';
end if;
if v_durum = 'iptal' then signal sqlstate '45000' set message_text = 'rezervasyon zaten iptal edilmis.';
end if;
if v_durum = 'tammalandi' then signal sqlstate '45000' set message_text = 'tamamlanmis rezervasyon iptal edilemez.';
end if;
select count(*) into v_konaklama from konaklama where rezervasyon_id = p_rezervasyon_id;
if v_konaklama > 0 then signal sqlstate '45000' set message_text = 'giris yapilmis rezervasyon iptal edilemez, cehck-out yapin.';
end if;
start transaction ;
update rezervasyon
set durum = 'iptal' where rezervasyon_id = p_rezervasyon_id;
commit;
select p_rezervasyon_id as rezervasyon_id, 'iptal' as yeni_durum;
END;
