-- ----------------------------------------------------------------------------
-- 1) Skrydžių su maršrutu, orlaiviu ir laisvų vietų skaičiumi vaizdas.
-- ----------------------------------------------------------------------------
CREATE VIEW v_skrydziai AS
SELECT
    s.id AS skrydzio_id,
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
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8;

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
    s.id AS skrydzio_id,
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
GROUP BY 1, 2;

-- ----------------------------------------------------------------------------
-- MATERIALIZUOTA VIRTUALIOJI LENTELĖ: agreguota maršrutų statistika.
-- ----------------------------------------------------------------------------
CREATE MATERIALIZED VIEW mv_marsrutu_statistika AS
WITH skrydziai_agg AS (
    SELECT
        s.marsruto_id,
        COUNT(*)                              AS skrydziu_skaicius,
        SUM(l.vietu_skaicius)                 AS bendras_vietu_skaicius,
        ROUND(AVG(s.velavimas), 1)            AS vidutinis_velavimas
    FROM
        skrydis  AS s
        JOIN lektuvas AS l ON l.id = s.lektuvo_id
    GROUP BY s.marsruto_id
),
bilietai_agg AS (
    SELECT
        s.marsruto_id,
        COUNT(*) AS parduota_bilietu
    FROM
        bilietas AS b
        JOIN skrydis AS s ON s.id = b.skrydzio_id
    GROUP BY s.marsruto_id
),
bagazas_agg AS (
    SELECT
        s.marsruto_id,
        SUM(bg.svoris) AS bendras_bagazo_svoris
    FROM
        bagazas AS bg
        JOIN skrydis AS s ON s.id = bg.skrydzio_id
    GROUP BY s.marsruto_id
)
SELECT
    m.id                  AS marsruto_id,
    m.isvykimo_vieta,
    m.atvykimo_vieta,
    COALESCE(sk.skrydziu_skaicius, 0)      AS skrydziu_skaicius,
    COALESCE(sk.bendras_vietu_skaicius, 0) AS bendras_vietu_skaicius,
    COALESCE(bl.parduota_bilietu, 0)       AS parduota_bilietu,
    ROUND(
        100.0 * COALESCE(bl.parduota_bilietu, 0)
        / NULLIF(sk.bendras_vietu_skaicius, 0),
        1
    )                                      AS uzimtumas_proc,
    COALESCE(sk.vidutinis_velavimas, 0)    AS vidutinis_velavimas,
    COALESCE(bg.bendras_bagazo_svoris, 0)  AS bendras_bagazo_svoris
FROM
    marsrutas AS m
    LEFT JOIN skrydziai_agg AS sk ON sk.marsruto_id = m.id
    LEFT JOIN bilietai_agg  AS bl ON bl.marsruto_id = m.id
    LEFT JOIN bagazas_agg   AS bg ON bg.marsruto_id = m.id;
