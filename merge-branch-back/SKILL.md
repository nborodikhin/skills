---
name: merge-branch-back
description: Use when the user wants to merge or squash a local git branch back into the branch it was cut from - phrasings like "merge this branch back", "squash my feature branch into main", "land this branch locally", "fold my branch back in", or wrapping up work on a branch without opening a pull request. Figures out the base branch, warns when the work should really go through a GitHub PR, and runs a --no-ff or squash merge. Reach for it whenever someone wants to combine a local branch into its parent outside a PR flow, even if they don't say "merge back" verbatim.
disable-model-invocation: true
compatibility: Requires git.
---

# Merge a branch back

Fold the current branch into the branch it was cut from - either a real merge
commit (`--no-ff`) or a squash. The whole point of this skill is to do that
*carefully*: pick the right target, avoid quietly bypassing a review that should
have happened on a remote, and never guess when a wrong guess rewrites history on
the wrong branch.

Work through the steps in order. Each guard exists because getting it wrong is
expensive to undo, so when something is ambiguous, stop and ask rather than pushing
through.

## 1. Find the current branch and its base

The current branch is the one being merged *from*. Get it with
`git branch --show-current`. If that comes back empty you are on a detached HEAD -
there is nothing to merge back, so stop and say so.

Then work out the **base branch** - the branch this one was cut from and should
merge back into. Git doesn't record parentage, so infer it as the **closest ancestor
branch** and *confirm before acting*:

1. **Gather ancestor branches.** For every local branch except the current one
   (`git for-each-ref --format='%(refname:short)' refs/heads/`), keep the ones whose tip
   is an ancestor of the current branch: `git merge-base --is-ancestor <candidate> <current>`
   succeeds. This filter is what keeps *sibling* branches out - a branch with commits of
   its own that aren't in yours was not your parent.
2. **Pick the closest one.** For each surviving candidate, count the commits between it
   and the current branch: `git rev-list --count <candidate>..<current>`. The base is the
   candidate with the *fewest* - the branch you most recently diverged from. Break ties
   toward the default branch (`main`/`master`).

Do not just merge into `main` because it's an ancestor. It usually is - but so is
whatever `main` was branched from, and so is an intermediate branch you actually stacked
on. When you branch straight off `main`, `main` is the closest ancestor and wins on its
own. But for a branch stacked on, say, `develop` (which itself descends from `main`), the
closest-ancestor count correctly picks `develop` over `main` - merging into `main` there
would drag `develop`'s commits along with it. The same "fewest commits" ranking also
sinks stale, already-merged branches: they're older, so they're farther, so they lose.

Show the user what you found and why, then confirm — e.g. "This looks like it was
branched from `main` (3 commits ahead). Merge `openspec/foo` back into `main`?"

**Stop if you cannot identify a base branch** - no other branch qualifies, or the
current branch *is* the default branch with nothing above it. Do not fall back to
merging into an arbitrary branch. Ask the user to name the target, and if they can't,
there's nothing safe to do here.

## 2. Check the remote situation

Merging locally is fine for local-only work, but if the branch lives on a remote it
usually shouldn't be collapsed by hand - that skips the pull request where review and
CI happen. So check before proceeding:

- **A remote exists and this branch has a remote-tracking branch** (`git remote`
  is non-empty *and* `git rev-parse --abbrev-ref @{upstream}` succeeds for the current
  branch): **warn the user**. Merging locally bypasses the PR flow - this work has been
  pushed, so a pull request is probably the right vehicle for it. Only continue if they
  clearly say they want the local merge anyway.
- **A remote exists but this branch was never pushed** (no upstream): **confirm** they
  really mean to merge it locally rather than push and open a PR. Less alarming than the
  case above, but still worth a beat.
- **No remote at all**: this is a local repo; merging locally is the expected path.
  Proceed.

## 3. Make sure the tree is clean

Run `git status --porcelain --untracked-files=no` - this is only about **tracked** files.
Uncommitted changes to tracked files will block or tangle the branch switch and merge, so
if that command prints anything, stop and let the user commit or stash first. Untracked
files (scratch, build output, local notes) are the user's business and don't affect the
merge, so leave them be and don't let them block anything - which is why the command
excludes them rather than filtering the output after the fact.

## 4. Merge, or squash

Confirm which the user wants if they haven't said. Both switch to the base branch first.

**Merge** (keeps the branch's individual commits under one merge commit):

```bash
git switch <base>
git merge --no-ff <current>
```

**Squash** (collapses the whole branch into a single new commit on the base):

Squash discards the individual commit messages, so agree on the final message *first*.
Propose one from the branch's own history — `git log <base>..<current> --oneline` is a
good starting point — and confirm it with the user before touching anything. Then:

```bash
git switch <base>
git merge --squash <current>
git commit -m "<the message you agreed on>"
```

`--squash` stages the changes but deliberately does not create the commit, which is why
the explicit `git commit` is part of the step, not an afterthought.

## After the merge

If git reports conflicts, don't try to force past them - report what conflicted and let
the user drive the resolution. Once the merge lands cleanly, say what happened (which
branch went into which, merge vs squash) and offer to delete the now-merged branch —
but only delete it if they say yes.
