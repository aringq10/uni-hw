-- ============================================================================
-- 2.2. TESTAI: AR APRIBOJIMAI, INDEKSAI, VAIZDAI IR TRIGERIAI VEIKIA
-- ============================================================================
-- Vykdyti po 01-06 failų. Failas suderinamas su psql ON_ERROR_STOP=1:
-- neigiami testai gaudomi PL/pgSQL išimčių blokuose, todėl sėkmingai
-- suveikęs apribojimas spausdina NOTICE "OK", o ne nutraukia failo.
--
-- Jei kuris nors testas NEPAVYKSTA, DO blokas iškelia nekontroliuojamą
-- išimtį ir psql su ON_ERROR_STOP=1 sustoja. Tai sąmoninga.
-- ============================================================================

\echo '--- 1. KATALOGO PATIKRINIMAI ---'

\echo 'Dabartinė schema (turi būti asmeninė MIF schema, ne public):'
SELECT current_user, current_schema();

\echo 'Lentelės asmeninėje schemoje:'
SELECT table_name
FROM information_schema.tables
WHERE table_schema = current_schema()
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

\echo 'Automatiškai generuojami tapatumo požymiai (IDENTITY):'
SELECT table_name, column_name, identity_generation
FROM information_schema.columns
WHERE table_schema = current_schema()
  AND is_identity = 'YES'
ORDER BY table_name;

\echo 'Numatytosios reikšmės:'
SELECT table_name, column_name, column_default
FROM information_schema.columns
WHERE table_schema = current_schema()
  AND (
        (table_name = 'skrydis' AND column_name = 'velavimas')
     OR (table_name = 'bagazas' AND column_name = 'tipas')
      )
ORDER BY table_name, column_name;

\echo 'Indeksai (įskaitant UNIQUE apribojimų sukurtus indeksus):'
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = current_schema()
  AND indexname IN (
        'marsrutas_kryptis_uk',
        'klientas_el_pastas_uk',
        'skrydis_isvykimo_data_idx',
        'bilietas_klientas_idx'
      )
ORDER BY indexname;

\echo 'Virtualiosios lentelės (VIEW):'
SELECT table_name
FROM information_schema.views
WHERE table_schema = current_schema()
ORDER BY table_name;

\echo 'Materializuotos virtualiosios lentelės:'
SELECT matviewname
FROM pg_matviews
WHERE schemaname = current_schema()
ORDER BY matviewname;

\echo 'Trigeriai:'
SELECT event_object_table, trigger_name, action_timing, event_manipulation
FROM information_schema.triggers
WHERE trigger_schema = current_schema()
ORDER BY event_object_table, trigger_name, event_manipulation;

\echo ''
\echo '--- 2. TEIGIAMI TESTAI (duomenys ir vaizdai) ---'

\echo 'Skrydžių vaizdas su laisvomis vietomis:'
SELECT * FROM v_skrydziai ORDER BY skrydzio_id;

\echo 'Klientų bilietų vaizdas:'
SELECT * FROM v_klientu_skrydziai ORDER BY kliento_id, skrydzio_id;

\echo 'Bagažo suvestinė pagal skrydį:'
SELECT * FROM v_skrydzio_bagazas ORDER BY skrydzio_id;

\echo 'Materializuotos lentelės turinys:'
REFRESH MATERIALIZED VIEW mv_skrydziu_uzimtumas;
SELECT * FROM mv_skrydziu_uzimtumas ORDER BY skrydzio_id;

\echo 'Numatytosios reikšmės funkciniame teste (velavimas turi būti 0):'
BEGIN;
INSERT INTO skrydis (lektuvo_id, marsruto_id, isvykimo_data, atvykimo_data)
VALUES (2, 2, '2026-03-01 10:00', '2026-03-01 11:00')
RETURNING id, velavimas;
ROLLBACK;

\echo 'Numatytoji bagažo tipo reikšmė (turi būti rankinis):'
BEGIN;
INSERT INTO bagazas (skrydzio_id, kliento_id, svoris)
VALUES (1, 2, 5.00)
RETURNING skrydzio_id, kliento_id, tipas, svoris;
ROLLBACK;

\echo 'Automatiškai sugeneruotas kliento id:'
BEGIN;
INSERT INTO klientas (el_pastas)
VALUES ('naujas.klientas@example.com')
RETURNING id, el_pastas;
ROLLBACK;

\echo 'Bagažo trigeris UPDATE metu senos eilutės į sumą neįskaito (40 -> 30 turi praeiti):'
BEGIN;
UPDATE bagazas
   SET svoris = 30.00
 WHERE skrydzio_id = 3
   AND kliento_id = 3
   AND tipas = 'registruotas';
SELECT skrydzio_id, kliento_id, tipas, svoris
FROM bagazas
WHERE skrydzio_id = 3
ORDER BY tipas, svoris;
ROLLBACK;

\echo ''
\echo '--- 3. NEIGIAMI TESTAI (turi suveikti apribojimai / trigeriai) ---'

-- Pirminis raktas -----------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bilietas (skrydzio_id, kliento_id, vieta)
        VALUES (1, 1, 12);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bilietas_pk neveikia';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK: bilietas_pk (dublikatas) užblokuotas';
    END;
END $$;

-- Išorinis raktas -----------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO skrydis (lektuvo_id, marsruto_id, isvykimo_data, atvykimo_data)
        VALUES (999, 1, '2026-04-01 10:00', '2026-04-01 11:00');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: skrydis_lektuvas_fk neveikia';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK: skrydis_lektuvas_fk (neegzistuojantis lėktuvas) užblokuotas';
    END;
END $$;

-- NOT NULL -------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO klientas (el_pastas) VALUES (NULL);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: klientas.el_pastas NOT NULL neveikia';
    EXCEPTION WHEN not_null_violation THEN
        RAISE NOTICE 'OK: klientas.el_pastas NOT NULL užblokuotas';
    END;
END $$;

-- CHECK: palyginimas > ------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO lektuvas (vietu_skaicius, bagazo_talpa) VALUES (0, 100);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: lektuvas_vietu_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: lektuvas_vietu_ck (vietu_skaicius > 0) užblokuotas';
    END;
END $$;

-- CHECK: LIKE ----------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO klientas (el_pastas) VALUES ('neteisingas-el-pastas');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: klientas_el_pastas_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: klientas_el_pastas_ck (LIKE) užblokuotas';
    END;
END $$;

-- CHECK: IN ------------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bagazas (skrydzio_id, kliento_id, tipas, svoris)
        VALUES (1, 1, 'nezinomas', 1.00);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bagazas_tipas_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: bagazas_tipas_ck (IN) užblokuotas';
    END;
END $$;

-- CHECK: BETWEEN -------------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bagazas (skrydzio_id, kliento_id, tipas, svoris)
        VALUES (1, 1, 'rankinis', 51.00);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bagazas_svoris_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: bagazas_svoris_ck (BETWEEN 0.01 AND 50) užblokuotas';
    END;
END $$;

-- CHECK: laiko palyginimas ---------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO skrydis (lektuvo_id, marsruto_id, isvykimo_data, atvykimo_data)
        VALUES (1, 1, '2026-04-02 12:00', '2026-04-02 11:00');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: skrydis_laiko_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: skrydis_laiko_ck (atvykimas > išvykimas) užblokuotas';
    END;
END $$;

-- CHECK: vieta > 0 -----------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bilietas (skrydzio_id, kliento_id, vieta)
        VALUES (1, 3, 0);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bilietas_vieta_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: bilietas_vieta_ck (vieta > 0) užblokuotas';
    END;
END $$;

-- CHECK: maršruto vietos skiriasi --------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO marsrutas (isvykimo_vieta, atvykimo_vieta)
        VALUES ('Vilnius', 'Vilnius');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: marsrutas_skirtingos_vietos_ck neveikia';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: marsrutas_skirtingos_vietos_ck užblokuotas';
    END;
END $$;

-- UNIQUE: maršrutas ---------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO marsrutas (isvykimo_vieta, atvykimo_vieta)
        VALUES ('Vilnius', 'Londonas');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: marsrutas_kryptis_uk neveikia';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK: marsrutas_kryptis_uk (unikalus maršrutas) užblokuotas';
    END;
END $$;

-- UNIQUE: el. paštas ---------------------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO klientas (el_pastas) VALUES ('jonas@example.com');
        RAISE EXCEPTION 'TESTAS NEPAVYKO: klientas_el_pastas_uk neveikia';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK: klientas_el_pastas_uk (unikalus el. paštas) užblokuotas';
    END;
END $$;

-- UNIQUE: viena vieta skrydyje -----------------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bilietas (skrydzio_id, kliento_id, vieta)
        VALUES (1, 3, 10);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bilietas_skrydis_vieta_uk neveikia';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK: bilietas_skrydis_vieta_uk (vieta jau užimta) užblokuotas';
    END;
END $$;

-- TRIGERIS 1: vieta viršija orlaivio talpą ------------------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bilietas (skrydzio_id, kliento_id, vieta)
        VALUES (1, 3, 181);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bilietas_vieta_biu neveikia';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK: bilietas_vieta_biu (vieta > 180) užblokuotas';
    END;
END $$;

-- TRIGERIS 1: to paties apribojimo patikrinimas UPDATE metu -------------------------
DO $$
BEGIN
    BEGIN
        UPDATE bilietas
           SET vieta = 181
         WHERE skrydzio_id = 1
           AND kliento_id = 1;
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bilietas_vieta_biu UPDATE neveikia';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK: bilietas_vieta_biu (UPDATE vieta > 180) užblokuotas';
    END;
END $$;

-- TRIGERIS 2: bendras bagažo svoris viršija talpą ----------------------------------
DO $$
BEGIN
    BEGIN
        INSERT INTO bagazas (skrydzio_id, kliento_id, tipas, svoris)
        VALUES (3, 3, 'rankinis', 30.00);
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bagazas_svoris_biu neveikia';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK: bagazas_svoris_biu (80 + 30 > 100) užblokuotas';
    END;
END $$;

-- TRIGERIS 2: to paties apribojimo patikrinimas UPDATE metu -------------------------
DO $$
BEGIN
    BEGIN
        UPDATE bagazas
           SET svoris = 70.00
         WHERE skrydzio_id = 3
           AND kliento_id = 3
           AND tipas = 'registruotas';
        RAISE EXCEPTION 'TESTAS NEPAVYKO: bagazas_svoris_biu UPDATE neveikia';
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'OK: bagazas_svoris_biu (UPDATE 40 -> 70 viršija 100) užblokuotas';
    END;
END $$;

\echo ''
\echo '--- VISI TESTAI BAIGTI ---'
