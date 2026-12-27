# Plan: keep the deployment event schema copy at Obs's release

**Traces to:** AC-SUITE-04, uFawkes.dev#232

`scripts/testdata/ufawkesobs-deployment-event.schema.json` is a copy of
uFawkesObs's `dora/events/deployment-event.schema.json`. It lacked the optional
`deployment_intent` property that uFawkesObs added in v1.1.0. It is now that
file from the v1.1.0 tag, unchanged.

## Verification Strategy

| Check | How |
| --- | --- |
| The emitter's event is still valid | `bash scripts/test-emit-dora-event.sh` |
| The copy matches Obs's latest release | uFawkes.dev `scripts/checks/ac-suite-04.sh`, daily |
