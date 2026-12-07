drop database if exists otel_db;
create database otel_db;
use otel_db;
create table oda_tipi ( tip_id int AUTO_INCREMENT primary key ,
ad varchar(50) not null, gecelik_fiyat decimal(10,2) not null, 
kapasite int not null );
create table misafir ( misafir_id int AUTO_INCREMENT primary key ,
ad varchar(50) not null, soyad varchar(50) not null, tc_pasaport_no varchar(20) not null unique,
telefon varchar(20) , email varchar(100) );
create table oda ( oda_id int AUTO_INCREMENT primary key, oda_no varchar(20) not null unique, kat int not null, durum varchar(20) not null default 'bos',
tip_id int not null, foreign key(tip_id) references oda_tipi(tip_id) );
create table personel ( personel_id int AUTO_INCREMENT primary key, ad varchar(50) not null, soyad varchar(50) not null, gorev varchar(50) not null);
create table hizmet (hizmet_id int AUTO_INCREMENT primary key, ad varchar(50) not null, birim_fiyat decimal(10,2) not null );
create table rezervasyon( rezervasyon_id int AUTO_INCREMENT primary key, misafir_id int not null, personel_id int not null, giris_tarihi date not null,
cikis_tarihi date not null, durum varchar(20) not null default 'onayli',
foreign key(misafir_id) references misafir(misafir_id), foreign key(personel_id) references personel(personel_id) );
create table rezervasyon_oda (rezervasyon_id int not null, oda_id int not null, uygulanan_fiyat decimal(10,2) not null,
primary key(rezervasyon_id, oda_id),
foreign key(rezervasyon_id) references rezervasyon(rezervasyon_id),
foreign key(oda_id) references oda(oda_id) );
create table odeme(odeme_id int AUTO_INCREMENT primary key, rezervasyon_id int not null, tutar decimal(10,2) not null, odeme_tarihi date not null, yontem varchar(50) not null,
foreign key(rezervasyon_id) references rezervasyon(rezervasyon_id) );
create table hizmet_kullanım( kullanım_id int AUTO_INCREMENT primary key, rezervasyon_id int not null, hizmet_id int not null, adet int not null, tarih date not null, 
foreign key(rezervasyon_id) references rezervasyon(rezervasyon_id),
foreign key(hizmet_id) references hizmet(hizmet_id) );


