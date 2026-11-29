# Research

Search the web fresh on every run, for each language, framework and major library from the survey, at its installed version. The skill ships no ban list.

## Look for

- constructs the framework's own docs call misused, a last resort, deprecated or unsafe
- constructs that engineers who run coding agents on real codebases report agents overusing or copying
- the stack linter's restrict rules and published plugins that already detect them

One illustration of the shape, to be proven for this stack like any candidate: Lauren Tan reports banning React's `useEffect` in product code, allowing it only inside some framework APIs, with lint errors that tell the agent to fix the root cause ([talk](https://ai.engineer/code/2026/talks/lauren-tan)).

## Proof bar

- **Source:** official documentation, or a named engineer with first-hand experience, whose page you opened and which says what you cite. A search snippet or generated summary only points you to a source.
- **Replacement:** concrete code that works at the installed version. "Be careful" is not a replacement.
- **Check:** a rule a tool decides the same way every time. Judgement calls are guidelines.

A ban is as narrow as its source. Where the source condemns one use of a construct, ban that use; where it allows some places, propose them as sanctioned exceptions.

## Count current uses

Search the repository's source files and label the number approximate.

## Without web access

Say so and propose no new bans. A rerun still proves the existing checks.
