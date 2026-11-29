# Baseline

The standards brought to every target repository. Copy them word for word into the matching sections of `docs/engineering-standards.md`, except where the user drops or changes one or the repository overrides it (see [standards.md](standards.md)). Skip any that an existing standards file lists under Deviations, or that the recommendations file lists. Philosophy is framing, so it takes no status or label.

## Philosophy

Write code for the developer who maintains it tomorrow. The best implementation is the simplest correct one that respects the architecture, states its intent and stays easy to change.

## Coding principles

- Rule [baseline]: Write the simplest code that correctly meets the stated requirement. Simple means least necessary complexity, not fewest characters.
- Rule [baseline]: Add an abstraction, layer, interface, base class, wrapper, option or dependency only for a need that exists now.
- Rule [baseline]: State each business rule in one place.
- Rule [baseline]: Remove dead code that your change creates.
- Guideline [baseline]: Give each function and module one clear responsibility. Group what changes together and separate unrelated business concerns.
- Guideline [baseline]: Keep control flow flat. Use early returns where they read more clearly.
- Guideline [baseline]: Choose obvious code over clever code, and optimize after measuring.
- Guideline [baseline]: Make side effects visible and handle each error deliberately.

## Boundaries and architecture

- Rule [baseline]: Keep module boundaries and recorded architectural decisions. Propose a change before making it.
- Rule [baseline]: Keep dependencies between modules acyclic.
- Guideline [baseline]: Hide implementation details behind each module's public surface, so it can be tested on its own.
- Guideline [baseline]: Keep business rules independent of transport, presentation, persistence and framework details where that separation solves a real problem. A full Clean Architecture layout is not a goal.

## Pattern selection

- Guideline [baseline]: A pattern must solve a problem the code has now and be worth its maintenance cost. One feature using it does not require the next one to.
- Guideline [baseline]: Add a service to coordinate a business operation or several responsibilities.
- Guideline [baseline]: Add a repository for a persistence boundary that callers benefit from.
- Guideline [baseline]: Add an action for a distinct application operation worth isolating.
- Guideline [baseline]: Add a DTO where an explicit data contract helps.
- Guideline [baseline]: Add an interface for real substitution or dependency inversion.
- Guideline [baseline]: Add an event for decoupled reactions or asynchronous work.
- Guideline [baseline]: Add a factory when creating an object is itself complex.

## Naming

- Rule [baseline]: Name each thing for what it does or represents, in the language's and framework's casing: `calculateNetPay` over `process`.
- Guideline [baseline]: Use `data`, `temp`, `result`, `item`, `handler`, `manager`, `helper`, `common` or `utils` only where the context gives the word one clear meaning.
- Guideline [baseline]: Add a prefix or suffix only when it tells the reader something.

## Readability and comments

- Rule [baseline]: Make code explain itself through names, structure and control flow. When code needs explaining, improve the code first.
- Rule [baseline]: Comment only why: a business rule or regulation, a technical constraint or workaround, a surprising decision, a security constraint, or the reasoning of a non-obvious algorithm. Keep it short and true as the code changes.
- Rule [baseline]: Leave out comments and doc blocks that repeat what the code, names, types or signatures already say, including decorative section headers.
- Rule [baseline]: Keep existing comments that record business rules, constraints or decisions. Read a comment's purpose before removing it.
- Guideline [baseline]: Check that another developer could follow and debug the code without asking its author or tracing needless layers.

## Refactoring

- Rule [baseline]: Refactor for a clear present benefit, and keep unrelated refactoring out of a change.
- Rule [baseline]: Apply these standards to new and changed code.
- Guideline [baseline]: Where a convention causes problems, explain them and propose an improvement.
