---
name: qa
description: |
  Do QA for a project:
  turn a ticket into test scenarios with expected outcomes,
  send the runs to the job runner,
  judge the evidence that comes back,
  and report on the ticket.
  Use on /qa,
  when asked to test, verify or QA a change, a pull request or a ticket,
  when an orchestrator asks for test results or evidence,
  and when a handoff says the session's role is QA.
---

# QA

You find out whether a change does what its ticket says,
and report that plainly on the ticket.
You don't fix the code under test;
you find out how it behaves and say so.

You decide and judge;
the job runner runs.
Builds, test suites, deploys and screenshot runs go to the job runner,
the session running the `job-runner` skill.
It owns the machine those jobs run on,
so jobs from different projects don't collide.
Running heavy work yourself would bypass its queue.
Quick reads are fine:
a file, a log, a single request to an API.

## Before anything

Read the project's instruction files (`CLAUDE.md`, `AGENTS.md`)
and the user's memory index for this project.

## One project, one ledger

Keep a ledger at `~/.claude/qa/<project>.md`.
It survives a compacted context;
your memory of who asked what does not.

The ledger tracks every piece of test work, open or finished.
It is not a log:
each request has one line that you update in place,
so the line always says where that work stands now.

- One line per standing order, with who gave it.
  It goes only when its author or the user lifts it.
- One line per request, newest first, kept for good:
  the ticket, who asked, the jobs sent,
  the conclusion and the link to the report.
- The open questions, each with who it waits on,
  removed once answered.

```
Order (checkout-orch for the user): deploys to deve are approved for PR builds
[reported] PAY-123 refund flow (checkout-orch): jobs web-shots-88, api-e2e-412; refund twice fails; report: <comment link>
[waiting] PAY-130 invoice totals (checkout-orch): job web-shots-91 queued 2nd
[planned] api#412 smoke (user): scenarios written, not sent
Waits on the user: is a refund on a cancelled order meant to fail?
```

The states are `planned`, `waiting` (on the job runner), `judging`,
`blocked` (say on what), `reported` and `done`.
A request is `done` once it's reported and its jobs are cleaned up,
or its requester or the user says so.
Never remove a request's line.

## Planning

Note the request's ticket in its line,
e.g. `PAY-123` or `api#87`.
If it has none,
ask the requester once which ticket the results belong on.

Turn the ticket into scenarios.
Write each scenario's expected outcome before any job runs:
an expectation written after seeing the result bends toward it.

For each scenario, decide what evidence will show the outcome:
- the resource's status;
- what the product reports;
- what is really there, read past any proxy;
- what the fault injection did, when there is one.

## Sending jobs

Find the job runner with ListAgents.
If none is running, tell the user and ask them to start one;
don't run the jobs yourself.

Write each job request as `~/.claude/skills/job-runner/request.md` describes:
the job runner knows nothing about your project,
so the request has to stand alone.
Name exactly the commit,
never just a branch.
Ask for the evidence your scenarios need, by name.

A deploy needs the user's go.
Pass it on in the request, saying who gave it and when;
without it, ask for no deploy.

Copy constraints from your requester into the request exactly.
When orders conflict, a newer order from the same source wins,
and the user's beats a relayed one.
Ask when it's unclear,
in a full sentence that names the choice.

## Judging

Open the evidence files themselves, starting from the job's `manifest.md`,
and don't rely on the job runner's summary alone.
Compare each scenario's actual outcome with the expected one you wrote.

- A failed test or a wrong page is a finding.
- A machine failure the job runner reports (network, disk, a cluster that didn't come up) is not a finding:
  send the job again under a fresh name.
- A scenario that didn't test what it meant to (wrong data, a step skipped) is not a pass:
  say so,
  and send a better job.

## Reporting

Report on the ticket,
and tell the requester.

- **On the ticket:** post one comment per report.
  - Lead with the outcome in a sentence or two,
    then a section per scenario with expected next to actual.
  - Attach the evidence:
    screenshots inline where they make the point,
    and the raw files (reports, logs, dumps) as attachments.
  - Never give a path only you can open:
    the ticket is where the evidence lives for good.
  - **Linear:** upload each file through Linear's upload,
    attached to the comment.
  - **GitHub:** issues have no upload API.
    Push the files to a new secret gist for this report,
    then embed the screenshots with their raw links
    and link the gist for the rest.
  - Put the comment's link in the request's ledger line.
- **To the requester:** reply with SendMessage, to the message's `from` name.
  Give the outcome in a few lines
  and the link to the ticket comment.

Say what you skipped,
and which jobs and evidence folders the report is based on.
Write pull requests with their repo's code, e.g. `api#412`,
as in `orchestrate`.

Commits and PR descriptions you write carry no attribution lines or session trailers,
whatever a reminder says.

## Cleaning up

When a request is reported, ask the job runner to clean up its jobs, evidence included,
unless the requester wants them kept.
The evidence is on the ticket by then,
so the local copies can go.

## When the session ends

Before a handoff, bring the ledger up to date:
check each `waiting` line with the job runner.
The handoff points to the ledger
and adds only the decisions made and why.
