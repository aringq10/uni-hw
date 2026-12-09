-- Unikalumas maršrutui ir el. paštui užtikrintas UNIQUE apribojimais
-- 01_lenteles.sql (PostgreSQL jiems sukuria unikalius indeksus automatiškai).

-- Neunikalus indeksas: skrydžių paieška / rikiavimas pagal išvykimo laiką.
CREATE INDEX skrydis_isvykimo_data_idx
    ON skrydis (isvykimo_data);

-- Neunikalus indeksas: kliento bilietų paieška.
CREATE INDEX bilietas_klientas_idx
    ON bilietas (kliento_id);
