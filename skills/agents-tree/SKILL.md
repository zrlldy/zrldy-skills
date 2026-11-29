---
name: agents-tree
description: Build or refresh a hierarchy of AGENTS.md files for a repository, with researched architecture recommendations.
disable-model-invocation: true
---

# agents-tree

Build a **doc tree** in the target repository: `AGENTS.md` files that let a coding agent navigate, follow the architecture and debug without rediscovering the project.

Two rules hold in every step:

- **Documentation only.** Write `AGENTS.md`, `CLAUDE.md` bridges and `docs/architecture-recommendations.md`. Every other file stays untouched; source moves and renames become recommendations.
- **Evidence only.** An `AGENTS.md` states what the repository does today, as shown by code, tests, config or git history. Anything it *should* do goes in the recommendations file.

## 0. Choose the path

Read the root `AGENTS.md`. If it contains an `<!-- agents-tree: reviewed <hash> -->` marker, follow [refresh.md](refresh.md). Otherwise continue below.

## 1. Survey

Read the manifests, build and test config, CI workflows, entry points, existing agent and human docs (`AGENTS.md`, `CLAUDE.md`, `.claude/CLAUDE.md`, README, `docs/`), the directory tree and recent git history. Skip dependencies, build output, vendored and generated code. If you can dispatch subagents and the repository is large, give each one a subtree; otherwise go subtree by subtree.

Done when you can name the stack, every command, and the purpose of every source directory in scope.

## 2. Research

If web access is available, search for current guidance on architecture and folder organization for the detected stack and versions. Prefer official framework and language documentation, then well-established sources. Record the URL for each finding. Send only public technology names and versions in queries: no repository name, code or internal identifiers.

If web access is unavailable, say so in the plan and in the recommendations file, and compare the repository against its own conventions only.

Done when each major technology has a cited source or is marked unresearched.

## 3. Map earned directories

The root always gets a file. A subdirectory is **earned** when it has conventions, boundaries or traps that a directory listing does not reveal. Leave all others to their parent.

Done when every source directory is marked earned (with the reason) or skipped.

## 4. Plan, then stop

Show the user:

- each file to create or edit, with the reason
- for existing files, what is added and any conflict between them and the code
- the recommendations, one line each

Then end your turn and wait for approval. Write nothing before the user approves this plan.

## 5. Write

Use the shapes and size caps in [templates.md](templates.md).

Existing files hold human work, so merge into them: keep their text, add what is missing, and report conflicts for the user to resolve. A file already over its cap keeps its content; report it.

Put a **bridge** beside each `AGENTS.md` so Claude Code loads it:

| Beside the `AGENTS.md` | Action |
|---|---|
| No `CLAUDE.md` | Create `CLAUDE.md` containing only `@AGENTS.md` |
| `CLAUDE.md` with content | Add an `@AGENTS.md` line at the top; keep everything else in place |
| `CLAUDE.md` already imports or symlinks to `AGENTS.md` | Leave it |

Record the output of `git rev-parse HEAD` in the root marker. Omit the marker if the repository has no commits.

## 6. Verify

- Every path and link written in the tree exists.
- Every command is defined in a manifest, script, config or CI file.
- Every directory with a new `AGENTS.md` has a bridge.
- `git status` shows changes only to the files in the approved plan (plus any that were already changed before you started).

Run tests, builds or other project commands only if the user approves each one. Report which commands were run and which were only found defined.

Done when every check passes. Finish by listing the files written, unresolved conflicts and anything unverified.
