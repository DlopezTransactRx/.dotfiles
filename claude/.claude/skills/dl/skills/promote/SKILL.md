---
name: promote
description: Ship work up a level. "/promote Dev" commits the user's changes on feature/dlopez, pushes, watches CI, and on success opens a PR to Development (in Snowflake admin repos it commits on Development itself, pushes, watches the plan CI, and opens the Development → Production PR). "/promote Prod" only creates the Development → Production PR and opens it for the user to merge. A bare /promote in a Snowflake admin repo means Dev. Run ONLY when the user explicitly types /promote or asks to promote to Dev/Development or Prod/Production — never on your own, never because work looks finished.
argument-hint: "<Dev | Prod>"
---

# promote: ship to Development or Production

The script is `~/.claude/skills/dl/scripts/ci.sh`. Run it from the repo root.

**Never commit directly to `Development` or `Production`.** Changes reach `Development` only through a PR from `feature/dlopez`. `Production` only gets a PR from `Development`. Never force-push, never merge.

**Exception: Snowflake admin repos.** In these repos `Development` is the feature branch. Commit on `Development` and push to it directly. CI on `Development` runs only a `terraform plan`, not a real change. The PR goes `Development` → `Production`. `Production` is still never committed to. `ci.sh dev-check` decides this by repo name and prints `FLOW=admin` or `FLOW=feature`:
- Admin (`FLOW=admin`): `ras-snowflake-admin-access`, `-platform`, `-security`, `-serviceaccounts`, `-users`, `SnowflakeWHAdministration`, and any new `ras-snowflake-admin-*` repo.
- Not admin: the Modules repos (`ras-snowflake-admin-modules`, `SnowflakeWHAdministration-Modules`). They keep the normal `feature/dlopez` flow.

Normalize the argument with `ci.sh branch-name <arg>`. `Dev` means `Development` and `Prod` means `Production`. With no argument, run `ci.sh dev-check`: if it prints `FLOW=admin`, treat it as `/promote Development` and say so in one line; otherwise (including `FLOW=feature` or an error), ask which. With any other value, ask which.

## /promote Development

This is the only mode that commits.

1. **Check.** `ci.sh dev-check`. On error, report it and stop. Note the `FLOW=` value. It picks the branch names below:

   | | `FLOW=feature` | `FLOW=admin` |
   |---|---|---|
   | WORK (commit here) | `feature/dlopez` | `Development` |
   | BASE (PR target) | `Development` | `Production` |

2. **Branch.** `ci.sh work-branch`. With `FLOW=feature` it switches to `feature/dlopez`. With `FLOW=admin` it switches to `Development` and pulls the latest (fast-forward only). Uncommitted changes carry over. If git refuses (a conflict, or local `Development` has diverged from origin), stop and report it.
3. **Stage.** Run `git status --short`. Stage the files that belong to this work, by name. Never stage `.env`, secrets, `*.tfstate`, `.terraform/`, or build output. If an untracked file's ownership is unclear, ask first. Show `git diff --cached --stat`. If nothing is staged, say so and stop.
4. **Commit.** Follow the "Commit messages" rules in `~/.claude/me.md`: a subject in plain words, imperative mood, under 60 characters. Add 1-2 sentences on why only if the subject doesn't say it. Include the attribution trailer if the session provides one.
5. **Push.** `git push -u origin <WORK>`. If the push is rejected, stop and report it.
6. **Watch CI.** Follow the `dl:watchci` skill for branch `<WORK>`. It opens the finished run itself. With `FLOW=admin` this run is the `terraform plan`.
7. **On success, open the PR.**
   - If `ci.sh pr-url <WORK> <BASE>` returns a URL, reuse that PR. The new commit is already on it.
   - Otherwise run `gh pr create --base <BASE> --head <WORK> --title "<title>" --body "<body>"`. With `FLOW=feature` the title is the commit subject. With `FLOW=admin` it's a plain summary of what's shipping. Write the body with the `ras-dev-toolkit:create-git-commit` skill if it's available. Otherwise use a one-paragraph plain summary followed by the technical detail. With `FLOW=admin`, cover every commit in `ci.sh prod-check`, not only the new one.
   - Then `open "<PR_URL>"`.
8. **On failure**, report watchci's root cause. Don't create the PR, and don't start fixing anything.

Report as a numbered list: commit sha + subject, CI result, what changed, PR URL (or why there isn't one). Next step for the user: with `FLOW=feature`, merge the PR, then `/watchci Dev`. With `FLOW=admin`, merge the PR, then `/watchci Prod`.

## /promote Production

This mode creates the PR and opens it. Nothing else: no commit, no pull, no CI watch. It works the same in admin repos. There `/promote Dev` already opens this PR, so running this mode just finds that PR and opens it again.

1. **Check.** `ci.sh prod-check` lists the commits `Development` has that `Production` doesn't. On `NOTHING` (exit 3), say there's nothing to promote and stop.
2. **PR.**
   - If `ci.sh pr-url Development Production` returns a URL, reuse that PR.
   - Otherwise run `gh pr create --base Production --head Development --title "<plain summary of what's shipping>" --body "<body>"`. The body is a plain one-line-per-change summary of the listed commits, then the commit list. No PHI or secrets.
3. **Open it.** `open "<PR_URL>"`.

Report in 2-3 lines: the PR URL, how many commits it carries, and a plain summary. Next step for the user: merge the PR, then `/watchci Prod`.
