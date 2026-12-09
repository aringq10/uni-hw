-- skrydžių paieška / rikiavimas pagal išvykimo laiką.
CREATE INDEX skrydis_isvykimo_data_idx
    ON skrydis (isvykimo_data);

-- kliento bilietų paieška.
CREATE INDEX bilietas_klientas_idx
    ON bilietas (kliento_id);
