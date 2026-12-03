-- =========================================================
-- Project Work EPICODE – Screening candidature
-- Schema Supabase: 2 tabelle collegate + vincoli + RLS + dati di prova
-- Tutti i dati sono FITTIZI
-- =========================================================

-- 1) ANAGRAFICA: posizioni aperte (tabella "padre")
create table public.posizioni_aperte (
  codice_posizione        text primary key                                  -- PK
                          check (codice_posizione ~ '^POS-[0-9]{3}$'),       -- formato POS-001
  titolo                  text not null,
  reparto                 text not null,
  seniority               text not null check (seniority in ('junior','mid','senior')),
  requisiti_obbligatori   text not null,
  requisiti_preferenziali text,
  email_recruiter         text not null,
  attiva                  boolean not null default true,
  creata_il               timestamptz not null default now()
);

-- 2) REGISTRO: candidature ricevute (tabella "figlia")
create table public.candidature (
  id                    bigint generated always as identity primary key,    -- PK
  id_candidatura        text not null unique,                               -- UNIQUE: blocca i duplicati
  codice_posizione      text not null
                        references public.posizioni_aperte(codice_posizione), -- FK
  nome_candidato        text not null,
  email_candidato       text not null,
  testo_candidatura     text not null,
  stato                 text not null default 'ricevuta'
                        check (stato in ('ricevuta','colloquio','da_valutare','non_idonea','da_verificare')),
  punteggio             integer check (punteggio between 0 and 100),
  fascia                text check (fascia in ('alta','media','bassa')),
  requisiti_soddisfatti text,
  requisiti_mancanti    text,
  motivazione           text,
  ricevuta_il           timestamptz not null default now(),
  aggiornata_il         timestamptz not null default now()
);

create index candidature_codice_posizione_idx on public.candidature (codice_posizione);

-- 3) ACCESSI: RLS attiva e nessuna policy.
--    Dall'esterno (chiave anon/publishable) nessuno legge né scrive.
--    Solo n8n, con la chiave service_role, può operare.
alter table public.posizioni_aperte enable row level security;
alter table public.candidature      enable row level security;

--    Permessi tabella SOLO al ruolo usato da n8n (service_role).
--    anon/authenticated non ricevono SELECT/INSERT/UPDATE.
grant select, insert, update on public.posizioni_aperte to service_role;
grant select, insert, update on public.candidature      to service_role;
grant usage, select on all sequences in schema public   to service_role;

-- 4) DATI DI PROVA (fittizi)
insert into public.posizioni_aperte
  (codice_posizione, titolo, reparto, seniority, requisiti_obbligatori, requisiti_preferenziali, email_recruiter, attiva)
values
  ('POS-001','Payroll Specialist','HR Services','mid',
   'Almeno 2 anni di esperienza nell''elaborazione di cedolini; conoscenza dei principali CCNL; gestione adempimenti mensili (F24, Uniemens)',
   'Conoscenza di un software paghe; laurea in economia o consulenza del lavoro',
   'recruiter.demo@example.com', true),
  ('POS-002','Data Analyst Junior','Operations','junior',
   'Conoscenza di SQL; uso avanzato di Excel o Google Sheets; laurea in materie STEM o economiche',
   'Python; esperienza con strumenti di BI (Metabase, Looker, Power BI)',
   'recruiter.demo@example.com', true),
  ('POS-003','Customer Success Manager','Customer Success','mid',
   'Almeno 3 anni in ruoli a contatto con clienti B2B; ottima comunicazione in italiano; gestione di un portafoglio clienti',
   'Inglese fluente; esperienza in aziende SaaS',
   'recruiter.demo@example.com', true),
  ('POS-004','Account Executive','Sales','senior',
   'Almeno 5 anni di vendita B2B; esperienza di negoziazione con PMI',
   'Conoscenza del mercato HR tech',
   'recruiter.demo@example.com', false);   -- posizione CHIUSA: serve per la prova "dato falso"

insert into public.candidature
  (id_candidatura, codice_posizione, nome_candidato, email_candidato, testo_candidatura,
   stato, punteggio, fascia, requisiti_soddisfatti, requisiti_mancanti, motivazione)
values
  ('CAND-0001','POS-002','Giulia Verdi (fittizia)','giulia.verdi@example.com',
   'Laureata in Statistica, uso SQL e Google Sheets ogni giorno in stage, base di Python.',
   'colloquio', 85, 'alta',
   'SQL; Google Sheets avanzato; laurea STEM; Python', 'Strumenti di BI',
   'Soddisfa tutti i requisiti obbligatori e uno dei preferenziali.'),
  ('CAND-0002','POS-003','Luca Neri (fittizio)','luca.neri@example.com',
   'Ho lavorato 1 anno come commesso in un negozio di abbigliamento.',
   'non_idonea', 15, 'bassa',
   'Comunicazione in italiano', 'Esperienza B2B di 3 anni; gestione portafoglio clienti',
   'Esperienza non pertinente al B2B e inferiore a quella richiesta.');
