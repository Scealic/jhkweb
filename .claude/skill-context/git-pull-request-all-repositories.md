# Context for the git-pull-request-all-repositories skill

- Project folder: `C:\repo\jhkweb`. The survey covers every sibling repository and the jhkweb root repository itself (remote `github.com/Scealic/jhkweb`); the others are under `github.com/jhkweb`.
- Target branch: `production` for VCS-Database-Content-Schema and VCS-Database-General-Schema, `main` for every other repository (the script picks `production` wherever the remote has one).
- Merge: yes. Merge the pull requests this skill opens into `main`, as merge commits, right after opening them (the maintainer's decision, 2026-12-28). Ask first for `production` (the two VCS schema repositories), which the decision did not cover.
- Name Kelly Tools For Revit (KTR) only in the pull requests of the `Kelly-Revit*` repositories and the jhkweb root; describe the code of every other repository without naming the application, and leave out KTR issue keys and `KTR` build codes there.
- Say "Major Version 4" / "Major Version 5" (or v4 / v5), never "Generation". Spell every name in full, no abbreviations (repository, configuration).
- No `Co-Authored-By` or "Generated with" line in any pull request.
