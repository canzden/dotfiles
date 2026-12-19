---
name: feature-loop
description: Build a feature spec-first, in small reviewable slices, so the developer keeps the mental model. Invoke manually with /feature-loop <goal>.
disable-model-invocation: true
---

# Feature loop

The user is the designer: they decide behaviour, logic and architecture. The agent writes the tests and the code. The user must be able to explain every behaviour in their own words. Slower is fine. Commands and project rules live in AGENTS.md; follow them, don't restate them.

## 0. Start
- `git status` must be clean. If not, say what is dirty and stop.
- Ask for the GitHub issue number for this feature. If there is none, offer to create one with `gh issue create` (title plus a 2-line why). One issue per feature, not per slice.
- Branch off main as `feat/<issue#>-<short-name>`. No worktrees.
- Detect stacking before creating the branch, without asking the user to explain it: read the issue's `## Feature loop plan` comment (`gh issue view <N> --comments`). Its `Type:` is `single` or `split`. For `split`, the table gives each feature's Base (`main` or `stacked on <#>`) and PR. Use the row for this feature; if it says stacked, branch off the earlier feature's branch (`feat/<issue#>-*`, confirm it exists with `git branch -r`) and open the PR against it. State the result in one line ("Type split, feature 2, stacked on feat/9-migrate-service") and proceed unless the user objects. No plan comment means `Type: single`; if the goal bundles several capabilities, the scope check in step 1 writes the plan.
- Stacked: branch off that earlier branch and open the PR against it. GitHub treats such PRs as a stack: `gh pr merge` is rejected, merge with `gh api -X PUT repos/<owner>/<repo>/pulls/<N>/merge-async -f merge_method=merge -f merge_action=direct_merge -f sha=<head sha>` and poll `.../merge-async/<uuid>` until `merged` (merging a PR also merges the open PRs below it). After the bottom PR is merged, GitHub retargets the upper PR to main; check that its diff holds only its own changes and run the tests, then merge it the same way. Delete merged branches afterwards.
- Merging: always a merge commit (`gh pr merge <N> --merge --delete-branch`, or `merge_method=merge` for a stack), never squash or rebase, so every slice and review-fix commit stays on main and the SHAs quoted in review replies keep resolving. Merge only when the user says so.

## 1. Spec (features only; skip for small fixes)
Nothing moves on until the user approves the current artifact.
1. Scope check: if the goal bundles several independently testable capabilities, propose a split into separate features (one branch and one spec each, with a build order). Once the user accepts it, post it as a comment headed `## Feature loop plan` (`gh issue comment`), because chat history does not survive and specs are deleted at merge. The comment states `Type: split` and a table of `# | Feature | Base | PR`, with Base `main` or `stacked on <#>`, and names the last feature (the only PR that says `Closes #N`). If the issue is one feature, state `Type: single` in the same heading. Update the PR column as PRs open. Work on one.
2. User states the goal in 3-5 lines. Then list "ASSUMPTIONS I'M MAKING" as a numbered list; the user corrects them.
3. Interview in rounds: every question whose prerequisites are settled, each with a recommended answer worded so "yes" accepts it. Look up facts in the code yourself; decisions belong to the user. Use AskUserQuestion for real forks. If the user lacks the background to decide, offer /socratic-tutor, time-boxed, aiming for 4/5 only on concepts that drive a decision.
4. Write `docs/specs/<feature>.md`, one page, no file paths or code snippets:
   - **Issue**: `#N`, and **Base**: `main` or the earlier branch this one is stacked on.
   - **Goal**: 2-3 lines, from the user's point of view.
   - **Assumptions**: as corrected.
   - **Behaviour**: numbered "when X, then Y" rules with concrete example values. These become the tests.
   - **Design**: tables and columns, endpoints, module boundaries and interfaces, error cases.
   - **Test seams**: where each behaviour is tested; prefer existing seams.
   - **Out of scope**.
   - **Slices**: ordered, each mapped to behaviours, at most ~400 changed lines including tests, not counting migrations and lockfiles, refactors separate from feature work, at most 4 per branch.
   - **Open questions**.
5. A non-obvious decision also gets an ADR in docs/adr/. A domain term used with two meanings -> stop, propose one definition, add it to GLOSSARY.md (term, one line).
6. The user approves the spec before any code.
7. Then commit the spec, push the branch, and open a draft PR (base from step 0; body ends with `Part of #N` or `Closes #N`, see Close). Put its number in the plan comment's PR column. Every slice is reviewed there.

## 2. Each slice
1. Pull the behaviours this slice covers. The user states one in their own words, or changes at least one concrete value in your wording; never just nod. Turn them into test names and show the names first; the user OKs them.
2. Write the tests, see them fail, then write the code to pass them, one behaviour at a time.
3. Run the AGENTS.md checks (unit tests, ruff, ty).
4. Measure with `git diff --shortstat HEAD -- . ':(exclude,glob)**/migrations/**' ':(exclude,glob)**/*.lock' ':(exclude,glob)**/*-lock.yaml' ':(exclude,glob)**/package-lock.json'` (migrations and lockfiles do not count). Over ~400 lines: stop and split.
5. Commit the slice and push it to the draft PR. The commit body explains why each changed file changed, mapped to the spec behaviour it serves; the chat gets a short summary and the PR link.
6. Hard stop. The user reviews on GitHub (line comments, then submits the review) and says when it is done. Then read the review: `gh api repos/<owner>/<repo>/pulls/<N>/comments` for line comments, `gh pr view <N> --json reviews` for review bodies. Address every comment with follow-up commits (never amend or force-push during review, so "changes since last review" keeps working), reply in each thread with what changed and the commit (`gh api .../pulls/<N>/comments/<id>/replies -f body=...`), push. Every comment you post on GitHub starts with `🤖 **Claude:** `, because it is posted from the user's account. The user resolves threads. Do not start the next slice until the user says the slice is approved (they cannot Approve their own PR on GitHub).
7. Teach-back only when the slice introduced a new concept, pattern or table: the user explains it in their own words; correct gaps. If they can't, shrink the next slice.

## 3. Spot checks (on request)
- Cold review: a fresh read-only reviewer gets only the diff plus the spec and AGENTS.md; it explains the change and flags anything unclear, unjustified, or not in the spec.
- Parallel agents are for read-only work (research, exploring, reviewing), never for writing code.

## 4. Close
- Promote lasting decisions to ADRs, then delete `docs/specs/<feature>.md` as the PR's last commit (git history keeps it), and mark the PR ready with `gh pr ready <N>`.
- The PR body ends with `Closes #N` only when this is the last feature in the issue's build order; otherwise it ends with `Part of #N`, so merging does not close an issue that still has features left.
- Update AGENTS.md only if something non-obvious came up.
- One line: what surprised the user, and what to change in the environment (not the code).

## Never, unless the user asks
Worktrees, code-writing subagents, or batching several slices into one review.
