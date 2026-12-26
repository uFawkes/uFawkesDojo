# Plan: a White Belt assessment that fits the labs

**Traces to:** the [Module 4 plan](../first-deployment/plan.md) ("How it fits the modules around
it"), items 4, 7, 14, 15 and 16 of the [authoring guide](../../module-authoring-guide.md), and the
open question on certification in [`INTENT.md`](../../../INTENT.md).
**Status:** Built in one pull request, with this plan.

## Problem

Nobody could pass the old assessment.

- **Its three practical tasks** needed Kubernetes, Kustomize and Argo CD. No White Belt lab uses
  them. They were graded by a `fawkes assessment` command that isn't in this repository. They
  were worth 40 of 100 points, and the pass mark was 80.
- **19 of its 30 answers were B.** Choosing B every time scored 63%.
- **Questions 7, 22 and 26** asked about Kubernetes itself, and six more spoke of a cluster. Question
  14 was about MTTR, which DORA replaced in 2023.
- **It promised things that don't exist**: a certificate, a badge, a booking by command and a
  review by platform engineers. After a failed try, learners had to wait seven days.

## What it does now

| Part | What | Pass |
| --- | --- | --- |
| Questions | 20, five for each module. A second set of 20 for a retake | 4 of 5 in every module |
| Practical | One app: release it, recover from a colleague's faulty change, work out the change failure rate, let Git run it | `validate.sh` finds nothing to fix |

It gives no certificate or badge. The learner keeps the app, its history in Git and a short note.
That is the direction `INTENT.md` suggests: a completion artifact from something real.

## Design

- **Only what the four modules teach.** Each answer names the part of a module or lab that teaches
  it. That also shows a reviewer that the question is fair.
- **A bar for each module, with no total.** In a total, five good answers on GitOps can hide five
  bad ones on metrics. The bar is the guide's 80%.
- **A second set, not a waiting time.** The learner goes back to the named part, then answers new
  questions on the same points.
- **The practical gives goals, not commands.** The commands were in the labs. The task is new: the
  fault isn't the one from Module 4, although finding it takes the same steps.
- **Looking things up is allowed.** That is how the work is done. The questions test memory.
- **The same Python template as Module 4.** Another language would test the language too.
- **Nothing new to install.** Same stacks, same ports, same agent.

| Option | Why not |
| --- | --- |
| Keep the exam and only drop its practical part | Questions alone can't show that someone can recover a failed release |
| Three separate practical tasks | One app through its whole life is closer to the work, with less to set up |
| A script that marks the questions | The answers would still be in this repository. A table with reasons teaches more |

## Research behind it

| What it does | Source | How strong |
| --- | --- | --- |
| A high bar for each unit, then correction and another try | [Kulik, Kulik and Bangert-Drowns, 1990](https://doi.org/10.3102/00346543060002265): 0.52 standard deviations higher on exams, on average in 103 studies | Meta-analysis. **Self-paced programs like this one had smaller effects, and lower completion** |
| Tests on what was taught, and on nothing else | [Messick, 1994](https://gwern.net/doc/psychology/1994-messick.pdf): a test can be too narrow, or measure other things as well | A framework for judging tests, not a finding |
| Three options for each question, not four | [Rodriguez, 2005](https://doi.org/10.1111/j.1745-3992.2005.00006.x), a meta-analysis, and [a 2008 review](https://pubmed.ncbi.nlm.nih.gov/19004145/): about the same quality as four or five | We read the 2008 review's abstract and how others report Rodriguez, not his full paper |
| New questions, not the ones from the quizzes | [Butler, 2010](https://profiles.wustl.edu/en/publications/repeated-testing-produces-superior-transfer-of-learning-relative-/): repeated tests helped people answer new questions a week later, more than studying again did | Experiments with prose passages, not with labs |
| Answers that say where to go next | [Authoring guide](../../module-authoring-guide.md), items 14 and 16 | Sources are listed there |

Five questions are few. With three options, guessing passes a module about 1 time in 22, and all
four modules about 1 time in 240,000. A learner who knows the module can still miss two by bad
luck, and then takes five more.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| Someone who did the labs can pass the practical | Every command in it runs in order on a clean machine, with one right answer for each task in between, and the check passes | `scripts/run-white-belt-practical.sh`, in Live Acceptance every night |
| Unfinished work doesn't pass | The check fails, with the right reason, before Task 1, with production down, with the older version live, with a wrong rate, and with the agent stopped | The same script |
| Modules 3 and 4 still work after their checks moved to shared files | Their labs pass | Live Acceptance |
| The answers give nothing away | In each set 7 are A, 7 B and 6 C, and the right answer is the longest one 6 times in 20, about what chance gives | Counted when the sets were written |
| Its stack tags, targets and ports exist | The checks read `practical.md` like a lab | `check-lab-pins.sh` and `check-lab-commands.sh` |
| The questions are clear and fair | Three people who did Modules 1 to 4 take both sets. A question that someone who knows the subject gets wrong is rewritten | Before learners are invited |

## Not checked yet

- **Nobody has taken it.** The times are guesses, and so is how hard it is.
- **A Mac.** The scripts avoid anything that needs GNU tools or a newer Bash than macOS has.
- **Module 0** isn't covered, as before.
- **The other belts.** The Green, Brown and Black exams have the same kinds of problem, and Yellow
  Belt has no assessment.
