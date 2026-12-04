---
name: deve
description: |
  deve, my local Kannika kind environment: check which build it runs, deploy a branch, PR
  or commit to it (only after an explicit go), and test on it. Use with the tester skill
  for any work on deve.
---

# deve

deve is a kind cluster `kannika` on the devbox's Docker, brought up with `task dev:up` from a
kannika-platform checkout. Resources are in `kannika-local`, components in `kannika-system`.
Paths come from `~/.config/fish/private.fish`; never put private hosts, paths or repo
names in tracked files.
For restore fault tests, use kannika-platform's `restore-fault-test` skill (`SCENARIO=rp,gmq`).

## What is running (read-only, always first)

- The banner on the console login page: "Running PR #N: <title> (<sha>)".
- The image IDs inside kind: `docker exec kannika-control-plane crictl images | grep kannika`.

## Deploy (only with a go)

1. Make your own worktree at the commit (never touch mine) and copy `.env` from my checkout.
2. Set `KNK_API_BUILD_MODE=source`. `local` needs an image that only exists on my machine.
3. Run `task dev:up SCENARIO=<scenario>` in the background and watch the log. A first build
   takes 20–40 minutes. If it hangs, kill exact PIDs: `pkill -f` also kills your own shell.

## Verify

Check that the banner shows the expected sha, and that the image IDs in kind match the
images you just built (`docker images`).
