-- ============================================================================
-- 2.2. MATERIALIZUOTOS VIRTUALIOSIOS LENTELĖS DUOMENŲ ATNAUJINIMO SAKINYS
-- ============================================================================

-- Pagrindinis atnaujinimo sakinys.
REFRESH MATERIALIZED VIEW mv_skrydziu_uzimtumas;

-- Atnaujintų duomenų patikrinimas.
SELECT *
FROM mv_skrydziu_uzimtumas
ORDER BY skrydzio_id;
