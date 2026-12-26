# White Belt Questions, Second Set

**Time**: about 5 minutes for each module you repeat (a guess)
**You pass with**: 4 of 5 right in each module you repeat

These are for the modules where you had fewer than 4 right in the [first set](questions-a.md).
They ask about the same things in another way. Do the parts that the first set pointed you to
before you start.

## Module 1: Internal delivery platforms

**1. The platform team chose one logging tool, so that no team has to compare ten. Which of the three characteristics of a platform is that?**

- A) Self-service
- B) Curated and opinionated
- C) Built on standards

**2. Which sign tells you most about whether a platform works as a product?**

- A) The number of tools it contains
- B) The number of tickets its team closed
- C) More teams choose it, and say that it saves them time

**3. A new team wants to start a web service. What does a golden path give them?**

- A) A ready-made start with tests, a container and a spec
- B) A rule that they must follow in every case, with no exceptions
- C) A list of people to ask

**4. Spotify reports that starting a new website went from about 14 days to less than five minutes. What does that tell you about your company?**

- A) You'll save the same time
- B) It is one company's own account, so measure yours
- C) The figure must be wrong

**5. You want to know who owns a service, and where its documentation is. Which part of uFawkesDevX do you open?**

- A) Coder
- B) The Score service
- C) Backstage

## Module 2: DORA metrics

**6. A team deployed ten times to production, and three failed. It also deployed twenty times to staging, and five failed. What is its change failure rate?**

- A) 25%
- B) 30%
- C) 27%

**7. Which of these does lead time for changes leave out?**

- A) The time you spent thinking before the first commit
- B) The time that a change waited for someone to review it
- C) The time the pipeline ran

**8. A release fails at 14:00. You put the old version back at 14:10. The bug is fixed and released at 17:00. What is the recovery time?**

- A) Three hours
- B) Two hours and 50 minutes
- C) Ten minutes

**9. You see a deployment in the logs, but the deployment frequency didn't move. What do you check first?**

- A) Whether the dashboard has the right colours
- B) Whether the event also reached the service that computes the metrics
- C) Whether the app still answers fast enough when many people are using it

**10. What is the best use of these metrics?**

- A) Compare one application with its own past
- B) Rank the teams in your company from best to worst
- C) Reach the numbers of the elite group

## Module 3: GitOps

**11. The agent is stopped. A colleague pushes a new version to Git. What runs now?**

- A) The new version
- B) Nothing
- C) The old version, until the agent starts again

**12. Someone removes the running app by hand. The agent is running, and nothing changed in Git. What happens?**

- A) The agent starts the app again
- B) The agent removes the app from Git too
- C) The app stays away until someone pushes

**13. A file says which app should run and on which port, but not how to start it. Which GitOps principle is that?**

- A) Pulled automatically
- B) Declarative
- C) Versioned and immutable

**14. You ran `git revert`, but the app still shows the mistake after a minute. The agent is running. What is the likely reason?**

- A) You didn't push
- B) `git revert` only works on the newest commit
- C) The agent has to be told about a revert

**15. What does an agent need, to do its job?**

- A) The right to write to Git, so that it can record what it has changed
- B) A login to every developer's laptop
- C) The right to read Git, and to change the environment it runs in

## Module 4: Your first deployment

**16. You build the image again from the same commit, just for production. What is the risk?**

- A) The commit in Git changes
- B) It can hold something you never tried, such as a newer library
- C) Staging stops working

**17. `docker ps` shows the image `my-app:3f1c2a9b7d10`. In these labs, what is the part after the colon?**

- A) The date of the build
- B) The environment that the container runs in
- C) The commit it was built from

**18. Where does the password of the production database belong?**

- A) Outside Git, in a place made for secrets
- B) In `deploy/production.env`, beside the other settings
- C) In the image

**19. Production fails because a setting is missing there. What could have caught that before the release?**

- A) Testing in staging twice
- B) A check that both settings files have the same names in them
- C) Building the image again

**20. When is going back to the last version the right first step?**

- A) When it worked, and the new version changed no data
- B) Only after you've found the bug and know how to fix it
- C) When the new version is less than a day old

---

## Answers

Write down all your answers before you open this.

<details>
<summary>Show the answers</summary>

### Module 1: Internal delivery platforms

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 1 | **B** | Someone made a careful choice, so that others don't have to. | [Module 1, "The Three Characteristics"](../../modules/white-belt/module-01-what-is-idp.md) |
| 2 | **C** | Adoption and time saved are about the customers. The other two are about the platform team. | [Module 1, "Key Principles"](../../modules/white-belt/module-01-what-is-idp.md) |
| 3 | **A** | It is the supported, easy way to do a common job. You used one with Cookiecutter. | [Module 1's lab, Step 4](../../white-belt/module-01-what-is-idp/lab-01/instructions.md) |
| 4 | **B** | There was no comparison group, and your company starts from somewhere else. | [Module 1, "Real-World Example: Spotify"](../../modules/white-belt/module-01-what-is-idp.md) |
| 5 | **C** | Backstage holds the catalog of services, owners and docs. | [Module 1's lab, Step 3](../../white-belt/module-01-what-is-idp/lab-01/instructions.md) |

### Module 2: DORA metrics

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 6 | **B** | Three of ten. Only production counts, because that is what users get. | [Module 4's lab, Step 7](../../white-belt/module-04-first-deployment/lab-01/instructions.md), and [Module 2, "Change Failure Rate"](../../modules/white-belt/module-02-dora-metrics.md) |
| 7 | **A** | The clock starts at the commit. | [Module 2, "Lead Time for Changes"](../../modules/white-belt/module-02-dora-metrics.md) |
| 8 | **C** | It ends when users have a working app again, not when the bug is gone. | [Module 2, "Failed Deployment Recovery Time"](../../modules/white-belt/module-02-dora-metrics.md) |
| 9 | **B** | Logs and metrics are two separate places. An event can reach one and not the other. | [Module 2's second lab, "What this lab does"](../../white-belt/module-02-dora-metrics/lab-02/instructions.md) |
| 10 | **A** | DORA's bands move every year, and applications differ. Your own trend tells you more. | [Module 2, "The Performance Spectrum"](../../modules/white-belt/module-02-dora-metrics.md) |

### Module 3: GitOps

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 11 | **C** | Pushing only changes Git. The agent does the rest, and it isn't there. | [Module 3's lab, Step 4](../../white-belt/module-03-gitops-principles/lab-01/instructions.md) |
| 12 | **A** | Git still says that it should run. | [Module 3's lab, Step 4](../../white-belt/module-03-gitops-principles/lab-01/instructions.md) |
| 13 | **B** | You write down what should be true, not the steps. | [Module 3, "The four principles"](../../modules/white-belt/module-03-gitops-principles.md) |
| 14 | **A** | The agent reads the shared repository. Your revert is still only in your own copy. | [Module 3's lab, Steps 3 and 5](../../white-belt/module-03-gitops-principles/lab-01/instructions.md) |
| 15 | **C** | It reads what should run and makes it so. It never changes Git. | [Module 3, "Push or pull"](../../modules/white-belt/module-03-gitops-principles.md) |

### Module 4: Your first deployment

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 16 | **B** | A second build can come out different. Build once, and use that image everywhere. | [Module 4, "Build once, deploy the same thing everywhere"](../../modules/white-belt/module-04-first-deployment.md) |
| 17 | **C** | So you can always say which version is running. | [Module 4's lab, Step 3](../../white-belt/module-04-first-deployment/lab-01/instructions.md) |
| 18 | **A** | Everyone who can read the repository or the image could read it there. | [Module 4's lab, Step 2](../../white-belt/module-04-first-deployment/lab-01/instructions.md): read the comment in the two settings files |
| 19 | **B** | Staging had the setting, so it would pass every time. | [Module 4's lab, "Think about it"](../../white-belt/module-04-first-deployment/lab-01/instructions.md) |
| 20 | **A** | Users get a working app at once, and you can look for the bug without them waiting. | [Module 4, "Every release should have a way back"](../../modules/white-belt/module-04-first-deployment.md) |

</details>

**4 or 5 right?** You've passed that module.

**Fewer than 4?** Do that module's lab again from the start, with an app or a message of your own.
Then ask about what is still unclear in
[Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a).

---

**Last Updated**: December 2026
