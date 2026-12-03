# <repo name>

<One sentence: what this repo does and for whom.>

Read first: the Aligera standards, https://github.com/aligera-ai/.github/blob/main/STANDARDS.md
They win over anything else unless this file says otherwise, with a reason.

This repo uses the **light** template: a PoC or a small tool. When it becomes an MVP, follow
STANDARDS.md section 4, "Promoting a repo".

## Piece
- Family: client `<key>` / product / internal
- Kind (STANDARDS.md section 2): <engine | app | cli | automation | desktop | site | data>
- Phase: see `.aligera` (poc | mvp | production)
- Leaf: <instance and space it reads and writes, e.g. the client's Leaf, space ABC>
- Owner: <person>
- Registered in Leaf: <key of the object that describes this piece>

## How to run and test
```
<install>
<run>
<test>
```

## Data
- Reads: <Leaf types / server databases / files>
- Writes: <Leaf types / server databases / files>
- Never stores business data on the PC (localStorage, local folders).
- A PoC never writes to a client's real Leaf: it uses the test Leaf.

## Rules for agents here
- The pre-push hook (`.githooks/pre-push`) runs the checks; never skip it with `--no-verify`.
  If it fails, fix the cause or ask the person.
- No secrets, no files over 5 MB, no client data in tests.
- Code, comments and commits in English; screens and messages for users in Spanish.
- Unfinished work leaves a handoff on its Leaf object.
- <Anything specific to this repo.>
