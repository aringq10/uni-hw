-- ============================================================================
-- 2.2. TESTINIAI DUOMENYS
-- ============================================================================
-- Dėmesio: TRUNCATE išvalo tik šio darbo lenteles. Tai leidžia failą saugiai
-- vykdyti pakartotinai ir užtikrina, kad GENERATED IDENTITY reikšmės vėl
-- prasidėtų nuo 1 (žemiau esančios užklausos remiasi id = 1, 2, 3).
-- ============================================================================

TRUNCATE TABLE bagazas, bilietas, skrydis, klientas, lektuvas, marsrutas
    RESTART IDENTITY CASCADE;

-- Maršrutai (id bus 1 ir 2)
INSERT INTO marsrutas (isvykimo_vieta, atvykimo_vieta) VALUES
    ('Vilnius', 'Londonas'),
    ('Kaunas',  'Berlynas');

-- Orlaiviai (id bus 1, 2, 3)
-- Trečiasis – mažas orlaivis, kurio bagažo talpa 100 kg. Jis reikalingas
-- bagažo trigerio testui: 40 + 40 kg jau užima 80 kg, o dar 30 kg viršytų talpą.
INSERT INTO lektuvas (vietu_skaicius, bagazo_talpa) VALUES
    (180, 2000.00),
    (100, 1200.00),
    (4,    100.00);

-- Klientai (id bus 1, 2, 3)
INSERT INTO klientas (el_pastas) VALUES
    ('jonas@example.com'),
    ('ona@example.com'),
    ('petras@example.com');

-- Skrydžiai (id bus 1, 2, 3).
-- Pirmam ir trečiam skrydžiui velavimas neįrašytas – turi suveikti DEFAULT 0.
INSERT INTO skrydis
    (lektuvo_id, marsruto_id, isvykimo_data, atvykimo_data)
VALUES
    (1, 1, '2026-01-10 10:00', '2026-01-10 12:00'),
    (2, 2, '2026-01-11 08:00', '2026-01-11 09:30'),
    (3, 1, '2026-01-12 14:00', '2026-01-12 15:00');

-- Antras skrydis vėlavo 15 minučių.
UPDATE skrydis
   SET velavimas = 15
 WHERE id = 2;

-- Bilietai
INSERT INTO bilietas (skrydzio_id, kliento_id, vieta) VALUES
    (1, 1, 10),
    (1, 2, 11),
    (2, 1, 5),
    (3, 3, 1);

-- Bagažas. Kiekvieno skrydžio suma neviršija orlaivio bagažo talpos.
INSERT INTO bagazas (skrydzio_id, kliento_id, tipas, svoris) VALUES
    (1, 1, 'rankinis',     8.00),
    (1, 1, 'registruotas', 20.00),
    (2, 1, 'rankinis',     7.00),
    (3, 3, 'rankinis',     40.00),
    (3, 3, 'registruotas', 40.00);
