# Plan: lesson links that work, and quizzes that wait

**Traces to:** items 4 and 6 of the [authoring guide](../../module-authoring-guide.md), and the lab
review of 2026-12-25.
**Status:** Built in one pull request, with this plan.

## Problem

- **Links between lessons broke on the site.** `lesson.html` shows a Markdown file, and left its
  links as they were. "Next: Module 4" at the end of Module 3 gave a "file not found" page. A link
  to a lab showed the raw file.
- **16 of 20 modules gave their quiz answers away.** The right option was ticked, on the site and on
  GitHub, and most had the explanation under it. Trying to answer first is what helps learners
  remember. Seeing the answer first takes that away.

## Design

- **In the Markdown**, options are a plain list. The answer and its explanation are folded away
  under "Show answer". That works on GitHub too. The Black Belt modules already did this.
- **On the site**, a small script in `lesson.html` turns the options into choices. Picking one says
  whether it's right, and opens the explanation. Without a pick, "Show answer" still works.
- **Links** to other lessons open in the lesson page. Links to scripts and folders open on GitHub.
  Headings get the names they have on GitHub, so a link to part of a lesson works.
- **Nothing is stored**, and nobody is scored.

| Option | Why not |
| --- | --- |
| Only the script on the site | People who read on GitHub would still see the answers |
| A site generator | It replaces one page of about 100 lines of script, and adds a build |
| A quiz service with scores | It needs accounts and a server. The Dojo has neither |

## Changes along the way

- **Module 18's quiz** numbered two questions as 6. Its answers were right for the correct numbers.
- **Six module pages** linked to their lab with a path that was wrong on GitHub.
- **Four Brown Belt labs** linked to a part of the theory that doesn't exist. The new check found them.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| Every lesson that the site leads to opens | Chrome renders it with its title | `scripts/check-lesson-pages.py`, on each pull request that changes a lesson or a page |
| Links lead somewhere | Each lesson, part of a lesson and file that a link names exists | The same script |
| No answer shows before a pick | No ticked box, and as many questions to pick from as there are answers | The same script |
| Picking works | Right and wrong picks say so, and open the explanation | By hand, in a browser |
| No answer changed | The answer letter of each question is the one that was ticked before | Compared by script when the quizzes were converted |

## Not checked

- Whether the quiz questions are good. The right answer is the longest option in 120 of the 164
  questions, which gives it away in another manner.
- The practice questions in the labs, and in Module 0. They list our answers under the questions.
