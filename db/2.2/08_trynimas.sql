-- ============================================================================
-- 2.2. VISŲ SUKURTŲ OBJEKTŲ IŠTRYNIMAS
-- ============================================================================
-- Vykdyti pasibaigus atsiskaitymui arba prieš pakartotinį 01-06 paleidimą.
-- ============================================================================

-- Vaizdai ir materializuota lentelė priklauso nuo lentelių, todėl trinami pirmi.
DROP MATERIALIZED VIEW IF EXISTS mv_skrydziu_uzimtumas;
DROP VIEW IF EXISTS v_skrydzio_bagazas;
DROP VIEW IF EXISTS v_klientu_skrydziai;
DROP VIEW IF EXISTS v_skrydziai;

-- Lentelės trinamos nuo vaikų prie tėvų.
DROP TABLE IF EXISTS bagazas;
DROP TABLE IF EXISTS bilietas;
DROP TABLE IF EXISTS skrydis;
DROP TABLE IF EXISTS klientas;
DROP TABLE IF EXISTS lektuvas;
DROP TABLE IF EXISTS marsrutas;

-- Trigerių funkcijos (patys trigeriai išnyksta kartu su lentelėmis).
DROP FUNCTION IF EXISTS trg_bagazas_svoris_patikra();
DROP FUNCTION IF EXISTS trg_bilietas_vieta_patikra();
