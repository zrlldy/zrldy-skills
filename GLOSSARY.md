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
A `CLAUDE.md` that imports the neighbouring `AGENTS.md`. One the skill creates holds only that import; an existing one keeps its content.
_Avoid_: Pointer file, shim

**Standard**:
A statement of how code in a target repository should be written, as opposed to how it is written today. Every standard is either a rule or a guideline.
_Avoid_: Best practice, policy

**Rule**:
A standard that is mandatory.
_Avoid_: Requirement, mandate

**Guideline**:
A standard that is advisory and can be set aside with a reason.
_Avoid_: Recommendation, suggestion

**Source label**:
The recorded origin of a standard.
_Avoid_: Provenance, category

**Baseline**:
The standards the skill brings to every target repository, which that repository's explicit preferences override.
_Avoid_: Defaults, philosophy

**Recommendation**:
A proposed change to a target repository, including a proposed standard, that the user has not approved or that has not been applied.
_Avoid_: Fix, refactor

**Guardrail**:
A check that blocks a security violation, either in code entering a target repository or in what a coding agent does there. A security expectation no check can enforce is a rule or guideline, not a guardrail.
_Avoid_: Control, safeguard

**Existing finding**:
A security violation or banned construct already present in a target repository or its history when the guardrail or ban against it is introduced. It is reported rather than blocked.
_Avoid_: Legacy issue, security debt

**Ban**:
A rule that forbids a code construct coding agents often misuse in a target repository's stack, or a crossing of a boundary the user names, backed by a cited source or user preference, naming its replacement and enforced by a check.
_Avoid_: Guardrail, anti-pattern, lint rule

**Sanctioned exception**:
A named place in a target repository where a banned construct is allowed.
_Avoid_: Allowlist, escape hatch
