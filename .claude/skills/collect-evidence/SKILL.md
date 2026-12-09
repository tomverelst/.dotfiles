---
name: collect-evidence
description: |
  Capture evidence of a test or job run that someone else can judge without running it again:
  screenshots, logs, test reports, exit codes and state dumps,
  in one folder with a manifest.
  Use whenever a job or request asks for evidence, proof, screenshots, logs or test reports,
  while running test jobs,
  and before reporting a test result to anyone.
---

# Collect evidence

Evidence lets someone who wasn't there judge a run:
the requester, a reviewer, the user a week later.
Collect it so they never have to run the job again to see what happened.

Capture while the run happens, not afterwards.
Logs rotate, pods restart and pages change,
so evidence reconstructed later shows a different moment.

Describe what each file shows,
never whether it's right.
The person reading the evidence judges it.

## Layout

Put a run's evidence in one folder:
the one the job names,
otherwise `~/evidence/<run>/`.
Give every run a fresh folder,
and never overwrite an earlier run's files.

Number files in the order they were made,
so the folder reads as a timeline:

```
01-build.log
02-nextest-junit.xml
03-login.png
04-invoice-list.png
05-api.log
06-order-1234.json
manifest.md
```

Write `manifest.md` as you go,
not at the end:

```
# web-shots-88

Repo: tomverelst/web at 77ab01c
Against: deve.home.cruxy.eu, runs api@9f3c2a1
Started 10:52:07, ended 10:58:40

| File | Kind | Shows |
|---|---|---|
| 01-build.log | output | `npm run build`, exit 0, 41s |
| 03-login.png | screenshot | the dashboard right after logging in as qa-user |
| 05-api.log | log | api pod logs from 10:52:07 to 10:58:40 |
| 06-order-1234.json | state | `GET /orders/1234` after the refund |

Not captured: the payment provider's side; the job had no access to it.
```

List what was asked for but not captured,
and why.
A gap that is named is useful;
a gap that is silent looks like a pass.

Keep raw files raw.
Summaries belong in the manifest,
next to the file they summarize.

Leave secrets out:
tokens, passwords, cookies, `Authorization` headers.
Replace them with `<redacted>`
and say so in the manifest.

## Command output

Save each command's full output, stdout and stderr together,
to its own numbered `.log`.
Put the command, its exit code and its duration in the manifest.

Test reports go in as the tool wrote them:
JUnit XML, `nextest` output, coverage files.
Copy them out of the build folder,
because the build folder goes when the job is cleaned up.

## Screenshots

Use Playwright.
For a single page, the CLI is enough:

```sh
playwright screenshot --full-page --wait-for-selector "main" https://deve.home.cruxy.eu/invoices 03-invoices.png
```

For steps (logging in, clicking through),
write a short script into the evidence folder
and run it from there.
It shows exactly what was done,
and anyone can run it again.

```js
// steps.mjs
import { chromium } from "playwright";

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
await page.goto("https://deve.home.cruxy.eu/login");
await page.fill("#user", "qa-user");
await page.fill("#password", process.env.QA_USER_PASSWORD);
await page.click("button[type=submit]");
await page.waitForURL("**/dashboard");
await page.screenshot({ path: "03-login.png", fullPage: true });
await browser.close();
```

- Wait for what the step needs (a selector, a URL, a response),
  never for a fixed time.
- Read credentials from the environment,
  never write them into the script.
- Name each file after the step it shows.
- When a step fails, take a screenshot of the failure too,
  before closing the browser.

## Logs

Take logs for the run's time window only, not whole histories:
they are easier to read
and can't mix in an earlier run.

| Source | Command |
|---|---|
| Kubernetes | `kubectl logs <pod> --since-time=<start>`, and `--previous` when the pod restarted |
| Docker | `docker logs --since <start> --until <end> <container>` |
| systemd | `journalctl -u <unit> --since <start> --until <end>` |

## State

A result often depends on what is really there,
not only on what the product says.
Capture both, next to each other in the manifest:

- what the product reports:
  an API response with its headers (`curl -sS -D -`), a status page;
- what is really there:
  `kubectl get <resource> -o yaml`, a database row, a file, a topic's offsets,
  read directly and not through the product.

When the run injected faults,
capture what the fault injection did as well:
what it broke, when, and for how long.
