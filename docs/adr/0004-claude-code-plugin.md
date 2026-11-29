# Also ship as a Claude Code plugin

We want Claude Code commands namespaced as `/zrldy-skills:<name>`, which Claude Code does for plugin skills. The repository is therefore also a plugin and its own marketplace through `.claude-plugin/`, reading the same `skills/` folder. The skills CLI stays for other agents. Neither manifest pins a version, so updates follow commits; the cost is two install routes to document, with different command names.
