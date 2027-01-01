# Workflow degli agenti

> Ultimo aggiornamento: {{Date}}

Fonte unica per il lavoro di sessione principale e subagent. Le regole business restano nelle schede di `docs/business-logic/`; qui si decide **chi fa cosa, con quale modello e su quale ramo**.

## Principio

- **Decisione, analisi, pianificazione, review** → ruoli `planner`, `architect`, `reviewer`: servono i modelli più capaci.
- **Esecuzione pura** (implementare da piano, build/test, git, PR) → ruoli `implementer`, `verifier`, `doc-writer`, `git-publisher`: bastano modelli più leggeri.
- Il modello di ogni ruolo è nel campo `model:` di `.claude/agents/{{ProjectSlug}}-<ruolo>.md`: per cambiarlo si modifica quel campo e la tabella delle fasi.
- Se l'esecutore incontra una decisione non coperta dal piano, **si ferma** e riporta al livello superiore o all'utente (vedi "Non inventare decisioni" in `CLAUDE.md`).

## Rami

| Ramo | Ruolo | Regola |
|---|---|---|
| `{{ProductionBranch}}` | produzione | intoccabile: nessun commit, push, merge o modifica file diretta |
| `{{IntegrationBranch}}` | integrazione | intoccabile: riceve solo PR |
| `feature/<slug>` | nuova funzionalità | creato da `origin/{{IntegrationBranch}}` |
| `fix/<slug>` | correzione bug | creato da `origin/{{IntegrationBranch}}` |
| `chore/<slug>` | config, documentazione, tooling | creato da `origin/{{IntegrationBranch}}` |

Slug in inglese, minuscolo, con trattini. La promozione `{{IntegrationBranch}}` → `{{ProductionBranch}}` è una PR fatta **solo dall'utente**.

## Fasi

| # | Fase | Agent | Modello |
|---|---|---|---|
| 1 | Analisi e piano | `{{ProjectSlug}}-planner` | {{ModelPlanner}} |
| 1 | Verifica dei confini architetturali | `{{ProjectSlug}}-architect` | {{ModelArchitect}} |
| 2 | Creazione ramo (`/avvia-lavoro`) | `{{ProjectSlug}}-git-publisher` | {{ModelGitPublisher}} |
| 3 | Implementazione TDD da piano approvato | `{{ProjectSlug}}-implementer` | {{ModelImplementer}} |
| 4 | Verifica build, test, format | `{{ProjectSlug}}-verifier` | {{ModelVerifier}} |
| 4b | Lettura e aggiornamento della documentazione in `docs/` | `{{ProjectSlug}}-doc-writer` | {{ModelDocWriter}} |
| 5 | Review del diff | `{{ProjectSlug}}-reviewer` | {{ModelReviewer}} |
| 6 | Commit, push, PR verso `{{IntegrationBranch}}` (`/chiudi-lavoro`) | `{{ProjectSlug}}-git-publisher` | {{ModelGitPublisher}} |
| 7 | Promozione `{{IntegrationBranch}}` → `{{ProductionBranch}}` | utente | n/d |

`{{ProjectSlug}}-doc-writer` scrive solo sotto `docs/`, segue [DOCUMENTAZIONE_OBBLIGATORIA.md](DOCUMENTAZIONE_OBBLIGATORIA.md) e non decide regole business: davanti a lacune o contraddizioni si ferma e riporta la domanda. L'orchestratore gli passa cosa è cambiato e la data; l'agent restituisce i file toccati. Non fa commit.

Chi delega con lo strumento Agent passa sempre il `model` coerente con la tabella.

## Commit e PR

- **Ogni commit richiede l'approvazione dell'utente** tramite il prompt di `permissions.ask` su `git commit` in `.claude/settings.json`, che dovrebbe arrivare all'utente anche quando il comando è lanciato da un subagent: verificarlo nel proprio ambiente. Una conferma riportata a parole da un orchestratore non è verificabile da un subagent e non sostituisce il prompt.
- La sessione principale anticipa all'utente file inclusi e messaggio proposto prima di delegare.
- Commit e nomi di ramo **in inglese**; formato `<type>: <description>` con type `feat|fix|refactor|docs|test|chore`.
- La PR punta a `{{IntegrationBranch}}` e usa `.github/pull_request_template.md`.
- Prima della PR: build, test e verifica del formato verdi (comandi in `CLAUDE.md`), oppure dichiarare che non sono stati eseguiti (modifiche solo documentali).
- Documentazione aggiornata nello stesso lavoro ([DOCUMENTAZIONE_OBBLIGATORIA.md](DOCUMENTAZIONE_OBBLIGATORIA.md)).

## Enforcement

- Hook di progetto in `.claude/hooks/` (richiedono Node.js; valgono anche per i subagent): bloccano commit, push, merge, rebase, `reset --hard`, force push, cancellazione o riscrittura di `{{ProductionBranch}}`/`{{IntegrationBranch}}`, `gh pr merge` e `gh pr create` senza `--base {{IntegrationBranch}}`. Il controllo segue i comandi concatenati (`&&`, `;`, `|`), i cambi di ramo e `git -C`/`cd`.
- Scritture di file (Write, Edit, NotebookEdit) bloccate sul ramo corrente protetto. Restano **non coperte** le scritture via shell (redirect, `sed -i`, `Set-Content`).
- Gli hook sono fail-open: se l'input non è interpretabile o git non risponde, il comando passa. Non coprono alias git né script esterni.
- `permissions.deny` in `.claude/settings.json` per force push, push diretti verso `{{ProductionBranch}}`/`{{IntegrationBranch}}`, `gh pr merge` e lettura di `settings.local.json`.
- Gli hook locali **non sostituiscono** la branch protection lato GitHub (PR obbligatoria su `{{ProductionBranch}}` e `{{IntegrationBranch}}`), che è un prerequisito da impostare a mano.
- `.claude/settings.local.json` contiene configurazioni personali e segreti: va in `.gitignore`.

## Punti aperti

- Branch protection su GitHub da impostare a mano.
- La regola `ask` su `git commit*` copre solo il comando con prefisso diretto: varianti come `git -C <percorso> commit` o `git -c k=v commit` potrebbero non corrispondere al pattern.
- I valori di `model:` devono essere accettati dal proprio ambiente Claude Code (alias come `sonnet`, `haiku`, `opus`, `inherit` oppure un ID modello completo).
- Nessuna CI: la verifica è locale.
