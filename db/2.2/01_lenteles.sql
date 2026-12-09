CREATE TABLE marsrutas (
    id               integer GENERATED ALWAYS AS IDENTITY,
    isvykimo_vieta   varchar(100) NOT NULL,
    atvykimo_vieta   varchar(100) NOT NULL,

    CONSTRAINT marsrutas_pk
        PRIMARY KEY (id),

    CONSTRAINT marsrutas_skirtingos_vietos_ck
        CHECK (isvykimo_vieta <> atvykimo_vieta),

    CONSTRAINT marsrutas_kryptis_uk
        UNIQUE (isvykimo_vieta, atvykimo_vieta)
);

CREATE TABLE lektuvas (
    id               integer GENERATED ALWAYS AS IDENTITY,
    vietu_skaicius   integer NOT NULL,
    bagazo_talpa     numeric(8,2) NOT NULL,

    CONSTRAINT lektuvas_pk
        PRIMARY KEY (id),

    CONSTRAINT lektuvas_vietu_ck
        CHECK (vietu_skaicius > 0),

    CONSTRAINT lektuvas_bagazo_ck
        CHECK (bagazo_talpa >= 0)
);

CREATE TABLE klientas (
    id          integer GENERATED ALWAYS AS IDENTITY,
    el_pastas   varchar(255) NOT NULL,

    CONSTRAINT klientas_pk
        PRIMARY KEY (id),

    CONSTRAINT klientas_el_pastas_ck
        CHECK (el_pastas LIKE '%_@_%._%'),

    CONSTRAINT klientas_el_pastas_uk
        UNIQUE (el_pastas)
);

CREATE TABLE skrydis (
    id               integer GENERATED ALWAYS AS IDENTITY,
    lektuvo_id       integer NOT NULL,
    marsruto_id      integer NOT NULL,
    isvykimo_data    timestamp NOT NULL,
    atvykimo_data    timestamp NOT NULL,
    velavimas        integer NOT NULL DEFAULT 0,

    CONSTRAINT skrydis_pk
        PRIMARY KEY (id),

    CONSTRAINT skrydis_lektuvas_fk
        FOREIGN KEY (lektuvo_id) REFERENCES lektuvas (id),

    CONSTRAINT skrydis_marsrutas_fk
        FOREIGN KEY (marsruto_id) REFERENCES marsrutas (id),

    CONSTRAINT skrydis_laiko_ck
        CHECK (atvykimo_data > isvykimo_data),

    CONSTRAINT skrydis_velavimo_ck
        CHECK (velavimas >= 0)
);

CREATE TABLE bilietas (
    skrydzio_id   integer NOT NULL,
    kliento_id    integer NOT NULL,
    vieta         integer NOT NULL,

    CONSTRAINT bilietas_pk
        PRIMARY KEY (skrydzio_id, kliento_id),

    CONSTRAINT bilietas_skrydis_fk
        FOREIGN KEY (skrydzio_id) REFERENCES skrydis (id)
        ON DELETE CASCADE,

    CONSTRAINT bilietas_klientas_fk
        FOREIGN KEY (kliento_id) REFERENCES klientas (id)
        ON DELETE CASCADE,

    CONSTRAINT bilietas_vieta_ck
        CHECK (vieta > 0),

    CONSTRAINT bilietas_skrydis_vieta_uk
        UNIQUE (skrydzio_id, vieta)
);

CREATE TABLE bagazas (
    skrydzio_id   integer NOT NULL,
    kliento_id    integer NOT NULL,
    tipas         varchar(20) NOT NULL DEFAULT 'rankinis',
    svoris        numeric(6,2) NOT NULL,

    CONSTRAINT bagazas_pk
        PRIMARY KEY (skrydzio_id, kliento_id, tipas, svoris),

    CONSTRAINT bagazas_bilietas_fk
        FOREIGN KEY (skrydzio_id, kliento_id)
        REFERENCES bilietas (skrydzio_id, kliento_id)
        ON DELETE CASCADE,

    CONSTRAINT bagazas_tipas_ck
        CHECK (tipas IN ('rankinis', 'registruotas')),

    CONSTRAINT bagazas_svoris_ck
        CHECK (svoris BETWEEN 0.01 AND 50)
);
