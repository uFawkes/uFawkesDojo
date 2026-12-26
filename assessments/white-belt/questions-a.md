# White Belt Questions, First Set

**Time**: about 25 minutes (a guess)
**You pass with**: 4 of 5 right in every module

Answer without looking back, and write your answers down. One answer is right each time. The
questions are new, so remembering the quizzes won't be enough.

## Module 1: Internal delivery platforms

**1. Every new service waits two days until a colleague sets it up by hand. Which of the three characteristics of a platform is missing?**

- A) Self-service
- B) Curated and opinionated
- C) Built on standards

**2. A platform team has time to build one new thing. Which first step fits "platform as a product"?**

- A) Pick the tool that the team knows best
- B) Copy what a well-known company built
- C) Ask developers what slows them down

**3. One team needs something that the golden path doesn't cover. What should a good platform do?**

- A) Refuse, so that every team works the same way
- B) Let them leave the path for that part
- C) Rebuild the path around that one team

**4. In DORA's 2024 survey, people using a platform reported 8% lower delivery throughput. What is a sensible response?**

- A) Measure delivery before and after your own platform change
- B) Decide against a platform, because it would slow your teams down
- C) Ignore it, because it is a survey

**5. You post a `score.yaml` with a mistake in its structure. What does the Score service do?**

- A) It corrects the file and stores it
- B) It stores the file with a warning
- C) It refuses the file

## Module 2: DORA metrics

**6. A team deployed to production eight times. Two of those deployments failed. What is the change failure rate?**

- A) 25%
- B) 33%
- C) 75%

**7. A change is committed on Monday at 9:00, merged on Tuesday at 9:00, and live on Wednesday at 9:00. What is its lead time?**

- A) One day
- B) Two days
- C) Three days

**8. A power cut takes your app down for an hour. Does that count in failed deployment recovery time?**

- A) Yes, every outage counts
- B) Yes, if users noticed
- C) No, because no deployment caused it

**9. Your dashboard has shown a change failure rate of 0% for months. What do you check first?**

- A) Whether failed deployments are reported at all
- B) Whether you deploy too often
- C) Nothing, because 0% is the goal for every team

**10. In DORA's 2023 report, the teams that deployed most often also failed least. A colleague says: "So if we deploy more, we'll fail less." What does the report support?**

- A) Your colleague is right
- B) The two go together, and the cause is open
- C) Deploying more often makes teams fail more often

## Module 3: GitOps

**11. The agent is running, and you just fixed a setting on the live system by hand. How do you make the fix last?**

- A) Restart the app, so that it picks up the setting
- B) Tell the team not to touch it
- C) Put the same change in Git and push it

**12. Which of these is drift?**

- A) A commit that waits for review
- B) An app that runs with a setting that isn't in Git
- C) Two commits that change the same line

**13. "You can always look up exactly what version one was, and nobody can change it afterwards." Which GitOps principle is that?**

- A) Versioned and immutable
- B) Declarative
- C) Continuously reconciled

**14. A mistake went live three commits ago. The two commits after it are fine. What do you do?**

- A) Correct the running app by hand
- B) Revert that one commit, and push
- C) Delete the last three commits

**15. Someone steals the password that your pipeline uses. In which setup can they change production with it?**

- A) When an agent beside the app pulls from Git
- B) In both setups alike
- C) When the pipeline pushes to production

## Module 4: Your first deployment

**16. You have one container image. What turns it into a release for production?**

- A) The settings of production
- B) A second build
- C) A test that passes in staging

**17. A user reports a bug in production that you don't see in staging. What do you check first?**

- A) The newest commit in Git
- B) Which commit and which settings run in each
- C) How long the last build took

**18. Why keep the settings of each environment in Git?**

- A) It makes the image smaller
- B) It is a safe place to keep passwords and other secrets
- C) An older version can come back with the settings it had

**19. A release passed in staging. What does that tell you about production?**

- A) It will work there too
- B) The image works, but production's settings can still break it
- C) Nothing at all

**20. The new version removed a column from the database, and now it fails. A colleague wants the old version back at once. What do you say?**

- A) First check that the old version can work without that column
- B) Go ahead, because going back to a version that worked is always safe
- C) Deploy the new version to staging again

---

## Answers

Write down all your answers before you open this.

<details>
<summary>Show the answers</summary>

### Module 1: Internal delivery platforms

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 1 | **A** | Nobody can start without asking someone else. | [Module 1, "The Three Characteristics"](../../modules/white-belt/module-01-what-is-idp.md) |
| 2 | **C** | Developers are the customers, so start with their problem. | [Module 1, "The Platform as a Product Mindset"](../../modules/white-belt/module-01-what-is-idp.md) |
| 3 | **B** | The path covers the common cases. Teams with an unusual need get a way out. | [Module 1, "Key Principles"](../../modules/white-belt/module-01-what-is-idp.md) |
| 4 | **A** | The survey shows a real risk, not what will happen to you. Your own numbers can show that. | [Module 1, "Why It Matters"](../../modules/white-belt/module-01-what-is-idp.md) |
| 5 | **C** | It checks the spec against a schema first, and answers `Invalid Score specification`. | [Module 1's lab, Step 5](../../white-belt/module-01-what-is-idp/lab-01/instructions.md) |

### Module 2: DORA metrics

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 6 | **A** | Two of eight. The failed ones count in the total too. | [Module 2, "Change Failure Rate"](../../modules/white-belt/module-02-dora-metrics.md) |
| 7 | **B** | The clock runs from the commit until it runs in production. | [Module 2, "Lead Time for Changes"](../../modules/white-belt/module-02-dora-metrics.md) |
| 8 | **C** | The metric is about deployments that fail. That is why DORA stopped using MTTR. | [Module 2, "Failed Deployment Recovery Time"](../../modules/white-belt/module-02-dora-metrics.md) |
| 9 | **A** | Even DORA's 2023 elite group was at 5%. Zero for months often means missing data. | [Module 2, "Change Failure Rate"](../../modules/white-belt/module-02-dora-metrics.md) |
| 10 | **B** | A survey shows what goes together. It can't show which one causes the other. | [Module 2, "How strong is this evidence?"](../../modules/white-belt/module-02-dora-metrics.md) |

### Module 3: GitOps

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 11 | **C** | The agent puts back whatever Git says, so Git has to say it. | [Module 3's lab, Step 4](../../white-belt/module-03-gitops-principles/lab-01/instructions.md) |
| 12 | **B** | What runs is no longer what Git says. | [Module 3, "The idea"](../../modules/white-belt/module-03-gitops-principles.md) |
| 13 | **A** | Every version is kept, and an old one never changes. | [Module 3, "The four principles"](../../modules/white-belt/module-03-gitops-principles.md) |
| 14 | **B** | `git revert` undoes one commit with a new one, and keeps the good work and the history. | [Module 3's lab, Step 5](../../white-belt/module-03-gitops-principles/lab-01/instructions.md) |
| 15 | **C** | A pipeline that pushes needs the right to change production. With an agent, it doesn't. | [Module 3, "Push or pull"](../../modules/white-belt/module-03-gitops-principles.md) |

### Module 4: Your first deployment

| | Answer | Why | Missed it? Go back to |
| --- | --- | --- | --- |
| 16 | **A** | A release is the image tied to the settings of one environment. | [Module 4, "Building, releasing and deploying"](../../modules/white-belt/module-04-first-deployment.md) |
| 17 | **B** | If the commits differ, you're comparing two versions. If they're the same, look at the settings. | [Module 4's lab, Step 3](../../white-belt/module-04-first-deployment/lab-01/instructions.md) |
| 18 | **C** | Going back needs the image, the spec and the settings of that version. Passwords don't belong in Git. | [Module 4, "Every release should have a way back"](../../modules/white-belt/module-04-first-deployment.md) |
| 19 | **B** | The image is the same. The settings aren't. | [Module 4's lab, Step 5](../../white-belt/module-04-first-deployment/lab-01/instructions.md) |
| 20 | **A** | Going back doesn't bring back the data. The old version may fail as well. | [Module 4, "Every release should have a way back"](../../modules/white-belt/module-04-first-deployment.md) |

</details>

**4 or 5 right in every module?** You've passed this part. Go on to the [practical](practical.md).

**Fewer than 4 in a module?** Go back to the parts named in the table, and do them again rather
than only reading them. Then answer that module's questions in the [second set](questions-b.md).

---

**Last Updated**: December 2026
