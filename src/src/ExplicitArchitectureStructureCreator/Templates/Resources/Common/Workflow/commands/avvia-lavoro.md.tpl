---
description: Crea il ramo di lavoro per una feature, un fix o un chore partendo da origin/{{IntegrationBranch}}
argument-hint: <feature|fix|chore> <slug-inglese>
---

> Ultimo aggiornamento: {{Date}}
> Fonte: `docs/standard/WORKFLOW_AGENTI.md`.

Argomenti: `$ARGUMENTS`

Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. I nomi modificabili usano parole intere, niente abbreviazioni. Commit e nomi di ramo restano in inglese.

1. Verifica che il tipo sia `feature`, `fix` o `chore` e che lo slug sia in inglese, minuscolo, con trattini. Altrimenti chiedi correzione.
2. Delega i passi seguenti a `{{ProjectSlug}}-git-publisher` ({{ModelGitPublisher}}).
3. Verifica `git status`: se il working tree non è pulito, fermati e segnalalo.
4. Esegui `git fetch origin`. Se `origin/{{IntegrationBranch}}` non esiste, fermati: il ramo `{{IntegrationBranch}}` va creato dall'utente da `{{ProductionBranch}}`.
5. Crea il ramo: `git switch -c <tipo>/<slug> origin/{{IntegrationBranch}}` e conferma il nome del ramo.
