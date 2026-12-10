# Context for the git-push-develop-branch skill

- Project folder: `C:\repo\jhkweb`, holding the sibling Kelly repositories (each with its own git, `develop` and `main`).
- Include the jhkweb root repository (branch `develop`, remote `github.com/Scealic/jhkweb`) since 2026-12-07: the survey loop over `*/` does not reach it, so survey and push it as one more repository with `git -C .`, under the same rules.
- The scheduled task "end-of-day-commit-and-push" runs this skill from `C:\repo\jhkweb`.
- Report commit contents by their messages and Linear keys.
