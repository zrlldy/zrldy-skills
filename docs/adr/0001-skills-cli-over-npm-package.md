# Distribute through the skills CLI, not our own npm package

We want these skills installable with `npx`. We use `npx skills add zrlldy/zrldy-skills`, which reads `skills/<name>/SKILL.md` straight from GitHub, instead of publishing an npm package with our own installer. This avoids installer code and a publish step; the cost is a dependency on a third-party CLI and its layout rules.
