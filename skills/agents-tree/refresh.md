# Refresh

The documentation-only and evidence-only rules in [SKILL.md](SKILL.md) still apply.

1. Take the hash from the root marker. List changes with `git diff --name-status <hash>` (includes uncommitted work) and `git status --short` (untracked files). If the hash is not in the repository (rebase, shallow clone), say so and run the full process from step 1 of [SKILL.md](SKILL.md), merging into the existing files.
2. For each changed path, check the `AGENTS.md` files above it. Find stale facts, dead paths and commands, directories that are newly earned, and files whose directory is gone.
3. Research (step 2 of SKILL.md) only for technologies added or upgraded in a major version.
4. Show the plan as in step 4 of SKILL.md, including any deletions, then wait for approval.
5. Write and verify as in steps 5 and 6 of SKILL.md, using [templates.md](templates.md). Move the marker to the current `HEAD`.

If nothing needs to change, say so, and offer to move the marker.
