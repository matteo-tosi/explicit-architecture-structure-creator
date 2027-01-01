# {{ProjectName}} agent workflow

> Operational summary. Single source: `docs/standard/WORKFLOW_AGENTI.md`.

- **Models:** planner `{{ModelPlanner}}`, architect `{{ModelArchitect}}`, reviewer `{{ModelReviewer}}`, implementer `{{ModelImplementer}}`, verifier `{{ModelVerifier}}`, doc-writer `{{ModelDocWriter}}`, git-publisher `{{ModelGitPublisher}}`. With the Agent tool prefer the `{{ProjectSlug}}-*` agents and pass the matching `model`.
- **Documentation:** reading and updating `docs/` is delegated to `{{ProjectSlug}}-doc-writer`, not to the orchestrator; it stops and asks when facing gaps or uncovered decisions.
- **Branches:** `{{ProductionBranch}}` and `{{IntegrationBranch}}` are untouchable (no commit, push, merge, file write). Every feature, bug fix or chore is born in `feature/<slug>`, `fix/<slug>` or `chore/<slug>` from `origin/{{IntegrationBranch}}`.
- **Closing:** verification (build, tests, format), review, commit, push and PR towards `{{IntegrationBranch}}`. Promoting `{{IntegrationBranch}}` → `{{ProductionBranch}}` is up to the user only.
- **Commit:** the main session shows the files and the proposed message in advance; the binding confirmation is the `permissions.ask` prompt on `git commit`, also for subagents. A confirmation reported verbally by an agent does not replace it.
- **Escalation:** the executor takes no decision not covered by the plan: it stops and asks.
- **Secrets:** do not read, copy or commit `.claude/settings.local.json`.
