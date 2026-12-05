DROP DATABASE IF EXISTS otel_db;
CREATE database otel_db;
USE otel_db;

CREATE TABLE OdaTipi ( 
    oda_tipi_id INT AUTO_INCREMENT PRIMARY KEY ,
    tip_ad VARCHAR(50) NOT NULL, 
    gecelik_fiyat DECIMAL(10,2) NOT NULL, 
    kapasite INT NOT NULL );

CREATE TABLE oda (
    oda_id int AUTO_INCREMENT primary key,
    oda_no VARCHAR(20) NOT NULL unique, 
    kat int NOT NULL,
    tip_id INT NOT NULL,
    durum ENUM('bos','dolu','temizlikte','bakimda') NOT NULL default 'bos',
    FOREIGN KEY(tip_id) REFERENCES odatipi(oda_tipi_id) );

CREATE TABLE SezonFiyati(
    sezon_id INT AUTO_INCREMENT PRIMARY KEY,
    oda_tipi_id INT NOT NULL,
    baslangic_tarihi DATE NOT NULL,
    bitis_tarihi DATE NOT NULL,
    gecelik_ucret DECIMAL(10,2) NOT NULL CHECK(gecelik_ucret>0.0),
    CHECK(bitis_tarihi>=bitis_tarihi),
    FOREIGN KEY (oda_tipi_id) REFERENCES odatipi(oda_tipi_id));

CREATE TABLE misafir (
    misafir_id INT AUTO_INCREMENT PRIMARY KEY ,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    tc VARCHAR(20) NOT NULL unique,
    telefon VARCHAR(20),
    email VARCHAR(100) NOT NULL UNIQUE,
    dogum_tarihi DATE
     );

CREATE TABLE personel (
    personel_id int AUTO_INCREMENT primary key,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    gorev ENUM('resepsiyon','kat_gorevlisi','yonetici') NOT NULL,
    ise_giris_tarihi DATE NOT NULL
    );

CREATE TABLE Kullanici(
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_adi VARCHAR(100) NOT NULL UNIQUE,
    sifre_hash VARCHAR(250) NOT NULL,
    rol ENUM('misafir','resepsiyon','yonetici') NOT NULL,
    misafir_id INT UNIQUE,
    personel_id INT UNIQUE,
    CHECK(
        (rol='misafir' AND misafir_id IS NOT NULL AND personel_id IS NULL)
        OR
        (rol<>'misafir' AND misafir_id IS NULL AND personel_id IS NOT NULL)),
    FOREIGN KEY (misafir_id) REFERENCES misafir(misafir_id),
    FOREIGN KEY (personel_id) REFERENCES personel(personel_id)
);

CREATE TABLE rezervasyon(
    rezervasyon_id int AUTO_INCREMENT primary key,
    oda_id INT NOT NULL,
    misafir_id int NOT NULL,
    giris_tarihi date NOT NULL,
    cikis_tarihi date NOT NULL,
    durum ENUM('beklemede','onayli','iptal','tamamlandi') NOT NULL default 'beklemede',
    CHECK(cikis_tarihi>cikis_tarihi),
    FOREIGN KEY(misafir_id)
    REFERENCES misafir(misafir_id),
    FOREIGN KEY(oda_id)
    REFERENCES oda(oda_id) );

CREATE TABLE Konaklama (
  konaklama_id INT AUTO_INCREMENT PRIMARY KEY,
  rezervasyon_id INT NOT NULL UNIQUE,
  gercek_giris DATETIME NOT NULL,
  gercek_cikis DATETIME,
  giris_personel_id INT NOT NULL,
  cikis_personel_id INT
);

CREATE TABLE Ekhizmet (
    hizmet_id int AUTO_INCREMENT primary key,
    ad VARCHAR(50) NOT NULL,
    birim_fiyat decimal(10,2) NOT NULL );

CREATE TABLE KonaklamaHizmeti (
  kayit_id INT AUTO_INCREMENT PRIMARY KEY,
  konaklama_id INT NOT NULL,
  hizmet_id INT NOT NULL,
  adet INT NOT NULL
  CHECK(adet>0),
  birim_fiyat DECIMAL(10,2) NOT NULL,
  tarih DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(konaklama_id) REFERENCES konaklama(konaklama_id),
  FOREIGN KEY(hizmet_id) REFERENCES ekhizmet(hizmet_id)
 );

CREATE TABLE odeme(
    odeme_id INT AUTO_INCREMENT PRIMARY KEY,
    konaklama_id int NOT NULL,
    tutar decimal(10,2) NOT NULL CHECK(tutar>0),
    odeme_tarihi date NOT NULL,
    odeme_turu ENUM('nakit','kart') NOT NULL,
    FOREIGN KEY(konaklama_id) 
    REFERENCES konaklama(konaklama_id) );

CREATE TABLE TemizlikKaydi(
    temizlik_id INT AUTO_INCREMENT PRIMARY KEY,
    oda_id INT NOT NULL,
    temizleyen_personel_id INT NOT NULL,
    temizleme_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    durum ENUM('temizlendi','temizlenmedi') NOT NULL DEFAULT 'temizlenmedi',
    FOREIGN KEY (oda_id) REFERENCES oda(oda_id),
    FOREIGN KEY (temizleyen_personel_id) REFERENCES personel(personel_id)
);

CREATE TABLE IslemLog(
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    tablo_adi VARCHAR(50) NOT NULL,
    islem ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    aciklama VARCHAR(200),
    tarih DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);


