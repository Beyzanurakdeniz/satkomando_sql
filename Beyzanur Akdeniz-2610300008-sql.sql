-- 1. VERÝTABANI OLUÞTURMA (SAT KOMANDO KURSU)
CREATE DATABASE SATKomandoDB;
GO

USE SATKomandoDB;
GO

-- 2. TABLO OLUÞTURMA

-- 1. Kursiyerler (Ana tablo)
CREATE TABLE Kursiyerler (
    SicilNo       VARCHAR(10)   NOT NULL,
    Ad            NVARCHAR(50)  NOT NULL,
    Soyad         NVARCHAR(50)  NOT NULL,
    Rutbe         NVARCHAR(40)  NOT NULL,
    DogumTarihi   DATE          NOT NULL,
    KanGrubu      VARCHAR(4)    NOT NULL,
    CONSTRAINT PK_Kursiyerler PRIMARY KEY (SicilNo),
    CONSTRAINT CK_Kursiyerler_KanGrubu
        CHECK (KanGrubu IN ('A+','A-','B+','B-','AB+','AB-','0+','0-'))
);

-- 2. Egitmenler (Ana tablo)
CREATE TABLE Egitmenler (
    SicilNo        VARCHAR(10)   NOT NULL,
    Ad             NVARCHAR(50)  NOT NULL,
    Soyad          NVARCHAR(50)  NOT NULL,
    Rutbe          NVARCHAR(40)  NOT NULL,
    UzmanlikAlani  NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_Egitmenler PRIMARY KEY (SicilNo)
);

-- 3. TechizatZimmetleri (Kursiyerler -> 1:N)
CREATE TABLE TechizatZimmetleri (
    ZimmetID         INT IDENTITY(1,1) NOT NULL,
    TechizatAdi      NVARCHAR(100)     NOT NULL,
    ZimmetTarihi     DATE              NOT NULL,
    TeslimDurumu     NVARCHAR(25)      NOT NULL,
    KursiyerSicilNo  VARCHAR(10)       NOT NULL,
    CONSTRAINT PK_TechizatZimmetleri PRIMARY KEY (ZimmetID),
    CONSTRAINT FK_TechizatZimmetleri_Kursiyerler
        FOREIGN KEY (KursiyerSicilNo) REFERENCES Kursiyerler(SicilNo),
    CONSTRAINT CK_TechizatZimmetleri_Durum
        CHECK (TeslimDurumu IN (N'Zimmetli', N'Teslim Edildi', N'Hasarlý', N'Kayýp'))
);

-- 4. EgitimSafhalari (Egitmenler -> 1:N)
CREATE TABLE EgitimSafhalari (
    SafhaID         INT IDENTITY(1,1) NOT NULL,
    SafhaAdi        NVARCHAR(100)     NOT NULL,
    ZorlukSeviyesi  NVARCHAR(20)      NOT NULL,
    GecmeNotu       DECIMAL(5,2)      NOT NULL,
    EgitmenSicilNo  VARCHAR(10)       NOT NULL,
    CONSTRAINT PK_EgitimSafhalari PRIMARY KEY (SafhaID),
    CONSTRAINT FK_EgitimSafhalari_Egitmenler
        FOREIGN KEY (EgitmenSicilNo) REFERENCES Egitmenler(SicilNo),
    CONSTRAINT CK_EgitimSafhalari_Zorluk
        CHECK (ZorlukSeviyesi IN (N'Düþük', N'Orta', N'Yüksek', N'Çok Yüksek')),
    CONSTRAINT CK_EgitimSafhalari_GecmeNotu
        CHECK (GecmeNotu BETWEEN 0 AND 100)
);

-- 5. KursKayitlari (Kursiyerler -> 1:N ve EgitimSafhalari -> 1:N)
CREATE TABLE KursKayitlari (
    KayitID          INT IDENTITY(1,1) NOT NULL,
    KursiyerSicilNo  VARCHAR(10)       NOT NULL,
    SafhaID          INT               NOT NULL,
    BaslangicTarihi  DATE              NOT NULL,
    BitisTarihi      DATE              NULL,
    Durum            NVARCHAR(25)      NOT NULL,
    CONSTRAINT PK_KursKayitlari PRIMARY KEY (KayitID),
    CONSTRAINT FK_KursKayitlari_Kursiyerler
        FOREIGN KEY (KursiyerSicilNo) REFERENCES Kursiyerler(SicilNo),
    CONSTRAINT FK_KursKayitlari_EgitimSafhalari
        FOREIGN KEY (SafhaID) REFERENCES EgitimSafhalari(SafhaID),
    CONSTRAINT CK_KursKayitlari_Durum
        CHECK (Durum IN (N'Devam Ediyor', N'Tamamlandý', N'Baþarýsýz')),
    CONSTRAINT CK_KursKayitlari_Tarih
        CHECK (BitisTarihi IS NULL OR BitisTarihi >= BaslangicTarihi)
);

-- 6. Degerlendirmeler (KursKayitlari -> 1:1)
CREATE TABLE Degerlendirmeler (
    KayitID              INT          NOT NULL,
    FizikiParkurPuani    DECIMAL(5,2) NOT NULL,
    AtisPuani            DECIMAL(5,2) NOT NULL,
    SualtiPuani          DECIMAL(5,2) NOT NULL,
    DegerlendirmeTarihi  DATE         NOT NULL,
    CONSTRAINT PK_Degerlendirmeler PRIMARY KEY (KayitID),
    CONSTRAINT FK_Degerlendirmeler_KursKayitlari
        FOREIGN KEY (KayitID) REFERENCES KursKayitlari(KayitID),
    CONSTRAINT CK_Degerlendirmeler_Fiziki CHECK (FizikiParkurPuani BETWEEN 0 AND 100),
    CONSTRAINT CK_Degerlendirmeler_Atis   CHECK (AtisPuani BETWEEN 0 AND 100),
    CONSTRAINT CK_Degerlendirmeler_Sualti CHECK (SualtiPuani BETWEEN 0 AND 100)
);
GO

-- 3. VERÝ GÝRÝÞÝ (SAT KOMANDO KURSU)

-- Kursiyerler (12 kayýt)
INSERT INTO Kursiyerler (SicilNo, Ad, Soyad, Rutbe, DogumTarihi, KanGrubu) VALUES
('KRS001', N'Ahmet',   N'Yýlmaz',   N'Teðmen',                  '1999-03-14', 'A+'),
('KRS002', N'Mehmet',  N'Kaya',     N'Astsubay Çavuþ',          '2000-07-22', '0+'),
('KRS003', N'Mustafa', N'Demir',    N'Üsteðmen',                '1997-11-05', 'B+'),
('KRS004', N'Emre',    N'Þahin',    N'Astsubay Kýdemli Çavuþ',  '1998-01-19', 'AB+'),
('KRS005', N'Burak',   N'Çelik',    N'Teðmen',                  '1999-09-30', 'A-'),
('KRS006', N'Kerem',   N'Arslan',   N'Astsubay Çavuþ',          '2001-04-12', '0-'),
('KRS007', N'Oðuz',    N'Yýldýrým', N'Üsteðmen',                '1996-12-08', 'B-'),
('KRS008', N'Serkan',  N'Öztürk',   N'Uzman Çavuþ',             '1998-06-25', 'A+'),
('KRS009', N'Yusuf',   N'Aydýn',    N'Teðmen',                  '2000-02-17', '0+'),
('KRS010', N'Furkan',  N'Koç',      N'Astsubay Çavuþ',          '2001-08-03', 'B+'),
('KRS011', N'Hakan',   N'Aksoy',    N'Üsteðmen',                '1997-05-29', 'AB-'),
('KRS012', N'Alper',   N'Erdoðan',  N'Teðmen',                  '1999-10-11', '0+');

-- Egitmenler (12 kayýt)
INSERT INTO Egitmenler (SicilNo, Ad, Soyad, Rutbe, UzmanlikAlani) VALUES
('EGT001', N'Selim',  N'Karahan',  N'Yüzbaþý',                  N'Sualtý Ýntikal ve Dalýþ'),
('EGT002', N'Murat',  N'Turan',    N'Binbaþý',                  N'Atýþ ve Keskin Niþancýlýk'),
('EGT003', N'Kemal',  N'Polat',    N'Astsubay Kýdemli Baþçavuþ', N'Fiziki Þartlandýrma ve Parkur'),
('EGT004', N'Cem',    N'Güneþ',    N'Üsteðmen',                 N'Yakýn Muharebe'),
('EGT005', N'Orhan',  N'Bozkurt',  N'Yüzbaþý',                  N'Gemi Bordalama ve Kurtarma'),
('EGT006', N'Tarýk',  N'Korkmaz',  N'Astsubay Baþçavuþ',        N'Gece Ýntikali ve Sýzma'),
('EGT007', N'Uður',   N'Aktaþ',    N'Yüzbaþý',                  N'Patlayýcý ve Tahrip'),
('EGT008', N'Volkan', N'Özdemir',  N'Binbaþý',                  N'Meskun Mahal Harekatý'),
('EGT009', N'Deniz',  N'Kýlýç',    N'Üsteðmen',                 N'Taktik Ýlk Yardým'),
('EGT010', N'Sinan',  N'Avcý',     N'Astsubay Baþçavuþ',        N'Harita ve Deniz Seyri'),
('EGT011', N'Bülent', N'Yalçýn',   N'Yüzbaþý',                  N'Paraþüt ve Hava Ýndirme'),
('EGT012', N'Erkan',  N'Kurt',     N'Astsubay Kýdemli Baþçavuþ', N'Cehennem Haftasý ve Dayanýklýlýk');

-- TechizatZimmetleri (12 kayýt)
INSERT INTO TechizatZimmetleri (TechizatAdi, ZimmetTarihi, TeslimDurumu, KursiyerSicilNo) VALUES
(N'Kapalý Devre Solunum Cihazý', '2026-09-01', N'Zimmetli',      'KRS001'),
(N'MPT-76 Piyade Tüfeði',        '2026-09-01', N'Zimmetli',      'KRS001'),
(N'Dalýþ Regülatörü',            '2026-09-02', N'Zimmetli',      'KRS002'),
(N'Taktik Dalýþ Bilgisayarý',    '2026-09-03', N'Zimmetli',      'KRS003'),
(N'Gece Görüþ Gözlüðü',          '2026-09-05', N'Teslim Edildi', 'KRS004'),
(N'Dalýþ Maskesi ve Palet Seti', '2026-09-06', N'Zimmetli',      'KRS005'),
(N'Balistik Kask',               '2026-09-07', N'Zimmetli',      'KRS006'),
(N'Lazer Mesafe Ölçer',          '2026-09-10', N'Hasarlý',       'KRS007'),
(N'Su Geçirmez Taktik Telsiz',   '2026-09-12', N'Zimmetli',      'KRS008'),
(N'Hücum Yeleði',                '2026-09-14', N'Teslim Edildi', 'KRS009'),
(N'GPS ve Deniz Seyir Cihazý',   '2026-09-15', N'Zimmetli',      'KRS010'),
(N'Su Geçirmez Taktik Fener',    '2026-09-18', N'Zimmetli',      'KRS011');

-- EgitimSafhalari (12 kayýt)
INSERT INTO EgitimSafhalari (SafhaAdi, ZorlukSeviyesi, GecmeNotu, EgitmenSicilNo) VALUES
(N'Temel Fiziki Þartlandýrma',     N'Orta',       70, 'EGT003'),
(N'Sualtý Ýntikal ve Dalýþ',       N'Çok Yüksek', 80, 'EGT001'),
(N'Cehennem Haftasý',              N'Çok Yüksek', 85, 'EGT012'),
(N'Ýleri Atýþ ve Keskin Niþan',    N'Yüksek',     75, 'EGT002'),
(N'Gemi Bordalama ve Kurtarma',    N'Yüksek',     75, 'EGT005'),
(N'Meskun Mahal Harekatý',         N'Çok Yüksek', 80, 'EGT008'),
(N'Patlayýcý ve Tahrip Eðitimi',   N'Yüksek',     75, 'EGT007'),
(N'Gece Ýntikali ve Sýzma',        N'Yüksek',     75, 'EGT006'),
(N'Harita ve Deniz Seyri',         N'Düþük',      65, 'EGT010'),
(N'Yakýn Muharebe',                N'Orta',       70, 'EGT004'),
(N'Paraþüt ve Hava Ýndirme',       N'Çok Yüksek', 80, 'EGT001'),
(N'Taktik Ýlk Yardým ve Kurtarma', N'Orta',       70, 'EGT002');

-- KursKayitlari (14 kayýt)
INSERT INTO KursKayitlari (KursiyerSicilNo, SafhaID, BaslangicTarihi, BitisTarihi, Durum) VALUES
('KRS001', 1,  '2026-09-01', '2026-09-15', N'Tamamlandý'),
('KRS001', 2,  '2026-09-16', '2026-10-05', N'Tamamlandý'),
('KRS002', 1,  '2026-09-01', '2026-09-15', N'Tamamlandý'),
('KRS003', 3,  '2026-09-05', '2026-09-12', N'Tamamlandý'),
('KRS004', 4,  '2026-09-10', '2026-09-25', N'Baþarýsýz'),
('KRS005', 2,  '2026-09-12', '2026-10-02', N'Tamamlandý'),
('KRS006', 5,  '2026-09-15', '2026-09-27', N'Tamamlandý'),
('KRS007', 6,  '2026-09-20', '2026-10-10', N'Tamamlandý'),
('KRS008', 7,  '2026-10-01', '2026-10-20', N'Tamamlandý'),
('KRS009', 8,  '2026-10-05', '2026-10-25', N'Baþarýsýz'),
('KRS010', 9,  '2026-10-10', '2026-10-22', N'Tamamlandý'),
('KRS011', 10, '2026-10-15', '2026-10-30', N'Tamamlandý'),
('KRS012', 11, '2026-12-08', NULL,         N'Devam Ediyor'),
('KRS002', 12, '2026-12-14', NULL,         N'Devam Ediyor');

-- Degerlendirmeler (12 kayýt - KayitID 1..12 ile 1:1 eþleþir)
INSERT INTO Degerlendirmeler (KayitID, FizikiParkurPuani, AtisPuani, SualtiPuani, DegerlendirmeTarihi) VALUES
(1,  88, 82, 79, '2026-09-16'),
(2,  91, 86, 94, '2026-10-06'),
(3,  79, 74, 72, '2026-09-16'),
(4,  92, 87, 89, '2026-09-13'),
(5,  64, 58, 62, '2026-09-26'),
(6,  84, 81, 90, '2026-10-03'),
(7,  78, 80, 76, '2026-09-28'),
(8,  86, 89, 82, '2026-10-11'),
(9,  82, 79, 77, '2026-10-21'),
(10, 68, 61, 65, '2026-10-26'),
(11, 76, 72, 74, '2026-10-23'),
(12, 81, 77, 75, '2026-10-31');
GO

-- 4. SQL SORGULARI

-- Basit ve Koþullu Sorgular
-- Tüm kursiyerleri listeleme
SELECT * FROM Kursiyerler;

-- Zorluk seviyesi yüksek/çok yüksek ve geçme notu 75 ve üzeri olan safhalar
SELECT SafhaAdi, ZorlukSeviyesi, GecmeNotu
FROM EgitimSafhalari
WHERE ZorlukSeviyesi IN (N'Yüksek', N'Çok Yüksek')
  AND GecmeNotu >= 75
ORDER BY GecmeNotu DESC;

-- Birden Fazla Tabloya Dayalý Sorgular (JOIN)
-- Kursiyerlerin katýldýðý safha, safhanýn eðitmeni ve deðerlendirme puanlarý
SELECT
    k.SicilNo,
    k.Ad + ' ' + k.Soyad AS Kursiyer,
    s.SafhaAdi,
    e.Ad + ' ' + e.Soyad AS Egitmen,
    kk.Durum,
    d.FizikiParkurPuani,
    d.AtisPuani,
    d.SualtiPuani
FROM KursKayitlari kk
INNER JOIN Kursiyerler k      ON kk.KursiyerSicilNo = k.SicilNo
INNER JOIN EgitimSafhalari s  ON kk.SafhaID = s.SafhaID
INNER JOIN Egitmenler e       ON s.EgitmenSicilNo = e.SicilNo
LEFT  JOIN Degerlendirmeler d ON kk.KayitID = d.KayitID
ORDER BY kk.KayitID;

-- Zimmet almamýþ kursiyerler (KRS012) dahil tüm kursiyerlerin teçhizatlarý
SELECT k.SicilNo, k.Ad, k.Soyad, z.TechizatAdi, z.TeslimDurumu
FROM Kursiyerler k
LEFT JOIN TechizatZimmetleri z ON k.SicilNo = z.KursiyerSicilNo;

-- Gruplama ve Toplama Fonksiyonlarý (COUNT, SUM, GROUP BY, HAVING)
-- Birden fazla safha yöneten eðitmenler (EGT001 ve EGT002 gelmeli)
SELECT
    e.SicilNo,
    e.Ad + ' ' + e.Soyad AS Egitmen,
    COUNT(s.SafhaID) AS YonetilenSafhaSayisi
FROM Egitmenler e
INNER JOIN EgitimSafhalari s ON e.SicilNo = s.EgitmenSicilNo
GROUP BY e.SicilNo, e.Ad, e.Soyad
HAVING COUNT(s.SafhaID) > 1;

-- Kursiyer bazýnda deðerlendirme sayýsý ve toplam puan
SELECT
    k.SicilNo,
    k.Ad + ' ' + k.Soyad AS Kursiyer,
    COUNT(d.KayitID) AS DegerlendirmeSayisi,
    SUM(d.FizikiParkurPuani + d.AtisPuani + d.SualtiPuani) AS ToplamPuan
FROM Kursiyerler k
INNER JOIN KursKayitlari kk   ON k.SicilNo = kk.KursiyerSicilNo
INNER JOIN Degerlendirmeler d ON kk.KayitID = d.KayitID
GROUP BY k.SicilNo, k.Ad, k.Soyad
ORDER BY ToplamPuan DESC;

-- Alt Sorgu (Subquery)
-- Ortalama atýþ puanýnýn üzerinde puan alan kursiyerler
SELECT k.SicilNo, k.Ad, k.Soyad, d.AtisPuani
FROM Degerlendirmeler d
INNER JOIN KursKayitlari kk ON d.KayitID = kk.KayitID
INNER JOIN Kursiyerler k    ON kk.KursiyerSicilNo = k.SicilNo
WHERE d.AtisPuani > (SELECT AVG(AtisPuani) FROM Degerlendirmeler)
ORDER BY d.AtisPuani DESC;

-- Veri Güncelleme ve Silme (UPDATE ve DELETE)
-- ZimmetID = 8 (Hasarlý) kaydýný Teslim Edildi olarak güncelleme
UPDATE TechizatZimmetleri
SET TeslimDurumu = N'Teslim Edildi'
WHERE ZimmetID = 8;

-- ZimmetID = 12 kaydýný silme
DELETE FROM TechizatZimmetleri
WHERE ZimmetID = 12;

-- Deðiþiklikleri doðrulamak için kontrol sorgusu (11 satýr dönmeli)
SELECT * FROM TechizatZimmetleri;

-- 5. DAHÝLÝ FONKSÝYONLAR 

-- String Fonksiyonlarý: CONCAT, LEFT, UPPER
-- Eðitmenlerin büyük harfli ad-soyadlarýný, baþ harflerini ve uzmanlýk kýsaltmasýný listeleme
SELECT
    SicilNo,
    UPPER(CONCAT(Ad, ' ', Soyad)) AS BuyukAdSoyad,
    CONCAT(LEFT(Ad, 1), '.', LEFT(Soyad, 1), '.') AS BasHarfler,
    LEFT(UzmanlikAlani, 15) AS UzmanlikKisaltma
FROM Egitmenler;

-- Tarih Fonksiyonlarý: GETDATE(), DATEDIFF
-- Kursiyerlerin yaklaþýk yaþýný ve zimmetli teçhizatlarýn kaç gündür zimmette olduðunu hesaplama
SELECT
    k.SicilNo,
    CONCAT(k.Ad, ' ', k.Soyad) AS Kursiyer,
    DATEDIFF(YEAR, k.DogumTarihi, GETDATE()) AS YaklasikYas,
    z.TechizatAdi,
    z.ZimmetTarihi,
    DATEDIFF(DAY, z.ZimmetTarihi, GETDATE()) AS GecenGunSayisi
FROM Kursiyerler k
INNER JOIN TechizatZimmetleri z ON k.SicilNo = z.KursiyerSicilNo;

-- Her kurs kaydýnýn kaç gün sürdüðünü hesaplama (devam edenlerde bugüne kadar)
SELECT
    kk.KayitID,
    s.SafhaAdi,
    kk.BaslangicTarihi,
    ISNULL(kk.BitisTarihi, CAST(GETDATE() AS DATE)) AS HesaplananBitis,
    DATEDIFF(DAY, kk.BaslangicTarihi, ISNULL(kk.BitisTarihi, CAST(GETDATE() AS DATE))) AS GecenGun
FROM KursKayitlari kk
INNER JOIN EgitimSafhalari s ON kk.SafhaID = s.SafhaID;

-- Matematik / Toplama Fonksiyonlarý: AVG, SUM, COUNT
-- Deðerlendirmeler tablosundaki puan istatistikleri
SELECT
    COUNT(*) AS ToplamDegerlendirme,
    SUM(FizikiParkurPuani + AtisPuani + SualtiPuani) AS GenelToplamPuan,
    CAST(AVG(FizikiParkurPuani) AS DECIMAL(5,2)) AS OrtFiziki,
    CAST(AVG(AtisPuani) AS DECIMAL(5,2))         AS OrtAtis,
    CAST(AVG(SualtiPuani) AS DECIMAL(5,2))       AS OrtSualti,
    CAST(AVG((FizikiParkurPuani + AtisPuani + SualtiPuani) / 3.0) AS DECIMAL(5,2)) AS GenelOrtalama
FROM Degerlendirmeler;

-- Toplam kursiyer ve eðitmen sayýlarýnýn COUNT ile hesabý
SELECT
    (SELECT COUNT(*) FROM Kursiyerler) AS KursiyerSayisi,
    (SELECT COUNT(*) FROM Egitmenler)  AS EgitmenSayisi;

-- 6. ÝLERÝ DÜZEY GÖREVLER

-- Index Kullanýmý
-- Soyad aramalarýný ve zimmet-kursiyer JOIN iþlemlerini hýzlandýrmak için
CREATE NONCLUSTERED INDEX IX_Kursiyerler_Soyad
    ON Kursiyerler(Soyad);

CREATE NONCLUSTERED INDEX IX_TechizatZimmetleri_KursiyerSicilNo
    ON TechizatZimmetleri(KursiyerSicilNo);
GO

-- Stored Procedure: Yeni Kurs Kaydý Ekleme
CREATE OR ALTER PROCEDURE sp_YeniKursKaydiEkle
    @KursiyerSicilNo  VARCHAR(10),
    @SafhaID          INT,
    @BaslangicTarihi  DATE,
    @BitisTarihi      DATE = NULL,
    @Durum            NVARCHAR(25) = N'Devam Ediyor'
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Kursiyerler WHERE SicilNo = @KursiyerSicilNo)
    BEGIN
        RAISERROR(N'Belirtilen sicil numarasýna ait kursiyer bulunamadý.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM EgitimSafhalari WHERE SafhaID = @SafhaID)
    BEGIN
        RAISERROR(N'Belirtilen eðitim safhasý bulunamadý.', 16, 1);
        RETURN;
    END

    INSERT INTO KursKayitlari (KursiyerSicilNo, SafhaID, BaslangicTarihi, BitisTarihi, Durum)
    VALUES (@KursiyerSicilNo, @SafhaID, @BaslangicTarihi, @BitisTarihi, @Durum);

    SELECT SCOPE_IDENTITY() AS EklenenKayitID;
END;
GO

-- Trigger: Kurs kaydý silindiðinde baðlý deðerlendirmeyi otomatik silme
-- Foreign Key kýsýtý önce devreye girdiði için INSTEAD OF DELETE kullanýldý.
CREATE OR ALTER TRIGGER trg_KursKaydiSilindigindeDegerlendirmeSil
ON KursKayitlari
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM Degerlendirmeler
    WHERE KayitID IN (SELECT KayitID FROM deleted);

    DELETE FROM KursKayitlari
    WHERE KayitID IN (SELECT KayitID FROM deleted);
END;
GO

-- Test ve Kontrol Komutlarý
-- Index kontrolü
EXEC sp_helpindex 'Kursiyerler';
EXEC sp_helpindex 'TechizatZimmetleri';

-- Stored Procedure testi (sýfýrdan çalýþtýrýldýðýnda EklenenKayitID = 15 döner)
EXEC sp_YeniKursKaydiEkle
    @KursiyerSicilNo = 'KRS003',
    @SafhaID = 2,
    @BaslangicTarihi = '2026-12-20',
    @BitisTarihi = NULL,
    @Durum = N'Devam Ediyor';

-- Trigger testi: Önce 15 numaralý kayda deðerlendirme ekle, sonra ana kaydý sil
INSERT INTO Degerlendirmeler (KayitID, FizikiParkurPuani, AtisPuani, SualtiPuani, DegerlendirmeTarihi)
VALUES (15, 80, 82, 78, '2026-12-22');

DELETE FROM KursKayitlari WHERE KayitID = 15;

-- Ýki tablodan da silindiðini doðrulama (0 satýr dönmeli)
SELECT * FROM KursKayitlari    WHERE KayitID = 15;
SELECT * FROM Degerlendirmeler WHERE KayitID = 15;
GO