---
description: Creates the work branch for a feature, a fix or a chore starting from origin/{{IntegrationBranch}}
argument-hint: <feature|fix|chore> <english-slug>
---

> Last updated: {{Date}}
> Source: `docs/standard/WORKFLOW_AGENTI.md`.

Arguments: `$ARGUMENTS`

Apply code **{{CodeLanguage}}**, comments **{{CommentsLanguage}}** and documentation **{{AiDocumentationLanguage}}** independently. Modifiable names use whole words without abbreviations. Commits and branch names stay in English.

1. Check that the type is `feature`, `fix` or `chore` and that the slug is English, lowercase, with hyphens. Otherwise ask for a correction.
2. Delegate the following steps to `{{ProjectSlug}}-git-publisher` ({{ModelGitPublisher}}).
3. Check `git status`: if the working tree is not clean, stop and report it.
4. Run `git fetch origin`. If `origin/{{IntegrationBranch}}` does not exist, stop: the `{{IntegrationBranch}}` branch must be created by the user from `{{ProductionBranch}}`.
5. Create the branch: `git switch -c <type>/<slug> origin/{{IntegrationBranch}}` and confirm the branch name.
