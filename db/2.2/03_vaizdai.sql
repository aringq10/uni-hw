-- ============================================================================
-- 2.2. VIRTUALIOSIOS LENTELĖS (VIEW) IR MATERIALIZUOTA VIRTUALIOJI LENTELĖ
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1) Skrydžių su maršrutu, orlaiviu ir laisvų vietų skaičiumi vaizdas.
-- Modelio išvestinis atributas laisvos_vietos nėra saugomas bazinėse
-- lentelėse – jis apskaičiuojamas čia.
-- ----------------------------------------------------------------------------
CREATE VIEW v_skrydziai AS
SELECT
    s.id                AS skrydzio_id,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    s.lektuvo_id,
    l.vietu_skaicius,
    s.isvykimo_data,
    s.atvykimo_data,
    s.velavimas,
    l.vietu_skaicius - COUNT(b.kliento_id) AS laisvu_vietu
FROM
    skrydis     AS s
    JOIN marsrutas  AS m ON m.id = s.marsruto_id
    JOIN lektuvas   AS l ON l.id = s.lektuvo_id
    LEFT JOIN bilietas AS b ON b.skrydzio_id = s.id
GROUP BY
    s.id,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    s.lektuvo_id,
    l.vietu_skaicius,
    s.isvykimo_data,
    s.atvykimo_data,
    s.velavimas;

-- ----------------------------------------------------------------------------
-- 2) Klientų ir jų bilietų (skrydžių) vaizdas.
-- ----------------------------------------------------------------------------
CREATE VIEW v_klientu_skrydziai AS
SELECT
    k.id            AS kliento_id,
    k.el_pastas,
    b.skrydzio_id,
    b.vieta,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    s.isvykimo_data
FROM
    klientas    AS k
    JOIN bilietas   AS b ON b.kliento_id = k.id
    JOIN skrydis    AS s ON s.id = b.skrydzio_id
    JOIN marsrutas  AS m ON m.id = s.marsruto_id;

-- ----------------------------------------------------------------------------
-- 3) Bagažo suvestinė pagal skrydį ir likusi bagažo talpa.
-- ----------------------------------------------------------------------------
CREATE VIEW v_skrydzio_bagazas AS
SELECT
    s.id                    AS skrydzio_id,
    l.bagazo_talpa,
    COALESCE(SUM(bg.svoris), 0) AS bagazo_svoris,
    l.bagazo_talpa - COALESCE(SUM(bg.svoris), 0) AS likusi_bagazo_talpa
FROM
    skrydis     AS s
    JOIN lektuvas   AS l ON l.id = s.lektuvo_id
    LEFT JOIN bilietas AS b ON b.skrydzio_id = s.id
    LEFT JOIN bagazas  AS bg
        ON bg.skrydzio_id = b.skrydzio_id
       AND bg.kliento_id = b.kliento_id
GROUP BY
    s.id,
    l.bagazo_talpa;

-- ----------------------------------------------------------------------------
-- MATERIALIZUOTA VIRTUALIOJI LENTELĖ: skrydžių užimtumas.
-- Duomenų atnaujinimo sakinys yra faile
-- 06_materializuotos_atnaujinimas.sql.
-- ----------------------------------------------------------------------------
CREATE MATERIALIZED VIEW mv_skrydziu_uzimtumas AS
SELECT
    s.id                AS skrydzio_id,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    s.isvykimo_data,
    l.vietu_skaicius,
    COUNT(b.kliento_id) AS parduota_bilietu,
    l.vietu_skaicius - COUNT(b.kliento_id) AS laisvu_vietu
FROM
    skrydis     AS s
    JOIN marsrutas  AS m ON m.id = s.marsruto_id
    JOIN lektuvas   AS l ON l.id = s.lektuvo_id
    LEFT JOIN bilietas AS b ON b.skrydzio_id = s.id
GROUP BY
    s.id,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    s.isvykimo_data,
    l.vietu_skaicius;
