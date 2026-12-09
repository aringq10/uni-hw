-- ----------------------------------------------------------------------------
-- 1 DALYKINĖ TAISYKLĖ
-- Bilieto vieta negali viršyti to orlaivio, kuris vykdo skrydį, vietų skaičiaus.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_bilietas_vieta_patikra()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    max_vieta integer;
BEGIN
    SELECT l.vietu_skaicius
      INTO max_vieta
      FROM skrydis  AS s
      JOIN lektuvas AS l ON l.id = s.lektuvo_id
     WHERE s.id = NEW.skrydzio_id;

    IF max_vieta IS NULL THEN
        RAISE EXCEPTION 'Skrydis % neegzistuoja', NEW.skrydzio_id;
    END IF;

    IF NEW.vieta > max_vieta THEN
        RAISE EXCEPTION
            'Vieta % viršija orlaivio talpą (% vietų) skrydžiui %',
            NEW.vieta, max_vieta, NEW.skrydzio_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER bilietas_vieta_biu
BEFORE INSERT OR UPDATE OF vieta, skrydzio_id
ON bilietas
FOR EACH ROW
EXECUTE FUNCTION trg_bilietas_vieta_patikra();

-- ----------------------------------------------------------------------------
-- 2 DALYKINĖ TAISYKLĖ
-- Bendras viso skrydžio bagažo svoris negali viršyti orlaivio bagažo talpos.
-- Atnaujinimo atveju sena eilutė į sumą neįskaitoma.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_bagazas_svoris_patikra()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    talpa        numeric(8,2);
    jau_svoris   numeric(12,2);
BEGIN
    SELECT l.bagazo_talpa
      INTO talpa
      FROM skrydis  AS s
      JOIN lektuvas AS l ON l.id = s.lektuvo_id
     WHERE s.id = NEW.skrydzio_id;

    IF talpa IS NULL THEN
        RAISE EXCEPTION 'Skrydis % neegzistuoja', NEW.skrydzio_id;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        -- Seną eilutę iš sumos pašaliname, kad jos svoris nebūtų skaičiuojamas
        -- du kartus (ji dar yra lentelėje iki UPDATE pabaigos).
        SELECT COALESCE(SUM(b.svoris), 0)
          INTO jau_svoris
          FROM bagazas AS b
         WHERE b.skrydzio_id = NEW.skrydzio_id
           AND NOT (
                   b.skrydzio_id    = OLD.skrydzio_id
                   AND b.kliento_id = OLD.kliento_id
                   AND b.tipas      = OLD.tipas
                   AND b.svoris     = OLD.svoris
               );
    ELSE
        SELECT COALESCE(SUM(b.svoris), 0)
          INTO jau_svoris
          FROM bagazas AS b
         WHERE b.skrydzio_id = NEW.skrydzio_id;
    END IF;

    IF jau_svoris + NEW.svoris > talpa THEN
        RAISE EXCEPTION
            'Bendras bagažo svoris skrydžiui % viršytų orlaivio talpą (% kg)',
            NEW.skrydzio_id, talpa;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER bagazas_svoris_biu
BEFORE INSERT OR UPDATE
ON bagazas
FOR EACH ROW
EXECUTE FUNCTION trg_bagazas_svoris_patikra();
