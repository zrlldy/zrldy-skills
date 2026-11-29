# Templates

Omit any section that has no evidence. Link to existing docs instead of copying them. Write what an agent cannot learn from one listing or one config file.

## Root `AGENTS.md` (about 150 lines at most)

```markdown
<!-- agents-tree: reviewed <commit-hash> -->
# <name>

<What the system does and its stack, in a few lines.>

## Engineering principles
Mandatory. Read [docs/engineering-standards.md](docs/engineering-standards.md) before adding a module, layer, abstraction or dependency, or changing architecture.
- Write the simplest code that correctly meets the requirement; add structure only for a present need.
- Keep module boundaries and recorded architectural decisions; propose a change before making it.
- Name things for what they do or represent, following this repository's conventions.
- Make code explain itself; comment only why.

## Map
- `path/`: purpose. [Details](path/AGENTS.md) (link only where that file exists)

## Commands
- <task>: `<command>`

## Architecture
- <Principle the code follows today>, as seen in `<path>`

## Debugging
- <Symptom>: look in `<path>`, because <cause>
```

## Nested `AGENTS.md` (about 60 lines at most)

```markdown
# <directory>

<Responsibility, in one or two lines.>

## Conventions
## Boundaries
<What may depend on this, what it may depend on.>
## Traps
## Standards
- Rule [source label]: <standard that applies to this module only>
## Debugging
- <Symptom>: look in `<path>`, because <cause>
```

A nested file adds to its parents; state each fact and standard in one file only.

The root principles block summarises approved rules in about 10 lines; their status and source labels stay in the standards file. Drop or reword a line whose standard was dropped, changed or made a guideline. Omit the block if there is no standards file.

## `docs/architecture-recommendations.md`

If the file exists, merge into it. Open with the line: "Proposals only. None of this is current practice until implemented." If research was unavailable, say so here.

```markdown
## <Recommendation>
- Current: <what the code does, with paths>
- Proposed: <change>
- Why: <benefit and cost>
- Source: <source label, plus URL if researched; omit if it rests only on the code under Current>
```

Reference this file from the root `AGENTS.md` as proposals, not rules.
