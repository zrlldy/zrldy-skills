# Engineering standards

How to discover, decide and write the **standards** of a target repository: how its code should be written. A standard is a **rule** (mandatory) or a **guideline** (advisory). The two constraints in [SKILL.md](SKILL.md) still apply.

## Discover

Establish, with file paths as evidence:

- languages, frameworks and libraries, with versions from manifests and lockfiles
- architecture and design patterns in use, and where each kind of new code belongs
- naming and style, from lint and format config and representative source files in each module
- error handling, validation, dependency wiring and where business logic lives
- testing practice: tools, layout, naming and what gets tested
- stated preferences: instruction files, contributing and style docs, decision records, review templates

A **user preference** is something the user says during this run or an instruction committed in the target repository (a source comment is code, not an instruction). Personal files such as `~/.claude/CLAUDE.md`, `CLAUDE.local.md` and other untracked instructions belong to one developer, so their content stays out of the target repository.

Existing code shows what is done, which is not always what should be done.

## Agents

If you can dispatch subagents and the repository is large, use these four. Otherwise do the same four passes yourself, in this order. Subagents report findings; you alone write files and settle contradictions between their reports.

| Agent | Step in SKILL.md | Reports |
|---|---|---|
| Style analyst | 1 | Conventions for naming, readability, comments, errors, validation and tests, each with paths |
| Architecture assessor | 1 | Architecture, boundaries and patterns, and whether each pattern earns its cost |
| Researcher | 2 | Stack-specific guidance with URLs, under the query limits in step 2 of SKILL.md |
| Reviewer | 4, on the finished draft | Unsupported, contradictory, duplicated or worthless standards |

Research only what depends on the stack: language and framework conventions, naming, error handling, testing, security, performance, dependency management and code organization. General principles are already in [baseline.md](baseline.md).

## Decide

Give every standard a status and one **source label**:

| Source label | Origin | Status |
|---|---|---|
| user preference | Said in this run, or a committed instruction | Rule, or guideline if worded as advice |
| repository convention | Code, tests or config | Rule if CI or a linter enforces it, otherwise guideline |
| baseline | [baseline.md](baseline.md) | As marked there |
| framework guidance | Official docs, with URL | Guideline |
| general practice | Reputable source, with URL | Guideline |

The user can change any status when approving the plan.

When sources disagree, the higher one wins: user preference, repository convention, baseline, framework guidance, general practice. Show each conflict in the plan, including documentation that contradicts the code. Where the winner harms security, correctness or maintainability, state the trade-off and let the user decide. An accepted override goes under Deviations with its reason.

A proposed standard stays a **recommendation** until the user approves it. Problematic conventions and existing code that breaks a rule become recommendations too.

## Write

`docs/engineering-standards.md` is the source of truth, at most about 250 lines. A file already over that keeps its content; report it. Use these sections, omitting any with nothing to say:

```markdown
# Engineering standards

Each standard is a Rule (mandatory) or a Guideline (advisory), with its source in brackets. Standards apply to new and changed code.

## Philosophy
## Coding principles
## Boundaries and architecture
## Where new code goes
## Pattern selection
## Naming
## Error handling and validation
## Testing
## Security, performance and dependencies
## Readability and comments
## Refactoring
## Stack-specific
## Deviations
- <Standard set aside>: <what applies instead>, because <reason>
```

- Format: `- Rule [source label]: <statement>`, plus the URL for researched standards.
- Cover only what the repository has. Naming candidates: variables, constants, functions, classes, interfaces, types, enums, database tables and columns, API endpoints, services, repositories, actions, components, files, directories and tests.
- Outside the baseline, keep a pattern-selection line only for a pattern the repository uses or is likely to need.
- Where an existing standards doc covers a topic, link to it and add only what is missing. Where a linter or formatter enforces a standard, point to its config.
- List every baseline standard that the user drops or changes, or the repository overrides, under Deviations, so a refresh leaves it that way. Record "user choice" if no reason is given. A reworded standard is labelled user preference; a status-only change keeps baseline.
- Standards that apply to one module go in that directory's `AGENTS.md`, in the same format.
