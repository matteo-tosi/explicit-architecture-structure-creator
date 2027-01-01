---
description: Closes the development of the current branch with verification, review, commit, push and PR towards {{IntegrationBranch}}
---

> Last updated: {{Date}}
> Source: `docs/standard/WORKFLOW_AGENTI.md`.

Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. Modifiable names use whole words without abbreviations. Commits and branch names stay in English.

1. If the current branch is `{{ProductionBranch}}` or `{{IntegrationBranch}}`, stop: a `feature/*`, `fix/*` or `chore/*` branch is required.
2. Run `{{ProjectSlug}}-verifier` ({{ModelVerifier}}). If a check fails, stop and report the outcome. For documentation-only changes state that build and tests were not run.
3. Run `{{ProjectSlug}}-doc-writer` ({{ModelDocWriter}}) telling it what changed in the branch (`git diff origin/{{IntegrationBranch}}`, untracked files) and today's date: it reads and updates `docs/` according to `DOCUMENTAZIONE_OBBLIGATORIA.md`. If it reports gaps, contradictions or uncovered decisions, stop and ask the user (one question at a time); do not fill them yourself. The orchestrator does not write the documentation.
4. Run `{{ProjectSlug}}-reviewer` ({{ModelReviewer}}) on the work of the branch, documentation included, even when not yet committed (`git status`, `git diff origin/{{IntegrationBranch}}`, untracked files). CRITICAL and HIGH block: report them to the user.
5. **Show the user** the included files and the proposed commit message and wait for a go-ahead before delegating: this is an informative preview, the binding confirmation is the prompt of step 6.
6. Run `{{ProjectSlug}}-git-publisher` ({{ModelGitPublisher}}) giving files and message: commit in English, `git push -u origin <branch>`, PR with base `{{IntegrationBranch}}`. The commit goes through the `permissions.ask` prompt, which the user approves directly; if the user denies it, stop.
7. Report to the user the PR URL (or the compare URL if `gh` is missing) and the real outcomes of the checks.
