# Refresh

The two constraints in [SKILL.md](SKILL.md) still apply. The companion skills in step 0b also run here, on the same plan and approval.

1. Take the hash from the root marker. List changes with `git diff --name-status <hash>` (includes uncommitted work) and `git status --short` (untracked files). The marker predates the files this skill writes, so compare those with the commit that brought in the marker instead (`git log -1 -S<hash> --format=%h -- AGENTS.md`). If no commit has the marker yet, count none of them as changed. If the hash is not in the repository (rebase, shallow clone), say so and run the full process from step 1 of [SKILL.md](SKILL.md), merging into the existing files.
2. For each changed path, check the `AGENTS.md` files above it. Find stale facts, dead paths and commands, directories that are newly earned, and files whose directory is gone.
3. Research (step 2 of SKILL.md) only for technologies added or upgraded in a major version.
4. Standards, following [standards.md](standards.md):
   - No `docs/engineering-standards.md`: ask whether to create it, and wait for the answer. If the user accepts, run its Discover pass, research the whole stack, draft as in step 4 of SKILL.md, and include in the plan the root Engineering principles block from [templates.md](templates.md).
   - File present: revisit standards only if manifests, lint or test config, instruction files or architecture changed. Human edits and recorded deviations stand. Propose baseline standards that are new, neither in the file nor listed as deviations or recommendations.
5. Show the plan as in step 5 of SKILL.md, including any deletions, then wait for approval.
6. Write and verify as in steps 6 and 7 of SKILL.md, using [templates.md](templates.md). Move the marker to the current `HEAD`; it covers the standards file too.

If nothing needs to change, say so, and offer to move the marker.
