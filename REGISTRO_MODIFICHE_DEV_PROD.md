# Registro modifiche DEV → PROD

## 2026-12-11 — Anagrafica azienda `haiti.company`

- stato: `pending_prod`
- ambiente: Development `148.113.204.172`, database `haiti_dev`, porta pubblicata `5433`, utente `haiti`, schema `haiti`
- non applicato su: produzione AutoVincenti `164.132.43.122`; Haiti prod-on-dev porta `5434` / `haiti_prod`

### SQL / comandi

Script applicato, senza cancellare tabelle esistenti:

`haiti/sql/001_company_anagrafica.sql`  
branch `cursor/anagrafica-azienda-351f`, commit dello script `561525a4c3be89bcdedab5d60c58626ea6bf6c45`

```bash
psql -h 148.113.204.172 -p 5433 -U haiti -d haiti_dev -v ON_ERROR_STOP=1 -f haiti/sql/001_company_anagrafica.sql
```

L’autenticazione è stata un file pgpass locale, fuori dal repository, rimosso dopo l’esecuzione. La password non è in questo registro.

Lo script crea `haiti.company` e `haiti.company_history` e si ferma se una delle due esiste già. Non contiene `DROP`.

### Verifica DEV

Client collegato a `148.113.204.172:5433`, `current_database()` = `haiti_dev`. `inet_server_port()` dentro il container è `5432` e l’indirizzo interno è `172.19.0.7/32`: è la porta in ascolto nel container, non la porta `5434`.

`information_schema.columns` (schema `haiti`):

`haiti.company` — 27 colonne, tutte `NOT NULL` tranne nessuna: `id` uuid default `gen_random_uuid()`, `tenant_id` bigint default `1`, `created_at` timestamptz default `now()`, poi i nomi del foglio con le maiuscole conservate:

`xCompanyID` varchar(16), `xRagioneSociale` varchar(38), `xCodiceFiscale` varchar(16), `xPartitaIva` varchar(11), `xPassword` varchar(38), `xClasseID1` varchar(8), `xClasseID2` varchar(8), `xParametroID` varchar(8), `xTipoAziendaID` varchar(6), `xSedeLegaleIndirizzo` varchar(38), `xSedeLegaleCap` varchar(8), `xSedeLegaleLocalità` varchar(38), `xSedeLocaleProvincia` varchar(4), `xSedeLegaleNazione` varchar(38), `xSedeOperativaIndirizzo` varchar(38), `xSedeOperativaCap` varchar(8), `xSedeOperativaLocalità` varchar(38), `xSedeOperativaProvincia` varchar(4), `xSedeOperativaNazione` varchar(38), `xNote` varchar(76), `xValutaID` varchar(4), `xCcontabileID` varchar(16), `xLinguaID` varchar(8), `xCodiceIata` varchar(16).

`haiti.company_history` — 9 colonne: `id` bigint default `nextval('company_history_id_seq')`, `company_id` uuid nullable, `tenant_id` bigint, `event_type` text, `snapshot` jsonb, `created_at` timestamptz default `now()`, `created_by` text, `deleted_at` timestamptz nullable, `deleted_by` text nullable.

Commenti presenti su tutte le colonne. `GET /ui/master-db-form/tables?schema_name=haiti` elenca `company` con commento «Anagrafica azienda», 27 colonne, 0 senza commento. `company_history` non compare tra le tabelle di business, come `bootstrap_history`.

### Checklist PROD

Non eseguire finché non viene chiesto esplicitamente.

- [ ] Confermare l’ambiente: non è `164.132.43.122` e non è la porta `5434` / `haiti_prod`, salvo istruzione diversa e esplicita
- [ ] Rileggere `haiti/sql/001_company_anagrafica.sql` e verificare che `haiti.company` e `haiti.company_history` non esistano già (lo script si ferma, non fa `DROP`)
- [ ] Eseguire lo stesso script sull’ambiente di produzione indicato in quel momento
- [ ] Ripetere la query su `information_schema.columns` e i commenti: stessi nomi, stesse lunghezze, `xSedeLegaleLocalità` e `xSedeOperativaLocalità` con la ì
- [ ] Controllare che Master DB Form veda `company` con 27 colonne e il commento di tabella
- [ ] Aggiornare questo registro: stato `applied_prod`, data, esito della verifica
