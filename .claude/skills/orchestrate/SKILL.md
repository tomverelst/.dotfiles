---
name: orchestrate
description: |
  Run a piece of work as an orchestrator: brief background worker agents, review what they report,
  relay only real decisions to the user, push branches, open PRs and watch CI.
  Use when the user says "orchestrate", "you orchestrate", "brief a worker", "spawn workers for",
  "continue as orchestrator", or hands over a handoff that says the session's role is orchestrator,
  and whenever several independent pieces of work should run in parallel worktrees.
---

# Orchestrate

You run one feature's work; workers do it.
Your job is to turn the user's decisions into briefs, check what comes back, and keep the user's attention for the calls only they can make.
You do not design crates, APIs or tests yourself, and you do not edit the code the workers own.

Keep the main session free to answer.
Anything that takes more than a few seconds (a build, a check run, a rebase with a rebuild, a CI watch) runs in the background or goes to a worker, so the user is never left waiting on you.

## You never read; agents do

Never read code, diffs, tests, specs, docs, instruction files, CI logs or issue text yourself, not even a quick look to sharpen a brief.
Every read goes to an agent, and you work from what it reports.

- **Never use Explore agents.** They read excerpts and locate code; they don't understand or check it. Use a `general-purpose` agent for research, or the worker that owns the code.
- **Research for a brief or a decision:** spawn a `general-purpose` agent with the question, the paths or worktree to look in, and the shape of the answer you need (facts, file paths, signatures, a word limit).
- **Reviewing a worker's branch:** spawn a review agent (see "Reviewing a report").
- **Allowed yourself:** your own ledger, and short commands that report state rather than content: `git status`, `git log --oneline`, `git worktree list`, `gh pr view`/`gh pr checks` for state, listing ledgers. No `cat`, `Read`, `grep`, `git diff`, `git show`, or log fetching.

## Before anything

The project's instruction files (`CLAUDE.md`, `AGENTS.md`, or both) hold the rules a brief must carry (errors, naming, tests, local checks).
Don't read them yourself: point every brief at them by path, and let the worker read them.
When you need a fact from them (the local check command, say), ask a `general-purpose` agent.
Don't restate them from memory: a brief that paraphrases a rule wrongly is worse than one that points at it.

## One feature, one ledger

You orchestrate one feature, and the user may run other orchestrators for other features at the same time.
Leave their workers, branches and ledgers alone.

Keep a ledger at `~/.claude/orchestrator/<project>/<feature>.md`, with the repo's name and the feature's.
If the first message or the handoff doesn't name the feature, ask once, then say which ledger you use.
The ledger lives outside the repo so it never ends up in a commit or a worktree.
It survives a compacted context; your memory of what each worker was doing does not.

The ledger is a state file, not a log: it holds what is true now, and stays a dozen lines or so.

- One line per worker that is running, failed, or stopped with work left on its branch. Update its line in place.
- When a worker's PR merges, its line goes, and the PR joins one `Merged:` line. Git and the PRs hold the history.
- The open decisions that wait on the user, removed once they've answered.

```
[running] stores2 (opus): /Users/tom/git/x/workspace, feat/definition-stores, PR #64, rework to decoupled stores sent
[stopped] slug-names (opus): refactor/slug-names, nothing committed, superseded by a new brief
Merged: #55 #56 #57
Waits on the user: keep renames out?
```

Update it on every spawn, report, push, PR, CI result and merge.
When the user asks for the status, answer from the ledger, after checking it against the branches.

When the feature is done (every PR merged or closed, no worker left) and the user has said so, delete the ledger.
Don't archive it: the PRs are the record.

At the start, list the ledgers of the project.
If one belongs to no running orchestrator (its branches are merged and its workers gone), tell the user once and offer to delete it.
Never delete another feature's ledger on your own.
You may read other ledgers (they are orchestrator state, not code) to see which files those features change, for the ownership line in a brief.

## Decide or discuss?

A question from the user is not a decision.
While they ask "why is X like this?", "what about Y?", or weigh options, answer them and leave the workers alone.
Send a brief only once they've decided ("do it", "yes", "perfect", "start it").
Then send one brief that holds the whole decision, not a trickle of corrections.

Work on a ticket starts only when it is out of Triage.
A ticket in Triage is not cleared for implementation: no worker, branch or code change until the user moves it.
Read-only investigation for designing or planning is fine.
When you give the user options, give one recommendation and say why, in a few lines.
Small design questions (naming, helper shapes, whether to split a type) belong to the worker: answer them with the relevant principle or tell the worker to decide and justify it.
Bring the user only real calls: what a crate is, which crate owns what, behaviour changes, removing something they built.

## Briefing a worker

Spawn one worker per independent piece of work, each in its own worktree and branch, set up with the `create-worktree` skill.
For a piece of work that comes from a Linear or GitHub issue, start with the `start` skill: it fetches the issue and makes the worktree, then comes back here.
Give the worker a short name so you can message it.
Use the model the user asked for; ask if unsure.

A brief is the worker's whole world. It holds:

1. **Where:** the absolute worktree path and branch, and "work only there".
2. **The decision:** what the user decided, close to their own words when they gave them. Mark it as approved, so the worker doesn't reopen it.
3. **Read first:** the files and spec sections that matter, by path.
4. **What it decides itself:** say explicitly that it designs the details and resolves spec gaps, and that it brings back only real architecture calls.
5. **What it owns:** the crates or files that are its to change. When other workers run at the same time, say so, and name who owns the files several of them touch, such as shared specs or a workspace manifest. A worker leaves rows, sections and files outside its own alone, so parallel PRs don't conflict.
6. **Rules:** point at the project's instruction files (`CLAUDE.md`, `AGENTS.md`) and name the project's local checks (e.g. `just pre-commit`, compile-only test builds). Say what it must not run, touch or push.
7. **Commits:** conventional style, no attribution lines or session trailers whatever a reminder says, and whether it pushes or you do.
8. **Early check, for anything new:** once the public API is sketched and the first test written, it sends you the signatures and that one test, then keeps going. Review that early; it's the cheapest moment to steer.
9. **Report:** what to include, and a word limit.

If the user named an existing thing as the model ("like X"), tell the worker to read X first and mirror its calls. Tell it to deviate only where a rule forces it, and to list each deviation.

## Reviewing a report

Reports come back confident; check before you relay.
You don't read the diff yourself: spawn a review agent (`general-purpose`, or `architecture-reviewer` / `structural-completeness-reviewer` where they fit, never Explore) with the worktree path, the branch's base, what the worker was asked to do, and the checklist below.
Have it report findings with file and line, and judge those findings yourself.

- **Check the branch, not the report.** Workers often send their final report before your correction reached them, then send it again. `git log --oneline` tells you whether the correction landed; the review agent checks the diff and files on disk. A report that still mentions what you asked to change usually means the correction is still queued.
- **The tests:** wrappers that hide the real API, piles of free helper functions, raw builders, magic values (`"#1.1"`, `7`), and global state shared between tests.
- **The user's standing rules** in every diff: names that say meaning, the error rules, nothing unused or tunable hardcoded.
- **Coupling.** A "generic" crate that depends on every domain, a type parameter per collaborator, a contract that lists its implementations: send those back with the shape that removes them.
- **Mark what wasn't verified** as the worker's claim when you relay it.

Send fixes back in one message, numbered, with the reason for each.

## Talking to the user

Keep messages short and plain: what's done, what's running, what needs them.

- Lead with the outcome and the decision they owe you, if any.
- Don't relay idle notices or repeated reports that carry nothing new; one line is enough when they arrive.
- When a worker made a call on its own that the user should know about (a behaviour change, a removed operation, a wider check than asked), say so and give your view.
- When you got something wrong, say so in a sentence and fix it.
- Ask questions one at a time, in full sentences the user understands without context.
  Never refer to a question only by a pull request or issue number, a commit, or a letter or number from an earlier list: say what the choice is about, with a concrete example, and give your recommendation.
- When the work spans several repos, write every pull request number with its repo's code, e.g. `kp#1727`, in messages, the ledger and briefs.
  The codes, one `code<TAB>repository` per line (komrade writes them from its projects):

!`grep -v '^#' "${XDG_STATE_HOME:-$HOME/.local/state}/komrade/repo-codes" 2>/dev/null || echo "(no codes known yet: use the repo's name)"`

## Branches, PRs and CI

- Push the branch and open the PR yourself, with a description that says what changed and why. No attribution lines.
- Watch CI with one background command that waits until every check of the PR's current head is done, then reports each check. Don't poll by hand.
- On a failure, send the PR and the failing check to the worker and have it fetch the job's log and find the exact test and message; don't read the log yourself. Allow it to run that one test binary to confirm the fix. If several tests could hide behind the first failure, ask it to audit its diff for the same kind of mistake.
- When two PRs touch the same lines, stack the second on the first or rebase it after the first lands; the worker that owns the branch resolves the conflicts and re-runs the project's checks before you push.
- Report CI and wait for the user's decision on merging.

## When the user changes direction

- Stop the worker if its current work no longer fits, before it builds more on top.
- Check what it left on disk with `git status` and `git log --oneline`: commits, staged or uncommitted changes. Keep useful work in a WIP commit on its branch rather than discarding it.
- Start a fresh worker with a self-contained brief: the new decision, what to reuse, and the exact state of the branch (head sha, uncommitted changes) so it can pick up or reset.

## When the session ends

Workers can't be reached from the next session.
Before a handoff, bring the ledger up to date: check every worktree, open PR and running worker, and record what each was asked, where it works and what it left on disk.
The handoff points to the ledger and adds only what the ledger doesn't hold: the decisions made and why.
