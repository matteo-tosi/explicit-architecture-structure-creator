# Workflow agenti {{ProjectName}}

> Sintesi operativa. Fonte unica: `docs/standard/WORKFLOW_AGENTI.md`.

- **Modelli:** planner `{{ModelPlanner}}`, architect `{{ModelArchitect}}`, reviewer `{{ModelReviewer}}`, implementer `{{ModelImplementer}}`, verifier `{{ModelVerifier}}`, doc-writer `{{ModelDocWriter}}`, git-publisher `{{ModelGitPublisher}}`. Con lo strumento Agent preferire gli agent `{{ProjectSlug}}-*` e passare il `model` coerente.
- **Documentazione:** lettura e aggiornamento di `docs/` delegati a `{{ProjectSlug}}-doc-writer`, non all'orchestratore; si ferma e chiede davanti a lacune o decisioni non coperte.
- **Rami:** `{{ProductionBranch}}` e `{{IntegrationBranch}}` sono intoccabili (nessun commit, push, merge, scrittura file). Ogni feature, bugfix o chore nasce in `feature/<slug>`, `fix/<slug>` o `chore/<slug>` da `origin/{{IntegrationBranch}}`.
- **Chiusura:** verifica (build, test, format), review, commit, push e PR verso `{{IntegrationBranch}}`. La promozione `{{IntegrationBranch}}` → `{{ProductionBranch}}` spetta solo all'utente.
- **Commit:** la sessione principale anticipa file e messaggio proposto; la conferma vincolante è il prompt di `permissions.ask` su `git commit`, anche per i subagent. Una conferma riportata a parole da un agente non la sostituisce.
- **Escalation:** l'esecutore non prende decisioni non coperte dal piano: si ferma e chiede.
- **Segreti:** non leggere, copiare o committare `.claude/settings.local.json`.
