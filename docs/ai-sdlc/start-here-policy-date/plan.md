# Plan: The first lesson works after the template's policy date

**Traces to:** the failed Start Here (Live) run of 2026-12-28 (run 52281986700).

## Problem

The White Belt Module 0 lab clones uFawkesAI `v2.0.0`. That tag's `AI_STANCE.md`
says its next review was due on 2026-12-27, and one of its hooks refuses every commit
after that date. So since 2026-12-28 a learner can't make the first commit in Step 2.

A newer tag doesn't help: `v3.2.0` has the same date. A tag never changes, so any tag
stops working for this lab once its date passes.

## Change

Step 2 of the lab gets a step before the first commit. The learner reads section 4 of
the policy, then records their own review and sets the next one three months ahead.
The hook stays on, and nobody skips it.

The time estimate goes up by about five minutes. That is a guess, not a measurement.

The lab stays on `v2.0.0`.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The old lab fails for this reason | `AI stance audit ... Failed`, review overdue | The run of 2026-12-28 |
| The new step passes the audit | `AI stance audit PASSED` | Run the step on the `v2.0.0` files |
| The whole lab works as written | Start Here (Live) is green | It runs on the push to this branch |

## Not in this change

The uFawkesAI template still ships a date that runs out, so everyone who starts a repo
from it meets the same stop once that date passes. That needs its own change in uFawkesAI.
