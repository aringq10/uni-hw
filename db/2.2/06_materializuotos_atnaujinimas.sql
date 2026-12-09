-- Pagrindinis atnaujinimo sakinys.
REFRESH MATERIALIZED VIEW mv_marsrutu_statistika;

-- Atnaujintų duomenų patikrinimas.
SELECT *
FROM mv_marsrutu_statistika
ORDER BY marsruto_id;
