# Merge Conflict Write-up

## How the conflict was created (planned)
1. Created branch `feature/readme-update` from main and changed line 1 of
   README.md to "# DevOps Project - Branch Version".
2. Switched back to `main` and changed the same line to
   "# DevOps Project - Main Version".
3. Ran `git merge feature/readme-update`.

## What Git reported
    CONFLICT (content): Merge conflict in README.md
    Automatic merge failed; fix conflicts and then commit the result.

Git cannot choose between two different edits to the same line, so it stopped
and inserted conflict markers (<<<<<<<, =======, >>>>>>>) into the file.

## How it was resolved
1. Opened README.md and found the conflict markers.
2. Replaced the whole conflicting block with a single clean title,
   "# DevOps Project".
3. Checked no markers remained with `grep`.
4. Ran `git add README.md` and `git commit` to complete the merge.
5. Pushed to GitHub.

## Lesson
Conflicts happen when two branches edit the same lines. Pulling and merging
often, and keeping branches small, reduces them.
