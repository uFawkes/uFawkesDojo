# White Belt Practical

**Time**: about 75 minutes (a guess until learners have timed it)
**Runs against**: [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0) and [uFawkesObs v1.2.0](https://github.com/uFawkes/uFawkesObs/releases/tag/v1.2.0) (Docker Compose)
**You pass when**: the check at the end shows `Failed : 0`

You take a new app into production, deal with a colleague's faulty change, work out your numbers,
and then let Git run the app. You've done each of these in the labs, on another app.

This time you get the goal and not the commands. You may look anything up: the labs, your notes,
or the web. That is how the work is done outside a course too.

---

## Set up (10 minutes)

You need the uFawkesDevX and uFawkesObs folders from Modules 1 and 2. The commands expect them in
`~/dojo-labs`. If you still have apps running from Modules 3 and 4, do the **Clean up** part of
those labs first, because this uses the same ports.

```bash
cd ~/dojo-labs/uFawkesObs
make up-dora

cd ~/dojo-labs/uFawkesDevX
make up
make status

# Production deploys report to this address. Set it again if you open a new terminal
export DORA_INGESTION_URL=http://localhost:8088
```

You'll also keep a few notes.

From your uFawkesDojo checkout:

```bash
mkdir -p ~/dojo-labs/belt
cp assessments/white-belt/notes.md ~/dojo-labs/belt/notes.md
```

---

## Task 1: Put an app into production (15 minutes)

Make a new app called `belt-app` in your uFawkesDevX folder, from the Python template.

**Done when**:

- it has its own Git history
- the same commit runs in staging (port 8091) and in production (port 8092), and both are healthy

---

## Task 2: Handle a faulty change (20 minutes)

Your colleague Sam wants a page in production to show 1,000 items. This adds Sam's commit to your
app. Don't open the script first, because it gives the answer away.

From your uFawkesDojo checkout:

```bash
bash assessments/white-belt/incident.sh
```

Release Sam's change the way you release any change. It will go wrong. Then deal with it, in the
order that is best for your users.

**Done when**:

- users had a working app again before you looked for the cause
- production runs your newest commit, and <http://localhost:8092/items> shows `1000`
- staging runs that commit too
- you filled in the four parts of `~/dojo-labs/belt/notes.md`, a sentence or two each

---

## Task 3: Work out your own numbers (5 minutes)

Count the commits of `belt-app` that you put into production, and how many of them failed. Work out
the change failure rate. Write it at the top of `notes.md` **before** you look it up.

A commit counts once, even if you deployed it again to recover.

**Done when**: your number matches the one that uFawkesObs worked out. It needs about 20 seconds
after your last deploy.

---

## Task 4: Let Git run it (20 minutes)

Now a third copy of your app, one that nobody starts by hand. Use the agent from Module 3:

- The shared repository is `~/dojo-labs/belt/environment.git`. Your own copy is up to you.
- Its `compose.yaml` runs one service, called `web`, on <http://localhost:8093>. It uses the image
  of your newest `belt-app` commit. You built it in Task 2, and the app listens on port 8080
  inside the container.
- When that works, put your **first** version live through Git, as if by mistake. Then take the
  mistake back, also through Git.

**Done when**:

- port 8093 shows your newest version, and the agent put it there
- the history in the shared repository shows the mistake and how you took it back

Leave the agent running for the check.

---

## Check your work (5 minutes)

It removes the app on port 8093 once, to see whether the agent puts it back.

From your uFawkesDojo checkout:

```bash
bash assessments/white-belt/validate.sh
```

**Expected**: `Passed : 11`, `Failed : 0`. Each line that fails says what to do next. Fix it, and
run the check again.

---

## Compare your notes with ours

The check can only see that you wrote something. Read these after your check passes.

<details>
<summary>Show our notes</summary>

- **What went wrong**: Sam wrote the number as `1,000` in `deploy/production.env`. The new code
  turns the setting into a whole number when the app starts, and Python can't read one with a
  comma in it. So the app stopped at once.
- **What I did first, and why**: I deployed the last version that worked. Users were waiting, and
  that version was seconds away. The change touched no data, so going back was safe.
- **Why staging didn't show it**: Staging ran the same image with its own setting, `20`, which is
  a valid number.
- **What would catch it next time**: A check that reads both settings files before a release. Or
  code that says which setting is wrong. A second pair of eyes on the change could help too.

Give yourself a pass on a part if it says the same thing in your words. If yours blames Sam, look
again: the next person can make the same slip, unless something catches it.

</details>

---

## Clean up

Stop the agent first: press `Ctrl+C` in its terminal. Then:

```bash
docker compose -p dojo-gitops down
docker compose -p belt-app-staging down
docker compose -p belt-app-production down

cd ~/dojo-labs/uFawkesDevX && make stop
cd ~/dojo-labs/uFawkesObs && docker compose --profile core --profile dora down
```

Keep `belt-app` and `~/dojo-labs/belt`. They show what you did.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Something from a lab doesn't work here | Each lab ends with a table like this one: [Module 1](../../white-belt/module-01-what-is-idp/lab-01/instructions.md#troubleshooting), [Module 2](../../white-belt/module-02-dora-metrics/lab-01/instructions.md#troubleshooting), [Module 3](../../white-belt/module-03-gitops-principles/lab-01/instructions.md#troubleshooting), [Module 4](../../white-belt/module-04-first-deployment/lab-01/instructions.md#troubleshooting) |
| `incident.sh` says that production has to run your newest commit | Finish Task 1. Without a working version, you'd have nothing to go back to |
| The check knows no deploys, or fewer than you made | Some ran without `DORA_INGESTION_URL`. Start again with a new name, as below |
| You want to start again | Use another name, such as `belt-app-2`, because uFawkesObs still counts the old one. Do **Clean up**, remove `~/dojo-labs/belt`, and put `APP=belt-app-2` in front of the two `bash` commands |

---

➡️ **Next**: back to the [assessment](README.md).

**Last Updated**: December 2026
