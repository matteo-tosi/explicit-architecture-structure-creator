# Documentazione obbligatoria

La documentazione di {{ProjectName}} vive in `docs/`, allo stesso livello di `src/`, ed è **parte del codice**:
una modifica senza la relativa documentazione aggiornata **non è finita**.

## Regola

Ogni modifica che cambia comportamento, struttura, contratti, configurazione o decisioni **aggiorna nello stesso lavoro**
il documento corrispondente nella tabella sotto. Se il documento non esiste, crealo. La prosa documentale si scrive **in {{AiDocumentationLanguage}}**; nei blocchi di codice identificatori in **{{CodeLanguage}}**, commenti in **{{CommentsLanguage}}**
(vedi `LINGUA_CODICE_E_DOCUMENTAZIONE.md`).

## Dove documento cosa

| Ho modificato...                                                   | Aggiorno                                           |
|--------------------------------------------------------------------|----------------------------------------------------|
| Una regola di dominio, un aggregato, un value object               | `docs/business-logic/<Nome>Component.md`           |
| Un caso d'uso (command, query), un evento o un listener            | `docs/business-logic/<Nome>Component.md`           |
| Un termine del dominio                                             | `docs/LINGUAGGIO_UBIQUO.md`                        |
| Un adapter, la persistenza, un'integrazione con un servizio esterno | `docs/infrastructure/`                             |
| Una configurazione, una variabile d'ambiente, un segreto richiesto | `docs/infrastructure/` e `docs/operations/`        |
| Un endpoint, un verbo CLI, un DTO, un codice d'errore              | `docs/api-e-interfacce/`                           |
| Una pagina, un componente visuale, il routing o lo stato del frontend | `docs/frontend/` (se presente)                  |
| La strategia di test, le fixture, i comandi per eseguire i test    | `docs/testing/`                                    |
| Build, pipeline CI, ambienti, procedure di rilascio                | `docs/operations/`                                 |
| Una decisione architetturale                                       | nuovo ADR in `docs/adr/`                           |
| Una regola di struttura o di naming                                | `docs/architettura/` e il `CLAUDE.md` della cartella |

Se una modifica non rientra in nessuna riga, scegli o crea la categoria più adatta in `docs/` e aggiungila a `docs/README.md`.

## Come si scrive

- Descrivi **cosa** fa il sistema e **perché**, non ricopiare il codice.
- Un documento per concetto, con titolo e sezioni brevi; collegamenti relativi agli altri documenti.
- Ogni documento inizia con una riga `> Ultimo aggiornamento: AAAA-MM-GG` che aggiorni a ogni modifica.
- Niente sezioni "TODO" lasciate in silenzio: se manca un'informazione, chiedila all'utente.

## Controlli per Claude Code

1. Prima di dichiarare finito un lavoro, elenca i file di `docs/` che hai aggiornato (o spiega perché nessuno lo richiedeva).
2. Se l'utente ti chiede solo del codice, aggiorna comunque la documentazione collegata e dillo.
3. Per un controllo completo usa il comando `/aggiorna-documentazione`.
