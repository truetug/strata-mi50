# HomeLab task queue

A task has one Markdown file with a stable name, such as
`LAB-001-inventory-inference-host.md`. The folder under `docs/lab/tasks/`
is the task status. Create a status folder on the first move into it.

| Folder | When to use it |
| --- | --- |
| `ready` | The assignment has a target, scope, and checkable acceptance criteria. |
| `in-progress` | An agent has claimed the task and recorded the claim. |
| `done` | The agent verified the acceptance criteria and recorded the result and evidence. |
| `blocked` | A resource, access decision, or outside action is needed to continue. |
| `needs-update` | The instructions or assumptions need revision, or the owner requests a fresh result after a change. |

## Hand off and run a task

1. The coordinator copies the [template](TASK_TEMPLATE.md) into `tasks/ready/`,
   assigns a unique ID, and fills in the target, scope, and acceptance criteria.
   Give the agent the task ID, queue checkout, and branch `tug/strata-lab`.
   Use the same handoff for an operator who receives separate runtime instructions.
2. The agent syncs the designated queue checkout, then reads the
   [repository rules](../../AGENTS.md), the [HomeLab guide](README.md), and the task.
   Move a ready task to `in-progress` before starting work. Keep its file name
   and record the observed UTC time, worker label, and queue revision in the
   task log.
3. Work within the task's scope. Append the actual setup, actions, and results.
   Update the original acceptance checklist in place. For each failed or skipped
   check, record the reason and the evidence available. Where a criterion
   allows an unknown value, record the missing field and why. A required
   criterion left open calls for `blocked` or `needs-update`.
4. Save the updated file and move it to the relevant outcome folder. In
   `blocked`, name what must happen before work can resume. In `needs-update`,
   name what must change in the task or which result needs a fresh run.
   After the push succeeds, report the task ID, status, published commit,
   and any open prerequisite for the next task. If the result is still local,
   say so in the reply.
5. The coordinator moves a resolved task back to `ready` when it can be
   run again. The coordinator can move a done task to `needs-update` when its
   baseline needs a new measurement. Keep previous attempts and evidence in the
   same file. Add each new attempt as another log entry.

The coordinator assigns one agent per task ID. A retry or repeated Telegram
message for a task already in `done` should return its existing result.
The coordinator reopens the card before any new run. If a task has moved
since handoff, check its current status before working from an older copy.
Resume an interrupted attempt with its current owner, or record a
reassignment before another worker takes over.

Before committing, review the shared summary for credentials, per-host paths,
and private service endpoints. For local-only evidence, use an evidence ID
and filenames the operator can resolve on HomeLab. Keep the captured files
in the operator's directory.

## Sync between checkouts

Use the designated HomeLab checkout for queue work. Commit and publish
card changes on `tug/strata-lab`. Keep its published history intact.
Code branches can take source updates from `mi50`.

1. At the start of every assignment, check the branch and worktree in the
   designated queue checkout. Switch there with a clean worktree and pull
   before editing a card.

   ```sh
   git status --short --branch
   git switch tug/strata-lab
   git pull --ff-only origin tug/strata-lab
   ```

   On the first checkout, fetch `origin` and use
   `git switch --track origin/tug/strata-lab` to create the local branch.
2. After recording the claim, commit the move to `in-progress` and the log
   update together. Push the commit before starting on the host. A rejected
   push means the claim has not been shared. Fetch and check the current
   status before trying again.
3. At the end of the attempt, commit the result, status move, and any small
   evidence approved for Git. Confirm the current branch is `tug/strata-lab`
   before committing and pushing to `origin/tug/strata-lab`. If the push is
   rejected, keep the local commit, fetch, and check the remote task.
   Rebase unpublished commits only if the remote still has your claim and
   the updates do not conflict. If someone changed the task, coordinate
   before pushing. Use a normal push for every update.
4. The coordinator uses the same pull, commit, and push cycle when adding a
   task, revising it, or returning it to `ready`.

If a result was recorded on a temporary branch, keep that branch and its
commits. Pull the shared queue in its clean checkout and apply only the
reviewed card update there. For work an operator completed outside the queue,
record the verified outcome and move the current card to its new status.

After each move, use `git mv` to stage the rename and `git add` on the moved
file after editing the log. Review `git diff --cached` before committing.
For example, after staging the claim for `LAB-001`:

```sh
git commit -m "docs(lab): claim LAB-001"
git push origin HEAD:refs/heads/tug/strata-lab
```

If Git is unavailable, keep the result locally and report that it has not
been synchronized. Repeat the push when access is restored.
