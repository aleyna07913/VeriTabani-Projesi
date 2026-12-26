CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_oda_durum_guncelle`(
    in p_oda_id int,
    in p_yeni_durum varchar(20)
)
begin declare v_oda int default 0; declare v_icerde int default 0;
declare exit handler for sqlexception 
begin
rollback;
resignal;
end;
if p_yeni_durum not in('bos', 'dolu', 'temizlikte', 'bakimda') then
signal sqlstate '45000' set message_text = 'gecersiz oda durumu.';
end if;
select count(*) into v_oda from oda where oda_id = p_oda_id;
if v_oda = 0 then signal sqlstate '45000' set message_text = 'oda bulunamadi.';
end if;
select count(*) into v_icerde from konaklama k
join rezervasyon r on r.rezervasyon_id = k.rezervasyon_id
where r.oda_id = p_oda_id and k.gercek_cikis is null;
if v_icerde > 0 and p_yeni_durum <> 'dolu' then
signal sqlstate '45000' set message_text = 'odada misafir var, durum degistirelemez.';
end if;
start transaction;
update oda set durum = p_yeni_durum where oda_id = p_oda_id;
commit;
select p_oda_id as oda_id, p_yeni_durum as yeni_durum;
END;
