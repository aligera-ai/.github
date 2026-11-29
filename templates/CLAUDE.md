# <repo name>

<One sentence: what this repo does and for whom.>

Read first: the Aligera standards, https://github.com/aligera-ai/.github/blob/main/STANDARDS.md
They win over anything else unless this file says otherwise, with a reason.

## Piece
- Family: client `<key>` / product / internal
- Kind (STANDARDS.md section 2): <engine | app | cli | automation | site | data>
- Leaf: <instance and space it reads and writes, e.g. Leaf de la Metálica, space MDB>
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

## Rules for agents here
- Work on a branch and open a pull request if this is a client or money repo; never push to `main`.
- No secrets, no files over 5 MB, no client data in tests.
- Code, comments and commits in English; screens and messages for users in Spanish.
- <Anything specific to this repo.>
