-- Anagrafica azienda (da xCompany, foglio "field of the table").
--
-- Destinazione consentita: solo Development Haiti
--   host 148.113.204.172, porta 5433, database haiti_dev, schema haiti.
-- Non eseguire su AutoVincenti produzione 164.132.43.122.
-- Non eseguire sullo schema/database Haiti prod-on-dev (porta 5434, haiti_prod).
--
-- Lo script non cancella e non altera tabelle già presenti: se haiti.company
-- o haiti.company_history esistono, la transazione termina con un errore.
--
-- Nomi colonna: sono i nomi variabile del foglio, fra doppi apici, così
-- PostgreSQL non li riduce a minuscolo. xSedeLegaleLocalità e
-- xSedeOperativaLocalità tengono la ì del foglio.
--
-- Alias / label: non esiste una colonna "alias" sulla tabella di business.
-- Master DB Form legge il commento PostgreSQL e lo usa come label
-- (GET /ui/master-db-form/columns: il campo "label" è il commento).
-- COMMENT ON COLUMN è quindi l'alias. Le form non sono ancora create:
-- ui_form_field.label riceverà questo testo solo quando la form verrà
-- generata. L'alias di ui_form_source_table è l'alias della tabella
-- intera in una form, non il nome di una colonna.
--
-- Le colonne id, tenant_id e created_at non sono nel foglio: ripetono
-- haiti.bootstrap. company_history non contiene i campi Excel come
-- colonne: li porterà il jsonb snapshot, con questi stessi nomi.
--
-- Nessun trigger di storico: la legenda del workbook Master DB Form dice
-- che le tabelle *_history le scrive il sistema. Il trigger di bootstrap
-- non è leggibile senza accesso al database.

BEGIN;

DO $$
BEGIN
  IF to_regclass('haiti.company') IS NOT NULL THEN
    RAISE EXCEPTION 'haiti.company esiste già: lo script non modifica e non cancella tabelle esistenti';
  END IF;
  IF to_regclass('haiti.company_history') IS NOT NULL THEN
    RAISE EXCEPTION 'haiti.company_history esiste già: lo script non modifica e non cancella tabelle esistenti';
  END IF;
END $$;

CREATE SEQUENCE haiti.company_history_id_seq;

CREATE TABLE haiti.company (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id bigint NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  "xCompanyID" varchar(16) NOT NULL,
  "xRagioneSociale" varchar(38) NOT NULL,
  "xCodiceFiscale" varchar(16) NOT NULL,
  "xPartitaIva" varchar(11) NOT NULL,
  "xPassword" varchar(38) NOT NULL,
  "xClasseID1" varchar(8) NOT NULL,
  "xClasseID2" varchar(8) NOT NULL,
  "xParametroID" varchar(8) NOT NULL,
  "xTipoAziendaID" varchar(6) NOT NULL,
  "xSedeLegaleIndirizzo" varchar(38) NOT NULL,
  "xSedeLegaleCap" varchar(8) NOT NULL,
  "xSedeLegaleLocalità" varchar(38) NOT NULL,
  "xSedeLocaleProvincia" varchar(4) NOT NULL,
  "xSedeLegaleNazione" varchar(38) NOT NULL,
  "xSedeOperativaIndirizzo" varchar(38) NOT NULL,
  "xSedeOperativaCap" varchar(8) NOT NULL,
  "xSedeOperativaLocalità" varchar(38) NOT NULL,
  "xSedeOperativaProvincia" varchar(4) NOT NULL,
  "xSedeOperativaNazione" varchar(38) NOT NULL,
  "xNote" varchar(76) NOT NULL,
  "xValutaID" varchar(4) NOT NULL,
  "xCcontabileID" varchar(16) NOT NULL,
  "xLinguaID" varchar(8) NOT NULL,
  "xCodiceIata" varchar(16) NOT NULL,
  CONSTRAINT company_tenant_code_key UNIQUE (tenant_id, "xCompanyID"),
  CONSTRAINT company_xcompanyid_pattern CHECK ("xCompanyID" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xcodicefiscale_pattern CHECK ("xCodiceFiscale" ~ '^[A-Z0-9]*$'),
  CONSTRAINT company_xpartitaiva_pattern CHECK ("xPartitaIva" ~ '^[0-9]*$'),
  CONSTRAINT company_xclasseid1_pattern CHECK ("xClasseID1" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xclasseid2_pattern CHECK ("xClasseID2" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xparametroid_pattern CHECK ("xParametroID" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xtipoaziendaid_values CHECK ("xTipoAziendaID" IN ('PERFIS', 'GIURID', 'ALTRO', '')),
  CONSTRAINT company_xvalutaid_pattern CHECK ("xValutaID" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xccontabileid_pattern CHECK ("xCcontabileID" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xlinguaid_pattern CHECK ("xLinguaID" ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_xcodiceiata_pattern CHECK ("xCodiceIata" ~ '^[A-Z0-9._-]*$')
);

COMMENT ON TABLE haiti.company IS 'Anagrafica azienda';
COMMENT ON COLUMN haiti.company.id IS 'Identificativo';
COMMENT ON COLUMN haiti.company.tenant_id IS 'Tenant';
COMMENT ON COLUMN haiti.company.created_at IS 'Data inserimento';
COMMENT ON COLUMN haiti.company."xCompanyID" IS 'Codice Azienda';
COMMENT ON COLUMN haiti.company."xRagioneSociale" IS 'Ragione Sociale';
COMMENT ON COLUMN haiti.company."xCodiceFiscale" IS 'C.F.';
COMMENT ON COLUMN haiti.company."xPartitaIva" IS 'P.IVA';
COMMENT ON COLUMN haiti.company."xPassword" IS 'Password';
COMMENT ON COLUMN haiti.company."xClasseID1" IS 'Classe 1';
COMMENT ON COLUMN haiti.company."xClasseID2" IS 'Classe 2';
COMMENT ON COLUMN haiti.company."xParametroID" IS 'Parametro';
COMMENT ON COLUMN haiti.company."xTipoAziendaID" IS 'Forma Giuridica';
COMMENT ON COLUMN haiti.company."xSedeLegaleIndirizzo" IS 'Sede Legale — Indirizzo';
COMMENT ON COLUMN haiti.company."xSedeLegaleCap" IS 'Sede Legale — CAP';
COMMENT ON COLUMN haiti.company."xSedeLegaleLocalità" IS 'Sede Legale — Località';
COMMENT ON COLUMN haiti.company."xSedeLocaleProvincia" IS 'Sede Legale — Provincia';
COMMENT ON COLUMN haiti.company."xSedeLegaleNazione" IS 'Sede Legale — Nazione';
COMMENT ON COLUMN haiti.company."xSedeOperativaIndirizzo" IS 'Sede Operativa — Indirizzo';
COMMENT ON COLUMN haiti.company."xSedeOperativaCap" IS 'Sede Operativa — CAP';
COMMENT ON COLUMN haiti.company."xSedeOperativaLocalità" IS 'Sede Operativa — Località';
COMMENT ON COLUMN haiti.company."xSedeOperativaProvincia" IS 'Sede Operativa — Provincia';
COMMENT ON COLUMN haiti.company."xSedeOperativaNazione" IS 'Sede Operativa — Nazione';
COMMENT ON COLUMN haiti.company."xNote" IS 'note varie';
COMMENT ON COLUMN haiti.company."xValutaID" IS 'codice valuta';
COMMENT ON COLUMN haiti.company."xCcontabileID" IS 'codice della contabilità utilizzata';
COMMENT ON COLUMN haiti.company."xLinguaID" IS 'codice lingua';
COMMENT ON COLUMN haiti.company."xCodiceIata" IS 'codice IATA';

-- Lo storico non rinomina i campi Excel: non sono colonne di questa tabella.
-- Quando il sistema scrive snapshot, le chiavi sono i nomi colonna di
-- haiti.company, quindi xCompanyID, xRagioneSociale, e gli altri nomi del foglio.
CREATE TABLE haiti.company_history (
  id bigint PRIMARY KEY DEFAULT nextval('haiti.company_history_id_seq'),
  company_id uuid,
  tenant_id bigint NOT NULL,
  event_type text NOT NULL,
  snapshot jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text NOT NULL,
  deleted_at timestamptz,
  deleted_by text
);

ALTER SEQUENCE haiti.company_history_id_seq OWNED BY haiti.company_history.id;

CREATE INDEX company_history_company_id_idx ON haiti.company_history (company_id);

COMMENT ON TABLE haiti.company_history IS 'Storico anagrafica azienda';
COMMENT ON COLUMN haiti.company_history.id IS 'Identificativo storico';
COMMENT ON COLUMN haiti.company_history.company_id IS 'Identificativo azienda';
COMMENT ON COLUMN haiti.company_history.tenant_id IS 'Tenant';
COMMENT ON COLUMN haiti.company_history.event_type IS 'Tipo evento';
COMMENT ON COLUMN haiti.company_history.snapshot IS 'Istantanea';
COMMENT ON COLUMN haiti.company_history.created_at IS 'Data inserimento';
COMMENT ON COLUMN haiti.company_history.created_by IS 'Autore';
COMMENT ON COLUMN haiti.company_history.deleted_at IS 'Data cancellazione';
COMMENT ON COLUMN haiti.company_history.deleted_by IS 'Autore cancellazione';

COMMIT;

-- Verifica, solo dopo l'applicazione su DEV haiti_dev:
-- SELECT column_name, data_type, character_maximum_length, is_nullable, column_default
--   FROM information_schema.columns
--  WHERE table_schema = 'haiti' AND table_name IN ('company', 'company_history')
--  ORDER BY table_name, ordinal_position;
-- SELECT a.attname, col_description(a.attrelid, a.attnum)
--   FROM pg_attribute a
--   JOIN pg_class c ON c.oid = a.attrelid
--   JOIN pg_namespace n ON n.oid = c.relnamespace
--  WHERE n.nspname = 'haiti' AND c.relname = 'company' AND a.attnum > 0 AND NOT a.attisdropped
--  ORDER BY a.attnum;
