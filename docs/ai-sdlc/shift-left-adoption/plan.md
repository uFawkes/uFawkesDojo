# Plan: adopt uFawkesPipe's shared shift-left hooks

**Traces to:** uFawkes.dev [`docs/ai-sdlc/shift-left/spec.md`](https://github.com/paruff/uFawkes.dev/blob/main/docs/ai-sdlc/shift-left/spec.md)
(R1–R6, R9) and its [plan](https://github.com/paruff/uFawkes.dev/blob/main/docs/ai-sdlc/shift-left/plan.md),
phase C5 | **Status:** In progress

uFawkesPipe publishes the suite's shift-left hooks and tools once, by tag.
This repo pins that tag and holds one file of its own, `scripts/shift-left.sh`,
which runs the tools that aren't hooks (doctor, agent gate, triage,
`require-tool`) from the same pinned clone.

| Step | What                                                                                                                  |
| ---- | --------------------------------------------------------------------------------------------------------------------- |
| C5a  | CI calls uFawkesPipe's reusable Pre-flight (both hook stages, the commit-msg hook), pinned by SHA                     |
| C5b  | The shared hooks (parity, semgrep, Trivy, stamps), actionlint and schema hooks, `require-tool` for tool-backed hooks, `.shift-left.yml`, the doctor at session start, the agent gate, the devcontainer, `make doctor` |
| C5c  | Move to uFawkesPipe v3.1.2 (uFawkesPipe#378): the shared hooks by tag under the uFawkes address instead of an unreleased commit, every reusable workflow at the same release, and `scripts/shift-left.sh` copied from that release, which reads both addresses |

## Verification Strategy

| Check                                   | How                                                                                       |
| --------------------------------------- | ----------------------------------------------------------------------------------------- |
| Every hook runs in CI or says why not   | `bash scripts/shift-left.sh check-shift-left-parity` (also a hook): every hook in CI or listed    |
| CI's two stages pass                     | Both stages run locally as Pre-flight runs them (`SKIP` from `.shift-left.yml`), then CI |
| The checks actually run in a clone      | `make doctor`                                                                             |
| A newer linter's findings are fixed, not silenced | `shellcheck` and `shfmt` pass on all files; the lab checks print the same with stubbed `docker` and `curl`, before and after |
| One Pipe release, no unreleased pin     | `grep -rn "uFawkesPipe" .github/workflows .pre-commit-config.yaml` names only v3.1.2       |
| Nothing slips back                       | uFawkes.dev's `/status/` matrix, rebuilt daily                                            |
