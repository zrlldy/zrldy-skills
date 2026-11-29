# agent-bans researches bans on each run instead of shipping a list

agent-bans ships no ban list: each run searches the web for the target repository's stack, and a ban needs a cited source, a replacement and a check a tool can run, then the user's approval. A fixed list would be repeatable and work offline but would go stale and impose one team's choices on every stack; the cost is results that vary between runs, no new bans without web access and web content the skill must treat as untrusted.
