---
name: verify-ui-ai
description: >-
  AI judgment as one-time evidence that a visual problem is solved, Level 6, the final resort. Use
  ONLY when /verify-ui (computed styles, bounding rects, pixel diff) cannot express the check AND a
  Playwright spec is intractable, for example canvas editors, zoomable surfaces, free-form drawing,
  layered compositing. Dispatches a subagent through the Agent tool with the procedure and the
  verdict criteria in its prompt. NEVER for CI gates, never for repeated checks, never through
  `claude -p`. Triggers: 'verify ui ai', 'AI verify', 'L6 verify', 'final resort test', 'AI-based
  visual confirmation'.
---

# verify-ui-ai

A subagent that did not make the change drives the browser, applies criteria you wrote down before, and returns a structured verdict. The verdict is evidence that a problem was solved **once**. It is not reproducible, so it is not a test.

## When to use

All three must hold:

1. **Level 5 cannot express the check.** There is no DOM element with a stable bounding rect, and a pixel diff is too noisy. Otherwise use `/verify-ui`.
2. **An E2E test is intractable**: the surface depends on a camera, a zoom stack or free-form drawing. "Harder than usual" does not count. Otherwise write a spec.
3. **One-time evidence is enough.** A problem that can come back needs a deterministic spec, even a partial one.

Look for a number first. If internal state exposes sizes or positions (a test hook, `window.__state`), compute the ratio and assert it. Then you no longer need an AI.

## Hard rules

- **Never in CI.**
- **Dispatch through the Agent tool, never through `claude -p`.** A separate process does not see the session's permissions and skills, and its text has to be parsed again.
- **Do not commit the procedure as a `test-flow-*` skill.** It belongs to one task and nobody uses it again. A check that has to run again is a regression test, so write it as one.

## Dispatch

Write the criteria before you look at the result. Use a number wherever one exists, "looks right" lets the subagent agree with anything. The subagent starts without this conversation, so everything it needs is in the prompt:

```
You verify one visual result. Follow the steps exactly and do not change the criteria.

Goal: <one sentence: what has to be true on the screen>

Inputs: URL <...>, viewport <1440x900>, fixture <path>
Browser: use /verify-ui for computed styles and screenshots,
/headless-browser for flows with several steps.

Steps:
1. <exact action, with selector or coordinates>
2. <what to capture: screenshot name, state to read>

Criteria:
- PASS: <e.g. image width / canvas width differs by less than 2% between A and B>
- FAIL: <what failure looks like>
- INCONCLUSIVE: a step could not be done, or the evidence is missing. Never guess.

Return: verdict, the measured values, one line of summary, the paths of the screenshots.
Do not post anything and do not change any code.
```

Look at the screenshots yourself before you accept a PASS. `INCONCLUSIVE` is not a pass.

## Verify against the PR preview deploy

When the project cannot be served locally, point the check at the preview of the PR:

```bash
PREVIEW_URL="$(.claude/skills/verify-ui-ai/scripts/resolve-preview-url.sh)"      # PR of the current branch
PREVIEW_URL="$(.claude/skills/verify-ui-ai/scripts/resolve-preview-url.sh 42)"   # or by number
```

The script reads the latest PR comment with the marker `<!-- cf-preview-pr -->` and takes the `*.workers.dev` or `*.pages.dev` address from it. The address stays the same across commits, so a `200` may come from an old build: the script fails when the commit in the comment does not belong to the PR, and warns when the comment names no commit. Then it waits up to three minutes for a `200`. It needs `gh` and `curl`.

## Keep the evidence

Post the prompt, the verdict and the screenshots to the pull request or issue that needed them. Do not commit screenshots.
