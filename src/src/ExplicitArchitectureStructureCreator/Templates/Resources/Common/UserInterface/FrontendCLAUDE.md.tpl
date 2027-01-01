# Frontend {{FrontendName}} — regole

Qui vive il frontend web di {{ProjectName}}: un **driving adapter** che avvia i casi d'uso del Core tramite il backend.
Valgono le regole di `../CLAUDE.md` (User Interface) più queste.

## Regole

- Nessuna logica di business: il frontend valida il **formato** dell'input, invia la richiesta al backend e mostra il risultato.
- Le chiamate HTTP verso il backend sono **driven adapter**: stanno in moduli/servizi dedicati dietro un'interfaccia, mai dentro i componenti visuali.
- I DTO del frontend sono separati dalle entità del dominio e rispecchiano i contratti documentati in `docs/api-e-interfacce/`.
- Testi visibili all'utente in file di risorse/traduzioni, non scritti nel markup o nel codice.

## Guardrail

- Standard di formattazione: `docs/standard/CODICE_FRONTEND_{{FrontendNameUpper}}.md`.
- Verifica: `{{FrontendFormatCommand}}` — eseguila prima di consegnare.
- Codice e nomi in **{{CodeLanguage}}**, commenti in **{{CommentsLanguage}}**, prosa documentale in **{{AiDocumentationLanguage}}**: preferenze indipendenti (`docs/standard/LINGUA_CODICE_E_DOCUMENTAZIONE.md`). Parole intere nei nomi modificabili, niente abbreviazioni; sole eccezioni per API/contratti tecnici invarianti, nessuna esenzione generica per acronimi. Commit e branch in inglese; nessuna imposizione alla conversazione.
- Ogni pagina, componente condiviso o cambio di routing/stato aggiorna `docs/frontend/`.

## Struttura

Il progetto frontend non è generato: crealo con lo strumento ufficiale del framework (previa conferma dell'utente, perché installa dipendenze)
e posizionalo in questa cartella. Poi rimuovi il file `.gitkeep`.
