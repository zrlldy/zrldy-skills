# zrldy-skills

A collection of agent skills. The first one builds a hierarchy of agent documentation inside a software repository.

## Language

**Target repository**:
The software repository that a skill is run against.
_Avoid_: Project, codebase

**Doc tree**:
The hierarchy of `AGENTS.md` files in a target repository.
_Avoid_: Documentation system, docs architecture

**Earned directory**:
A directory that gets its own `AGENTS.md` because it has conventions, boundaries or traps that a directory listing does not reveal.
_Avoid_: Documented folder

**Bridge**:
A `CLAUDE.md` that only imports the neighbouring `AGENTS.md`.
_Avoid_: Pointer file, shim

**Recommendation**:
A proposed change to a target repository's organization or architecture that has not been applied.
_Avoid_: Fix, refactor
