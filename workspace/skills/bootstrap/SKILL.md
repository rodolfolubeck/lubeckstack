---
name: bootstrap
description: Sync the workspace and every repository of the product at the start of a session, and report each one's state. Use at the start of a session in a multi-repository workspace.
disable-model-invocation: true
---

# Bootstrap

Read `workspace.json`. For the workspace folder and for each repository in it:

1. If the repository path does not exist, report it as MISSING (it can be cloned from its `remote`).
2. Otherwise run `git -C <path> fetch --prune`, then `git -C <path> status -sb`.

Report one line per repository: alias, current branch, whether it has local changes, and how far
ahead or behind its upstream it is. Quote any line that is MISSING, dirty or behind, and ask
whether the session should proceed. Do not edit files, pull, or start other work.
