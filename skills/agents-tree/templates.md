# Templates

Omit any section that has no evidence. Link to existing docs instead of copying them. Write what an agent cannot learn from one listing or one config file.

## Root `AGENTS.md` (about 150 lines at most)

```markdown
<!-- agents-tree: reviewed <commit-hash> -->
# <name>

<What the system does and its stack, in a few lines.>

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
## Debugging
- <Symptom>: look in `<path>`, because <cause>
```

A nested file adds to its parents; state each fact in one file only.

## `docs/architecture-recommendations.md`

If the file exists, merge into it. Open with the line: "Proposals only. None of this is current practice until implemented." If research was unavailable, say so here.

```markdown
## <Recommendation>
- Current: <what the code does, with paths>
- Proposed: <change>
- Why: <benefit and cost>
- Source: <URL, or "repository convention">
```

Reference this file from the root `AGENTS.md` as proposals, not rules.
