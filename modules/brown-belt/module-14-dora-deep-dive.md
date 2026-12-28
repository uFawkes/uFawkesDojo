# Module 14: DORA Metrics Deep Dive with uFawkesObs

**Belt Level**: 🟤 Brown Belt
**Duration**: 3-4 hours
**Prerequisites**: Module 13 (Observability with uFawkesObs) complete, uFawkesObs v1.2.0 running with DORA profile enabled
**DORA Capabilities**: All five DORA metrics, Monitoring & Observability, Data-Driven Decision Making

---

## 1. Learning Objectives (5 minutes)

### What You'll Learn

By the end of this module, you will be able to:

- ✅ Calculate and track all five DORA metrics automatically using uFawkesObs DORA profile
- ✅ Build comprehensive DORA dashboards in Grafana using uFawkesObs datasources
- ✅ Implement metric collection across the entire delivery pipeline with uFawkesPipe/Score Service
- ✅ Analyze trends and identify improvement opportunities with uFawkesObs
- ✅ Benchmark against industry standards using uFawkesObs metrics
- ✅ Use metrics to drive platform improvements
- ✅ Present DORA metrics to leadership effectively

### Why It Matters

**The Observability Gap**

```
Traditional monitoring:
  ↓
  "Something is broken" → Scramble to find root cause
  Reactive, slow, stressful

Observability with DORA metrics:
  ↓
  "Here's what changed" → Targeted fix in minutes
  Proactive, fast, confident
```

**Why Brown Belt?**

You've mastered CI/CD (Yellow Belt), deployment (Green Belt), and observability (Module 13). Now you need to **measure and improve** delivery performance using the industry-standard DORA metrics — the lens that turns metrics into decisions.

### Success Criteria

You've mastered this module when you can:

- Deploy and configure uFawkesObs DORA profile (`make up-dora`)
- Configure DORA event emission from uFawkesPipe/Score Service
- Build Grafana dashboards for all five DORA metrics using uFawkesObs datasources
- Analyze trends, identify bottlenecks, and correlate metrics
- Present DORA metrics to stakeholders with actionable insights

---

## 2. Theory & Concepts (25 minutes)

### The Five DORA Metrics (Refresher)

| Metric | What It Measures | Elite group, 2023 |
|--------|-------------------|-------------------|
| **Deployment Frequency** | How often you deploy | On demand |
| **Lead Time for Changes** | Commit → Production time | Less than one day |
| **Change Failure Rate** | % of deployments causing failures | 5% |
| **Failed Deployment Recovery Time** | Time to recover from a failed deployment | Less than one hour |
| **Deployment Rework Rate** | % of deployments caused by incidents | Not measured until 2024 |

The last column is from [DORA's 2023 report](https://dora.dev/research/2023/dora-report/2023-dora-accelerate-state-of-devops-report.pdf), page 12. Use it for scale, not as a target: compare an application with its own past.

Deployment Rework Rate measures unplanned deployments made in response to a production incident. DORA groups Deployment Frequency, Change Lead Time, and Failed Deployment Recovery Time as throughput. Change Failure Rate and Deployment Rework Rate measure instability.

### Why These Five?

Research shows these metrics are:

- **Predictive** of organizational performance
- **Balanced** between throughput (DF, LT, FDRT) and instability (CFR, DRR)
- **Actionable** — teams can directly improve them
- **Universal** — apply across industries and tech stacks

### Advanced DORA Concepts

**1. Metric Correlation**

Metrics don't exist in isolation:

```
High Deployment Frequency
    ↓
Smaller batch sizes
    ↓
Lower Change Failure Rate
    ↓
Faster Lead Time (less code per deploy)
    ↓
Better MTTR (easier to identify issues)
```

**2. Team-Level vs Organization-Level**

- **Team-level**: Track individual team performance
- **Organization-level**: Aggregate across all teams
- **Service-level**: Track per microservice/application

**3. Metric Distributions Matter**

Don't just track averages:

- **P50 (Median)**: Typical case
- **P95**: Worst 5% of cases
- **P99**: Outliers that hurt user experience

**Example**:

```
Lead Time:
- Average: 2 hours
- P50: 30 minutes ✅ (Most deploys are fast)
- P95: 8 hours ❌ (5% take too long - investigate why)
```

---

## 3. uFawkesObs DORA Architecture (20 minutes)

### How uFawkesObs Implements DORA

uFawkesObs provides a **self-contained DORA metrics platform** using Docker Compose — no external database required (uses SQLite):

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    uFawkesObs DORA Architecture                             │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐                 │
│  │   uFawkes    │───▶│  dora-api    │───▶│  SQLite DB   │                 │
│  │   Pipe /     │    │  (Port 8088) │    │  (Events)    │                 │
│  │  Score Svc   │    └──────┬───────┘    └──────────────┘                 │
│  └──────────────┘         │                               │               │
│                           ▼                               │               │
│  ┌─────────────────────────────────────────────────────────────────┐   │
  │        dora-api — in-process compute loop                        │   │
  │              (Aggregates events → DORA metrics)                 │   │
  │                            │                                    │   │
  │                            ▼                                    │   │
  │  ┌─────────────────────────────────────────────────────────┐   │   │
  │  │              Prometheus (PromQL queries)                  │   │   │
  │  │         PromQL queries → Grafana dashboards               │   │   │
  │  └─────────────────────────────────────────────────────────┘   │   │
  └─────────────────────────────────────────────────────────────────┘   │
                               │                                      │
                               ▼                                      │
                    ┌─────────────────────────────┐                  │
                    │        Grafana              │                  │
                    │   DORA Dashboards (5 panels)│                  │
                    └─────────────────────────────┘                  │
└─────────────────────────────────────────────────────────────────────┘
```

### Key Components

| Component | Role in DORA |
|-----------|--------------|
| **uFawkesPipe / Woodpecker** | Pipeline execution, emits deployment events |
| **Score Service** | Validates specs, triggers pipelines, emits events |
| **dora-api** | Receives deployment events via HTTP, stores in SQLite, computes DORA metrics in-process, exposes them on `/metrics` |
| **Prometheus** | Scrapes `dora-api:8088/metrics`, stores time-series metrics, PromQL queries |
| **Grafana** | Dashboards, visualization, alerting UI |

### DORA Event Flow

```
1. Developer pushes code → Git webhook
2. uFawkesPipe / Woodpecker pipeline runs
3. Pipeline completes → emits deployment event to dora-api
4. dora-api stores event in SQLite
5. dora-api's in-process compute loop aggregates events → DORA metrics
6. Prometheus scrapes dora-api:8088/metrics (dora:* recording rules)
7. Grafana queries Prometheus for dashboards; alerts → Alertmanager → notifications
```

### uFawkesObs DORA Profile

Enable with: `make up-dora`

This starts one additional service alongside the core stack:
- **dora-api** (port 8088) — HTTP API for receiving deployment events; computes
  the DORA metrics in-process on an interval and exposes them on `/metrics`,
  which Prometheus scrapes
- **dora-api** health: `http://localhost:8088/health`
- **dora-api** event endpoint: `POST http://localhost:8088/event`

---

## 4. Calculating DORA Metrics with uFawkesObs (15 minutes)

### How uFawkesObs Computes DORA Metrics

uFawkesObs automates metric calculation via **dora-api**'s in-process compute loop, which reads events from SQLite and exposes the metrics on `/metrics` for Prometheus to scrape.

### Event Schema

The dora-api accepts events at `POST /event`:

```json
{
  "schema_version": "1.0",
  "event_type": "deployment",
  "repo": "org/my-service",
  "service": "my-service",
  "environment": "production",
  "commit_sha": "3f2a9c41d07be85612fa0c9d7b4e6a1835cd20ef",
  "first_commit_at": "2026-10-05T11:30:00Z",
  "deployed_at": "2026-10-05T14:30:00Z",
  "status": "success",
  "pipeline_url": "https://ci.example.org/runs/123"
}
```

### How Each Metric Is Computed

| Metric | Computation |
|--------|-------------|
| **Deployment Frequency** | `count(deployment_events) / time_window` |
| **Lead Time for Changes** | `deployed_at - first_commit_at`, or `pr_merged_at` when that is all the event has |
| **Change Failure Rate** | `failed_deployments / total_deployments` (windowed) |
| **Failed Deployment Recovery Time (FDRT)** | Next successful deployment of the same service after a failed one |
| **Deployment Rework Rate** | Rework events (hotfix/rollback/patch, matched to a deployment by commit SHA) ÷ total deployments |

### Prometheus Metrics Exposed by dora-api

| Metric Name | Type | Description |
|-------------|------|-------------|
| `dora_deployment_frequency_per_week` | Gauge | Successful deployments per week |
| `dora_lead_time_p50_hours` | Gauge | Median commit → production hours |
| `dora_cfr_pct` | Gauge | Change failure rate (0–1 ratio) |
| `dora_fdrt_p50_hours` | Gauge | Median failed-deployment recovery hours |
| `dora_rework_rate_pct` | Gauge | Rework rate (0–1 ratio) |

---

## 5. Hands-On Lab (60 minutes)

### Lab Overview

You'll enable the uFawkesObs DORA profile, send test events, and build a complete DORA dashboard in Grafana.

**Time Estimate**: 60 minutes
**Difficulty**: Advanced (Module 13 complete, uFawkesObs running with DORA profile)
**Auto-Graded**: Yes
**Points**: 100

### Lab Environment

**Prerequisites**:
- ✅ Module 13 (Observability with uFawkesObs) complete
- ✅ uFawkesObs v1.2.0 running locally with DORA profile enabled (`make up-dora`)

**Tools required**: `curl`, `jq`, `git`, `make`

---

### Lab Steps

➡️ **[Lab 01: DORA Metrics with uFawkesObs](../../brown-belt/module-14-dora-deep-dive/lab-01/instructions.md)**

This lab walks you through:
1. **Verifying DORA Profile** — Confirm dora-api is running (the only service the dora profile adds)
2. **Sending Test Events** — POST deployment events to dora-api
3. **Verifying Metrics** — Query Prometheus for DORA metrics
3. **Building Dashboard** — Create Grafana dashboard with all 5 DORA metrics
4. **Testing Failure Scenarios** — Send failed deployment, verify CFR increases
4. **Testing Rework** — Send incident-driven deployment, verify rework rate
4. **Building Executive Dashboard** — Create executive summary dashboard
4. **Validation** — Run validation script checking all metrics

**Runs against**: [uFawkesObs `v1.2.0`](https://github.com/uFawkes/uFawkesObs/releases/tag/v1.2.0) with DORA profile

**Validation**: `bash brown-belt/module-14-dora-deep-dive/lab-01/validate.sh`

---

## 5. Knowledge Check (10 minutes)

### Quiz: DORA Metrics Deep Dive

**Instructions**: Answer all 11 questions. You need 9 of 11 (at least 80%) to pass. Unlimited attempts allowed.

#### Question 1

**What does P95 lead time represent?**

- A) The time that the slowest deployment took to complete
- B) The average time that a deployment takes to complete
- C) 95% of deployments complete within this time
- D) The time of the fastest 5% of all deployments

<details>
<summary>Show answer</summary>

**Answer: C**

P95 means 95% of deployments complete within this time — the remaining 5% took longer.

</details>

---

#### Question 2

**How do you calculate Change Failure Rate?**

- A) Failed deployments × 100
- B) (Failed deployments / Successful deployments) × 100
- C) (Total deployments / Failed deployments) × 100
- D) (Failed deployments / Total deployments) × 100

<details>
<summary>Show answer</summary>

**Answer: D**

CFR = (Failed deployments / Total deployments) × 100 — percentage of deployments that failed.

</details>

---

#### Question 3

**What's the Elite benchmark for Deployment Frequency?**

- A) Once per sprint or release
- B) Once per day, at most
- C) Multiple times per day
- D) About once per week

<details>
<summary>Show answer</summary>

**Answer: C**

Elite performers deploy **multiple times per day** (DORA research).

</details>

---

#### Question 4

**What does MTTR measure?**

- A) Time to run all the tests for a change
- B) Time to restore service after an incident
- C) Time to write the code for a new feature
- D) Time to deploy a change to production

<details>
<summary>Show answer</summary>

**Answer: B**

MTTR = Mean Time to Restore = time from incident detection to service restoration.

</details>

---

#### Question 5

**Why track team-level DORA metrics separately?**

- A) To find what each team in particular could improve
- B) To rank the teams, and to reward the best of them
- C) To find the low performers, and to replace them
- D) To avoid having to measure the whole organization

<details>
<summary>Show answer</summary>

**Answer: A**

Team-level metrics reveal context (legacy vs greenfield, team size, domain) that organization-level metrics hide.

</details>

---

#### Question 6

**What does high DF + low CFR indicate?**

- A) Mature CI/CD with good quality gates
- B) A lucky month, which won't come back
- C) Too much time spent on testing
- D) A mistake in how the metrics are computed

<details>
<summary>Show answer</summary>

**Answer: A**

High deployment frequency with low change failure rate = mature CI/CD pipeline with effective quality gates.

</details>

---

#### Question 7

**Where are the DORA metrics computed in uFawkesObs?**

- A) In Prometheus, with recording rules and nothing else
- B) In dora-api itself, which shows them on `/metrics`
- C) In a container of its own that does only the computing
- D) In Grafana, each time that you open the dashboard

<details>
<summary>Show answer</summary>

**Answer: B**

dora-api reads events from SQLite, computes the DORA metrics in-process on an interval, and exposes them on `/metrics` — Prometheus scrapes that endpoint (job `dora-api`).

</details>

---

#### Question 8

**How do you enable the DORA profile in uFawkesObs?**

- A) Deploy a separate DORA stack
- B) Switch it on in Grafana's settings
- C) Set `DORA_ENABLED=true` in `.env`
- D) Run `make up-dora`

<details>
<summary>Show answer</summary>

**Answer: D**

Run `make up-dora` to start the stack with the DORA profile — core observability plus **dora-api**, which computes the DORA metrics in-process (self-contained, SQLite).

</details>

---

#### Question 9

**You send a successful deployment without `first_commit_at` or `pr_merged_at`. What does dora-api do?**

- A) It refuses the event, because a field is missing
- B) It takes the time of the last commit from Git
- C) It counts the deployment, but has no lead time for it
- D) It counts the deployment, with a lead time of zero

<details>
<summary>Show answer</summary>

**Answer: C**

dora-api never looks in Git. It works out lead time from the times that you send, so an event without them counts for Deployment Frequency only.

</details>

---

#### Question 10

**Your pipeline sends a deployment event, gets no reply, and sends exactly the same event again. How often is it counted?**

- A) Once, because the two events are the same
- B) Twice, because each event is stored
- C) Not at all, because the two cancel each other
- D) Once, but as a failed deployment

<details>
<summary>Show answer</summary>

**Answer: A**

dora-api recognizes an identical event and keeps the first one. So a pipeline can safely try again.

</details>

---

#### Question 11

**A deployment fails at 10:00. At 10:20 you restart the old version by hand. The next deployment succeeds at 11:00. Which recovery time does dora-api report?**

- A) None, because you fixed it by hand
- B) 20 minutes
- C) 40 minutes
- D) 1 hour

<details>
<summary>Show answer</summary>

**Answer: D**

It measures from the failed deployment to the next successful one, by the time each event arrives. It can't see the restart, so your users may have had the app back sooner than the metric says.

</details>

---

### Quiz Results

**Score: X / 10**

- ✅ **Passed** (8+): Excellent! You understand DORA metrics with uFawkesObs.
- ❌ **Not Yet** (<8): Review the theory section and try again.

**Incorrect answers?** Each question links back to the relevant section for review.

---

## 6. Reflection & Next Steps (5 minutes)

### What You Learned

✅ **You now know**:
- How uFawkesObs computes all five DORA metrics in-process in dora-api, served on /metrics
- How to enable DORA profile (`make up-dora`)
- How to send deployment events and query DORA metrics
- How to build Grafana dashboards for all five metrics
- How to analyze trends, identify bottlenecks, and correlate metrics
- How to present DORA metrics to leadership

### How This Connects to Your Work

**For Developers**:
- You can now instrument your pipelines to emit DORA events automatically
- You understand what the metrics mean and how to improve them

**For Platform Engineers**:
- You can deploy and operate the uFawkesObs DORA stack
- You can help teams interpret their metrics and drive improvements

**For Leaders**:
- You can now track delivery performance with industry-standard metrics
- You can make data-driven decisions about platform investments

### Reflection Questions

1. **What surprised you most about DORA metrics in uFawkesObs?**
2. **How does your current observability compare?**
3. **What bottleneck would you tackle first in your pipeline?**
4. **Who on your team should go through this module?**

### Preview: Green Belt

**Next Up: GitOps & Progressive Delivery (Green Belt Modules 9-12)**

In Green Belt, you'll learn:
- GitOps with ArgoCD (declarative deployments)
- Deployment strategies (blue-green, canary, rolling)
- Progressive delivery with Flagger
- Rollback & incident response

**Time**: 4 modules × 3-4 hours each
**Prerequisites**: Brown Belt complete ✅

---

## Module Completion

### ✅ You've Completed Module 14

**Next Steps**:

1. ✅ Mark this module complete in your Backstage profile
2. 📊 View your progress on the Dojo dashboard
3. 💬 Share your completion in [Show and tell](https://github.com/paruff/uFawkesDojo/discussions/categories/show-and-tell) (optional!)
4. 🎓 **Prepare for Green Belt Assessment** when ready

**Time Investment**: 3-4 hours
**Skills Gained**: DORA metrics automation, advanced PromQL, dashboard design, bottleneck analysis, data-driven improvement
**Progress**: 2 of 4 modules toward Brown Belt (50% complete)

---

**Questions or Issues?**
- 💬 Ask in [GitHub Discussions](https://github.com/paruff/uFawkesDojo/discussions) ([Q&A](https://github.com/paruff/uFawkesDojo/discussions/categories/q-a))
- 📧 Email: dojo@ufawkes.dev
- 🐛 Report bugs: [GitHub Issues](https://github.com/paruff/fawkes/issues)

**Feedback?**
- Rate this module (takes 30 seconds)
- Suggest improvements
- Help us make the dojo better!

---

**Module Author**: Fawkes Learning Team
**Last Updated**: October 2026
**Version**: 2.0
