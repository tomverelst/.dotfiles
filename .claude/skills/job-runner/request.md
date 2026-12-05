# Job request

What a job request holds.
The requester writes it; the job runner refuses to guess what's missing.

| Item | Example |
|---|---|
| Ticket | `PAY-123`, `api#87`, so results can be traced back |
| Repo and commit | `tomverelst/api` at `9f3c2a1`, never a branch on its own |
| Steps | `task e2e`, or "open the invoice page as user X, then refund the first order" |
| Environment | variables, the test environment to use, where secrets come from |
| Timeout | per job, e.g. 45 minutes |
| Evidence | what to capture: test reports, logs of which services, screenshots of which steps, state to dump |
| Deploy | "deploy `api@9f3c2a1` to deve, the user gave the go at 10:40", or none |
| Afterwards | what to remove, or what to keep running and for whom |

A short request:

```
Job for the job runner, from invoice-qa, ticket PAY-123.
Repo tomverelst/web at 77ab01c, against deve.home.cruxy.eu (runs api@9f3c2a1, already deployed).
Steps: log in as qa-user (password in QA_USER_PASSWORD), open /invoices, open the newest invoice, press Refund.
Evidence: a screenshot after each step, and the api logs for the run.
Timeout 15 minutes. No deploy. Nothing to clean up.
```
