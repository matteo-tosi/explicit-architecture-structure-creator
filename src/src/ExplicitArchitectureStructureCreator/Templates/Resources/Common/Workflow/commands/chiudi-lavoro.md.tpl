---
description: Chiude lo sviluppo del ramo corrente con verifica, review, commit, push e PR verso {{IntegrationBranch}}
---

> Ultimo aggiornamento: {{Date}}
> Fonte: `docs/standard/WORKFLOW_AGENTI.md`.

Applica separatamente codice **{{CodeLanguage}}**, commenti **{{CommentsLanguage}}** e documentazione **{{AiDocumentationLanguage}}**. I nomi modificabili usano parole intere, niente abbreviazioni. Commit e nomi di ramo restano in inglese.

1. Se il ramo corrente è `{{ProductionBranch}}` o `{{IntegrationBranch}}`, fermati: serve un ramo `feature/*`, `fix/*` o `chore/*`.
2. Lancia `{{ProjectSlug}}-verifier` ({{ModelVerifier}}). Se un controllo fallisce, fermati e riporta l'esito. Per modifiche solo documentali dichiara che build e test non sono stati eseguiti.
3. Lancia `{{ProjectSlug}}-doc-writer` ({{ModelDocWriter}}) indicando cosa è cambiato nel ramo (`git diff origin/{{IntegrationBranch}}`, file non tracciati) e la data odierna: legge e aggiorna `docs/` secondo `DOCUMENTAZIONE_OBBLIGATORIA.md`. Se riporta lacune, contraddizioni o decisioni non coperte, fermati e chiedi all'utente (una domanda alla volta); non colmarle tu. Non scrive la documentazione l'orchestratore.
4. Lancia `{{ProjectSlug}}-reviewer` ({{ModelReviewer}}) sul lavoro del ramo, documentazione inclusa, anche non ancora committato (`git status`, `git diff origin/{{IntegrationBranch}}`, file non tracciati). CRITICAL e HIGH bloccano: riportali all'utente.
5. **Mostra all'utente** file inclusi e messaggio di commit proposto e attendi un cenno prima di delegare: è un'anticipazione informativa, la conferma vincolante è il prompt del passo 6.
6. Lancia `{{ProjectSlug}}-git-publisher` ({{ModelGitPublisher}}) indicando file e messaggio: commit in inglese, `git push -u origin <ramo>`, PR con base `{{IntegrationBranch}}`. Il commit passa dal prompt `permissions.ask`, che l'utente approva direttamente; se lo nega, fermati.
7. Riporta all'utente URL della PR (o URL di confronto se `gh` manca) ed esiti reali dei controlli.
