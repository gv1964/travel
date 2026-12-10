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
-- Convenzioni lette dal sistema Haiti in DEV (non da haiti-docs, repo privato):
--   schema di business "haiti";
--   tabella di business di riferimento: haiti.bootstrap
--     id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
--     tenant_id bigint NOT NULL DEFAULT 1,
--     created_at timestamptz NOT NULL DEFAULT now();
--   storico di riferimento: haiti.bootstrap_history
--     (id bigint sequence, <tabella>_id uuid, tenant_id, event_type,
--      snapshot jsonb, created_at, created_by, deleted_at, deleted_by);
--   i commenti di tabella e colonna sono le label italiane lette da
--   Master DB Form (GET /ui/master-db-form/columns).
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
  company_code varchar(16) NOT NULL,
  legal_name varchar(38) NOT NULL,
  tax_code varchar(16) NOT NULL,
  vat_code varchar(11) NOT NULL,
  password varchar(38) NOT NULL,
  class_code_1 varchar(8) NOT NULL,
  class_code_2 varchar(8) NOT NULL,
  parameter_code varchar(8) NOT NULL,
  company_type_code varchar(6) NOT NULL,
  registered_address varchar(38) NOT NULL,
  registered_postal_code varchar(8) NOT NULL,
  registered_city varchar(38) NOT NULL,
  registered_province varchar(4) NOT NULL,
  registered_country varchar(38) NOT NULL,
  operating_address varchar(38) NOT NULL,
  operating_postal_code varchar(8) NOT NULL,
  operating_city varchar(38) NOT NULL,
  operating_province varchar(4) NOT NULL,
  operating_country varchar(38) NOT NULL,
  notes varchar(76) NOT NULL,
  currency_code varchar(4) NOT NULL,
  accounting_code varchar(16) NOT NULL,
  language_code varchar(8) NOT NULL,
  iata_code varchar(16) NOT NULL,
  CONSTRAINT company_tenant_code_key UNIQUE (tenant_id, company_code),
  CONSTRAINT company_code_pattern CHECK (company_code ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_tax_code_pattern CHECK (tax_code ~ '^[A-Z0-9]*$'),
  CONSTRAINT company_vat_code_pattern CHECK (vat_code ~ '^[0-9]*$'),
  CONSTRAINT company_class_code_1_pattern CHECK (class_code_1 ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_class_code_2_pattern CHECK (class_code_2 ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_parameter_code_pattern CHECK (parameter_code ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_type_code_values CHECK (company_type_code IN ('PERFIS', 'GIURID', 'ALTRO', '')),
  CONSTRAINT company_currency_code_pattern CHECK (currency_code ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_accounting_code_pattern CHECK (accounting_code ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_language_code_pattern CHECK (language_code ~ '^[A-Z0-9._-]*$'),
  CONSTRAINT company_iata_code_pattern CHECK (iata_code ~ '^[A-Z0-9._-]*$')
);

COMMENT ON TABLE haiti.company IS 'Anagrafica azienda';
COMMENT ON COLUMN haiti.company.id IS 'Identificativo';
COMMENT ON COLUMN haiti.company.tenant_id IS 'Tenant';
COMMENT ON COLUMN haiti.company.created_at IS 'Data inserimento';
COMMENT ON COLUMN haiti.company.company_code IS 'Codice Azienda';
COMMENT ON COLUMN haiti.company.legal_name IS 'Ragione Sociale';
COMMENT ON COLUMN haiti.company.tax_code IS 'C.F.';
COMMENT ON COLUMN haiti.company.vat_code IS 'P.IVA';
COMMENT ON COLUMN haiti.company.password IS 'Password';
COMMENT ON COLUMN haiti.company.class_code_1 IS 'Classe 1';
COMMENT ON COLUMN haiti.company.class_code_2 IS 'Classe 2';
COMMENT ON COLUMN haiti.company.parameter_code IS 'Parametro';
COMMENT ON COLUMN haiti.company.company_type_code IS 'Forma Giuridica';
COMMENT ON COLUMN haiti.company.registered_address IS 'Sede legale — Indirizzo';
COMMENT ON COLUMN haiti.company.registered_postal_code IS 'Sede legale — CAP';
COMMENT ON COLUMN haiti.company.registered_city IS 'Sede legale — Località';
COMMENT ON COLUMN haiti.company.registered_province IS 'Sede legale — Provincia';
COMMENT ON COLUMN haiti.company.registered_country IS 'Sede legale — Nazione';
COMMENT ON COLUMN haiti.company.operating_address IS 'Sede operativa — Indirizzo';
COMMENT ON COLUMN haiti.company.operating_postal_code IS 'Sede operativa — CAP';
COMMENT ON COLUMN haiti.company.operating_city IS 'Sede operativa — Località';
COMMENT ON COLUMN haiti.company.operating_province IS 'Sede operativa — Provincia';
COMMENT ON COLUMN haiti.company.operating_country IS 'Sede operativa — Nazione';
COMMENT ON COLUMN haiti.company.notes IS 'Note varie';
COMMENT ON COLUMN haiti.company.currency_code IS 'Codice valuta';
COMMENT ON COLUMN haiti.company.accounting_code IS 'Codice della contabilità utilizzata';
COMMENT ON COLUMN haiti.company.language_code IS 'Codice lingua';
COMMENT ON COLUMN haiti.company.iata_code IS 'Codice IATA';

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
-- SELECT c.relname, obj_description(c.oid)
--   FROM pg_class c
--   JOIN pg_namespace n ON n.oid = c.relnamespace
--  WHERE n.nspname = 'haiti' AND c.relname IN ('company', 'company_history');
