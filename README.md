# Screening candidature con n8n, Supabase e AI

Project Work finale – Master EPICODE AI Automation · Matteo Manfredino

🎥 **Video e materiali:** [cartella Google Drive](https://drive.google.com/drive/folders/1OVuwnQcEPQfpmBplwc1e6_x0CMIEPyDR)

## Il problema
Per ogni posizione aperta arrivano decine di candidature che un recruiter deve leggere a mano e confrontare con i requisiti: lavoro lento, ripetitivo e poco uniforme, mentre il candidato aspetta un riscontro.

## La soluzione
Un workflow n8n che:
1. riceve la candidatura da un **form** (ID candidatura, codice posizione, nome, email, testo);
2. **controlla** i campi obbligatori e che la posizione esista e sia aperta: se no si ferma e non salva nulla;
3. **evita i doppioni**: se l'ID candidatura è già nel registro risponde "già ricevuta" e non ripete l'azione finale;
4. **registra** la candidatura in Supabase con stato `ricevuta`;
5. fa valutare la candidatura a un **agente AI** (Google Gemini, temperatura 0.2, output strutturato) sui requisiti letti dal database;
6. **verifica** la risposta dell'AI: se non è valida la candidatura va `da_verificare`;
7. smista in **3 casi**: alta → `colloquio`, media → `da_valutare`, bassa → `non_idonea` (da confermare dal recruiter);
8. aggiorna Supabase e invia **una sola mail** al recruiter, poi mostra l'esito nel form.

## Strumenti
| Strumento | Ruolo |
|---|---|
| n8n | motore del workflow (form, controlli, smistamento, mail) |
| Supabase | database: posizioni aperte + registro candidature |
| Google Gemini | agente AI che confronta candidatura e requisiti |
| Gmail | notifica al recruiter |

## Dati (Supabase)
- `posizioni_aperte` – PK `codice_posizione`, requisiti obbligatori e preferenziali, posizione attiva sì/no
- `candidature` – PK `id`, **UNIQUE** `id_candidatura`, **FK** `codice_posizione` → `posizioni_aperte`, CHECK su stato, fascia e punteggio (0-100), NOT NULL sui campi essenziali
- **RLS attiva** senza policy: dall'esterno nessuno legge né scrive; solo n8n (ruolo service_role) opera sulle tabelle
- Dati di prova **fittizi**

## File del repository
| File | Contenuto |
|---|---|
| `workflow.json` | workflow n8n esportato (da importare con *Import from file*) |
| `schema.sql` | tabelle, vincoli, RLS, permessi e dati di prova |

## Come si avvia
1. Crea un progetto Supabase ed esegui `schema.sql` nell'SQL Editor.
2. In n8n crea le credenziali: Supabase API (Project URL + service_role), Google Gemini API, Gmail OAuth2.
3. Importa `workflow.json`, collega le credenziali ai nodi e pubblica il workflow.
4. Apri l'URL di produzione del form e invia una candidatura (es. posizione `POS-002`).

## Test eseguiti
| Prova | Esito atteso |
|---|---|
| Caso valido | riga con stato `colloquio` + una mail al recruiter |
| Input incompleto | messaggio con i campi mancanti, nessuna riga salvata |
| Invio duplicato | "già ricevuta", sempre una sola riga e una sola mail |
| Posizione inesistente o chiusa | "posizione non disponibile", nessuna riga salvata |

## Limiti
- Il punteggio è calcolato dall'AI: può avere piccoli errori di somma.
- La candidatura è testo libero: non vengono letti CV in PDF.
- Il candidato non riceve una mail: la risposta di cortesia è una bozza per il recruiter.

## Possibili espansioni
- Punteggio calcolato da una formula fissa in n8n, con l'AI che si limita a classificare i requisiti.
- Caricamento del CV in PDF con estrazione del testo.
- Mail automatica al candidato dopo la conferma del recruiter.
- Dashboard con tempi di risposta e distribuzione delle fasce.

> Uso dell'AI nella selezione: la valutazione è solo una proposta di supporto, la decisione finale resta sempre a una persona.
