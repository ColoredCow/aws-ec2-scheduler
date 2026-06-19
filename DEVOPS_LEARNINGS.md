# DEVOPS_LEARNINGS — aws-ec2-scheduler

The thin learnings layer for ColoredCow's office-hours EC2 scheduler. Project-bound facts stay here; reusable patterns are flagged for harvest up to the DevOps hub (`ColoredCow/coloredcow-devops` → `learnings/harvest.md`), where they graduate to the brain on the 3-observation rule.

**Scope of this file:** DevOps-*function* learnings only — what this tool teaches as a **cost lever** and a safety pattern. Not an IaC-engineering doc; the Terraform/Lambda mechanics (archive_file packaging, S3 backend wiring, the init script) are real but belong in `docs/`, not here.

**What does NOT go in this file:** the Google Chat webhook URL, the S3 state bucket/key, the DynamoDB lock table, the AWS profile name, the region, account IDs, instance IDs, and tag values tied to real instances. Those stay in `envs/common.tfvars` (gitignored) and the operational surfaces. Teach the pattern, not the asset.

Why this matters: this is the canonical **"turn off what isn't running"** cost lever — the same instinct behind the Dost 70% GCP cost-reduction wedge, and a pattern offerable to any cost-sensitive client. Indexed by the hub in `internal/INDEX.md`.

Last updated: June 2026 (founding entry — backward-extracted from the scheduler's tag-selector + skip-environment design).

---

## Specific learnings — stay here (tool-bound)

- **What it does, concretely:** idles non-production EC2 down outside working hours (start 09:00 / stop 20:00 IST, Mon–Sat) via EventBridge → Lambda → `start/stop_instances`. The window and days are Terraform variables (UTC), so a deployment retimes without code changes. CloudWatch logs + a Google Chat notification on every action.
- **Single-account, single-region today.** No multi-account or cross-region orchestration. This is the scope boundary to name if the lever is offered to a client running several accounts — extending it is real work, not config.
- **Observability is a chat webhook, not a dashboard.** Action summaries post to a team chat room and degrade gracefully if the webhook is absent. Good enough for an internal lever; a client-facing version would want more.

---

## Generic patterns — harvest up to the hub

| Pattern | What it is | Harvest destination (hub → brain) |
|---|---|---|
| **Tag-based declarative scheduling selector** | Instances opt into the schedule by carrying a tag (`AutoSchedule=OfficeHours`) — they join or leave by tag alone, no redeploy. The selector is data on the instance, not a list in the code. The reusable shape of an office-hours cost lever offerable to clients. | `DevOps_Service_Map.md` (cost-opt package) + `training/ai-workflows/` |
| **Skip-environment safety guard** | Cost automation explicitly *excludes* production (a second tag check on `Environment`) even when prod matches the schedule tag — so a cost lever can never take down prod. The safety discipline any destructive-by-design automation needs. | `operations/runbooks/` (hub) — automation-safety baseline |
| **Least-privilege scoping for an automation role** | The Lambda's IAM grants exactly `DescribeInstances` + `StartInstances` + `StopInstances` — never `ec2:*`. Scope an automation's permissions to the verbs it actually calls. | `operations/runbooks/` (hub) |

> **Cross-link — the cost-opt thread.** This lever is one of three cost-optimization capabilities the fleet now carries: **cc-costwatch** (monitoring + forecasting the bill), **cc-infra**'s cost-audit→recipe chain (finding the waste), and this scheduler (acting on the obvious idle waste). Together they're the engineering proof behind the cost-optimization offering and the "Free DevOps Health Check" pitch. When the hub builds the cost-opt AI-workflow recipe, these three are its inputs — flag the bundle.
