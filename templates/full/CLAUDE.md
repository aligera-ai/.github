# <repo name> — rules for agents

<One sentence: what this repo does and for whom.>

Read first: the Aligera standards, https://github.com/aligera-ai/.github/blob/main/STANDARDS.md
They win over anything else unless this file says otherwise, with a reason.
The design is [docs/design.md](docs/design.md); decisions that are hard to undo are in
[docs/adr/](docs/adr/); where things stand and what comes next is in [docs/roadmap.md](docs/roadmap.md).

## Piece
- Family: client `<key>` / product / internal
- Kind (STANDARDS.md section 2): <engine | app | cli | automation | desktop | site | data>
- Phase: see `.aligera` (mvp | production)
- Leaf: <instance and space it reads and writes>
- Owner: <person>
- Registered in Leaf: <key of the object that describes this piece>

## Layout
- `<folder>` — <what lives there, and what it may not import>
- `docs/` — design, ADRs, roadmap. The README only points to them.

## Commands
```
<install>
<run>
<test>        # what the pre-push hook runs
<typecheck / lint, if any>
```

## Invariants (tests enforce them)
- <The few rules that must never break, e.g. "the engine has no UI and no network",
  "every price says where it comes from", "a sent quote is never recalculated".>

## Data
- Reads: <Leaf types / server databases / files>
- Writes: <Leaf types / server databases / files>
- Never stores business data on the PC (localStorage, local folders).

## Hard rules
- Secrets live in `.env` (gitignored): agents never read, print, log or commit them, and never put
  one on a command line. `.env.example` holds empty values.
- No files over 5 MB, no client data in fixtures. Real cases are anonymous and say where each value
  comes from. A failing real case is never fixed by changing its data (ALI-999).
- English everywhere in the repo: code, comments, docs, commits, PRs. Screens and messages for users
  in Spanish.
- Conventional Commits, no AI attribution.
- A permission prompt or deny rule is a stop: ask the person, never work around it.

## How work gets into main
- One branch per piece of work, from `origin/main`. One writer per branch.
- Every change goes through a pull request, opened as a draft. `main` never takes a direct push
  (the pre-push hook refuses it).
- **Local evidence** stands in for CI: the pre-push hook green (secrets, sizes, tests) on the head
  being merged. Never skip it with `--no-verify`.
- **Review by default**: before merging, a fresh agent that did not write the code reviews the PR
  (skill `aligera-review`). Skipping it is a deliberate choice written in the PR body:
  `Review skipped: <reason>`.
- CI (GitHub Actions) runs only on a version tag, on a PR labelled `ci`, or by hand. Label `ci` when
  local evidence cannot stand in (workflows, install scripts, anything only a clean machine catches).
- Releases: anything installed on a client PC ships as a `vX.Y.Z` tag with notes (skill
  `aligera-release`). Client PCs install releases, never clones of the repo.
- Unfinished work leaves a handoff on its Leaf object.
