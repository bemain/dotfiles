# GitHub workflow

This is how work moves in the person's projects. It applies to every rig; a rig's own files point here.

## Where work lives

GitHub is the single source of truth. An issue holds the work's spec, its done criteria and its status, and the pull
request that delivers it closes it. OpenRig queue items carry handoffs between seats and cite the issue (`#123`);
they never restate its spec. Do not create OpenRig missions or slices for this work.

Labels:

- `ready-for-agent`: specified well enough for a builder to take.
- `in-progress`: a seat is working on it.
- `needs-human`: the person must act (merge, decide, release). The lead does not merge these.
- `bug` and `enhancement`: the kind of work. Every issue gets one.

## Small and large work

Small work gets no issue. The seat does it and the commit or pull request is the record. If small work is deferred,
open an issue for it so nothing is lost.

Work is large when it needs more than one session, needs builders working in parallel, or its done criteria can't be
stated in two sentences. The seat that aligned with the person says it is large and waits for their go-ahead before
planning. Then it runs `to-spec` (a parent issue) and `to-tickets` (sub-issues with blocking links).

## Who does what

- **Alignment:** for a new project, the kernel advisor aligns with the person using `grill-with-docs`; for a change
  to an existing project, that project's lead uses `grilling`. The seat that aligned writes the tickets.
- **New project handoff:** the advisor creates the repository if needed and writes the spec issue, the operator
  starts a team for it, and the lead receives the issue in a queue item.
- **Assignment:** the lead gives a builder one ticket at a time in a queue item citing the issue, and sets
  `in-progress` on it.
- **Building:** one branch and one pull request per ticket. The builder follows `implement`: test-first at the
  agreed seams, then its own `/code-review`.
- **Checking:** the review seat reviews the pull request against its issue with `code-review` (standards and spec),
  and the QA seat runs the actual software.
- **Merging:** the lead merges when review and QA pass, except pull requests labelled `needs-human`, which the
  person merges.

## Publishing authority

In a project the person has assigned to a rig, seats may, without asking each time: push branches, open pull
requests, create, label, comment on and close issues, and merge as described above. Everything else that goes out
under the person's name still needs their word: releases, store submissions, force pushes, deleting branches or
tags, and anything in another owner's repository.

## Repository setup

A repository is set up the first time a seat writes an issue in it. Check before writing the first issue:

1. `AGENTS.md` at the repository root has a `## GitHub workflow` section.
2. The five labels exist: `gh label list`.

If either is missing, create the labels with `gh label create` (keep any existing label of the same name) and add
this section to `AGENTS.md`, creating the file if needed, with the repository's real test command filled in:

```markdown
## GitHub workflow

- Tracker: GitHub issues on this repository.
- Labels: `ready-for-agent`, `in-progress`, `needs-human`, `bug`, `enhancement`.
- Test: `<the command that runs this repository's tests>`.
- Small changes go straight to `main`; larger work goes through a pull request per ticket.
```

Commit that change like any other small change.

## Outside OpenRig

A plain Claude Code or Codex session in a repository does small work only and commits straight to `main`. When large
work comes up, say so and suggest moving the project into an OpenRig team.
