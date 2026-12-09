-- ============================================================================
-- 2.2. VISŲ KŪRIMO SAKINIŲ PALEIDIMAS IŠ EILĖS
-- ============================================================================
-- Vykdymas (iš 2.2 katalogo):
--     psql -h pgsql2.mif -d studentu -f 00_viskas.sql
--
-- Jei asmeninė schema nėra numatytoje search_path (dažniausiai yra, nes
-- prisijungiama asmeniniu MIF vartotoju), prieš failo vykdymą įrašykite:
--     SET search_path TO <asmeninis_mif_vartotojas>;
--
-- Po šio failo paleiskite 07_testai.sql, o pasibaigę – 08_trynimas.sql.
-- ============================================================================

\set ON_ERROR_STOP on

\echo 'Vykdoma: 01_lenteles.sql'
\i 01_lenteles.sql

\echo 'Vykdoma: 02_indeksai.sql'
\i 02_indeksai.sql

\echo 'Vykdoma: 03_vaizdai.sql'
\i 03_vaizdai.sql

\echo 'Vykdoma: 04_trigeriai.sql'
\i 04_trigeriai.sql

\echo 'Vykdoma: 05_duomenys.sql'
\i 05_duomenys.sql

\echo 'Vykdoma: 06_materializuotos_atnaujinimas.sql'
\i 06_materializuotos_atnaujinimas.sql

\echo 'Sukurta. Toliau paleiskite: \\i 07_testai.sql'
