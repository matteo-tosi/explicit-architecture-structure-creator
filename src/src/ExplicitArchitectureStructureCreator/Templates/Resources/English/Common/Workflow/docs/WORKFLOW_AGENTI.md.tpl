# Agent workflow

> Last updated: {{Date}}

Single source for the work of the main session and the subagents. Business rules stay in the sheets of `docs/business-logic/`; here we decide **who does what, with which model and on which branch**.

## Principle

- **Decision, analysis, planning, review** → roles `planner`, `architect`, `reviewer`: they need the most capable models.
- **Pure execution** (implement from a plan, build/test, git, PR) → roles `implementer`, `verifier`, `doc-writer`, `git-publisher`: lighter models are enough.
- The model of every role is in the `model:` field of `.claude/agents/{{ProjectSlug}}-<role>.md`: to change it, edit that field and the phase table.
- If the executor meets a decision not covered by the plan, it **stops** and reports to the higher level or to the user (see "Do not invent decisions" in `CLAUDE.md`).

## Branches

| Branch | Role | Rule |
|---|---|---|
| `{{ProductionBranch}}` | production | untouchable: no direct commit, push, merge or file change |
| `{{IntegrationBranch}}` | integration | untouchable: receives only PRs |
| `feature/<slug>` | new feature | created from `origin/{{IntegrationBranch}}` |
| `fix/<slug>` | bug fix | created from `origin/{{IntegrationBranch}}` |
| `chore/<slug>` | configuration, documentation, tooling | created from `origin/{{IntegrationBranch}}` |

Slug in English, lowercase, with hyphens. Promoting `{{IntegrationBranch}}` → `{{ProductionBranch}}` is a PR made **by the user only**.

## Phases

| # | Phase | Agent | Model |
|---|---|---|---|
| 1 | Analysis and plan | `{{ProjectSlug}}-planner` | {{ModelPlanner}} |
| 1 | Check of architectural boundaries | `{{ProjectSlug}}-architect` | {{ModelArchitect}} |
| 2 | Branch creation (`/avvia-lavoro`) | `{{ProjectSlug}}-git-publisher` | {{ModelGitPublisher}} |
| 3 | Test-first implementation from an approved plan | `{{ProjectSlug}}-implementer` | {{ModelImplementer}} |
| 4 | Build, test, format verification | `{{ProjectSlug}}-verifier` | {{ModelVerifier}} |
| 4b | Reading and updating the documentation in `docs/` | `{{ProjectSlug}}-doc-writer` | {{ModelDocWriter}} |
| 5 | Diff review | `{{ProjectSlug}}-reviewer` | {{ModelReviewer}} |
| 6 | Commit, push, PR towards `{{IntegrationBranch}}` (`/chiudi-lavoro`) | `{{ProjectSlug}}-git-publisher` | {{ModelGitPublisher}} |
| 7 | Promotion `{{IntegrationBranch}}` → `{{ProductionBranch}}` | user | n/a |

`{{ProjectSlug}}-doc-writer` writes only under `docs/`, follows [DOCUMENTAZIONE_OBBLIGATORIA.md](DOCUMENTAZIONE_OBBLIGATORIA.md) and does not decide business rules: facing gaps or contradictions it stops and reports the question. The orchestrator gives it what changed and the date; the agent returns the touched files. It does not commit.

Whoever delegates with the Agent tool always passes the `model` matching the table.

## Commit and PR

- **Every commit needs the user's approval** through the `permissions.ask` prompt on `git commit` in `.claude/settings.json`, which should reach the user even when the command is launched by a subagent: verify it in your own environment. A confirmation reported verbally by an orchestrator cannot be verified by a subagent and does not replace the prompt.
- The main session shows the user the included files and the proposed message before delegating.
- Commits and branch names **in English**; format `<type>: <description>` with type `feat|fix|refactor|docs|test|chore`.
- The PR targets `{{IntegrationBranch}}` and uses `.github/pull_request_template.md`.
- Before the PR: build, tests and format verification green (commands in `CLAUDE.md`), or state that they were not run (documentation-only changes).
- Documentation updated in the same work ([DOCUMENTAZIONE_OBBLIGATORIA.md](DOCUMENTAZIONE_OBBLIGATORIA.md)).

## Enforcement

- Project hooks in `.claude/hooks/` (they need Node.js; they also apply to subagents): they block commit, push, merge, rebase, `reset --hard`, force push, deletion or rewriting of `{{ProductionBranch}}`/`{{IntegrationBranch}}`, `gh pr merge` and `gh pr create` without `--base {{IntegrationBranch}}`. The check follows chained commands (`&&`, `;`, `|`), branch changes and `git -C`/`cd`. Hook messages are written in Italian.
- File writes (Write, Edit, NotebookEdit) are blocked on the current protected branch. Writes through the shell (redirect, `sed -i`, `Set-Content`) stay **not covered**.
- The hooks are fail-open: if the input cannot be interpreted or git does not answer, the command goes through. They do not cover git aliases or external scripts.
- `permissions.deny` in `.claude/settings.json` for force push, direct pushes to `{{ProductionBranch}}`/`{{IntegrationBranch}}`, `gh pr merge` and reading `settings.local.json`.
- Local hooks **do not replace** the branch protection on the GitHub side (mandatory PR on `{{ProductionBranch}}` and `{{IntegrationBranch}}`), which is a prerequisite to set by hand.
- `.claude/settings.local.json` holds personal settings and secrets: it belongs in `.gitignore`.

## Open points

- Branch protection on GitHub to set by hand.
- The `ask` rule on `git commit*` covers only the command with a direct prefix: variants such as `git -C <path> commit` or `git -c k=v commit` may not match the pattern.
- The `model:` values must be accepted by your own Claude Code environment (aliases such as `sonnet`, `haiku`, `opus`, `inherit` or a full model ID).
- No CI: verification is local.
