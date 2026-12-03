# Aligera repository standards

Status: **proposal from Javi, 29-nov-2026, pending Rodrigo** (Spanish summary in Leaf:
[ALI-1001](https://leaf.aligera.ai/o/ALI-1001)). The Leaf side of these rules is
[ALI-1000](https://leaf.aligera.ai/o/ALI-1000) (build criteria) with rules ALI-997, ALI-998 and ALI-999.
This file is about the repositories: naming, stack, phases, checks and releases.

Every agent working in an `aligera-ai` repository reads this file first (each repo's `CLAUDE.md` links here).

## 1. Naming

Three families, told apart by the name:

| Family | Name | Examples |
|---|---|---|
| Client-specific | `<leaf-space-key>-<what>`, lowercase. The prefix is the client's space key in its Leaf | `abc-app`, `abc-presupuestos`, `abc-panel` (a client whose Leaf space is ABC) |
| Aligera product (sold to several clients) | No prefix, a plain name | `programa-ventanas`, `leaf` |
| Aligera internal | `aligera-<what>` | `aligera-web`, `.github` (this repo) |

Personal or experimental projects do not live in `aligera-ai`.

Every repo also carries GitHub topics, so the org can be filtered:
- `client-<key>` (e.g. `client-abc`), or `product`, or `internal`;
- one type: `app`, `engine`, `cli`, `automation`, `desktop` (Omarchy configuration and themes), `site`, `data`.

While the org is being sorted out, two more family topics mark repos waiting for a decision: `personal`
(a personal project that should leave the org) and `to-decide` (family not settled yet).

Renaming an existing repo is decided case by case. GitHub redirects old names, but install scripts on client PCs
that clone by URL must be updated in the same change.

## 2. Stack by kind of piece

Pick the row; do not choose a stack on the day you start.

| Kind of piece | Stack | Notes |
|---|---|---|
| Business data | **Leaf** (TypeScript). Not reimplemented, not copied | Obras, trabajos, people, quotes, payments |
| Calculation and business logic | **TypeScript library**, no UI, no network, with tests (`vitest`), `pnpm` | E.g. the window engine. Runs on the client PC (ALI-1000, point 2) |
| Client desktop app (Omarchy) | **React + TypeScript** screens inside a native window: **Tauri** by default, **Electron** as fallback | Gate: a one-hour Tauri test on the client's real PC (Hyprland + NVIDIA can show blank windows). The React code must not depend on the shell |
| Omarchy desktop itself (bars, panels, launchers) | What Omarchy already uses (QML / Quickshell, shell scripts) | Only for the desktop shell, never for business screens |
| Client CLI (talks to Leaf or uses the engine) | **TypeScript**, one CLI per client (`abc …`) covering Leaf and its add-ons, compiled to a single executable (Bun or Deno) | Shares the engine and the Leaf client with the apps, so a rule changes in one place. Every screen action is also a CLI command, so agents and voice can do it |
| Standalone CLI installed on client PCs (no Leaf, no engine) | **Rust** (`clap`), a single binary | Omarchy tools, NAS, micros, device setup. The rule: a CLI's language follows the code it shares |
| Automations and agents | **Python with `uv`**, dependencies in a PEP 723 header | Micros, WhatsApp, mail, scheduled jobs. Internal scripts that are not installed on client PCs |
| Hardware glue | Rust (C++ only when the device's SDK requires it) | Microphone, printer, mice and keyboards |
| Loose HTML pages | The `cosas` repo, as drafts only | Nothing definitive lives there (ALI-998) |

Anything outside this table needs a line in Leaf saying why, before the first commit.

## 3. Rules for every repo

1. Default branch `main`. History starts with the first commit, and nothing lives without a remote.
2. `README.md` of one page: what it does, what it reads and writes in Leaf, how to run it, how to test it.
3. `CLAUDE.md` for agents, from the template (section 6), linking this file.
4. Commits: short, English, Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`…).
5. **No secrets in the repo**, ever: no `.env`, keys, tokens or passwords. Use `.env.example` with empty values.
   An exposed key is rotated and noted in ALI-309 (never its value).
6. **No heavy files in git**: nothing over 5 MB, no videos, audio, scans or exports. They go to Backblaze and
   the repo keeps the path. Generated data that can be rebuilt is not committed.
7. Client data (names, phones, ID numbers, addresses) never goes into fixtures, samples or test data.
   Real cases are kept anonymous ("cliente tarifa 3") and say where each value comes from.
8. `.gitignore` from the start (the template's covers `node_modules/`, `.venv/`, `target/`, `dist/`, `.env`, OS files).
9. Licences: no GPL code inside engines or client apps. GPL tools stay separate and are only called.
10. **English in the repo**: code, comments, docs, commits, PRs. What the client sees (screens, messages, release notes) in Spanish.

## 4. Phases and tiers

Every repo is in one **phase**, written in its `.aligera` file (the pre-push hook reads it):

| Phase | What it is | How work gets into `main` | Template |
|---|---|---|---|
| **PoC** | Trying an idea. Vibe-coding is fine | Direct push allowed. No review. **Never writes to a client's real Leaf**: it uses the test Leaf | light |
| **MVP** | A client relies on it, or it writes to a real Leaf | Pull request, reviewed by a fresh agent, local checks green | full |
| **Production** | Installed on client PCs for daily use | As MVP, and it ships only as releases (section 7) | full |

**Review by default.** From MVP on, every PR is reviewed by an agent that did not write it (skill
`aligera-review`) before it merges. Skipping it is a deliberate choice, written in the PR body as
`Review skipped: <reason>`. The author may merge their own PR after the review.

**Tier.** Internal repos (`aligera-*`) may push to `main` at any phase; a pull request is
recommended. Every client repo and every product follows the phase table.

Code that touches money or fabrication also follows ALI-999: tests with real cases, and a failing
real case is never fixed by adjusting its data.

### Promoting a repo
- **PoC → MVP** before the first write to a client's real Leaf or the first real use by a client:
  the full template's docs, an ADR for the stack actually used, tests (real cases where money or
  fabrication is involved), a clean history (no secrets, heavy files or client data), and
  `phase=mvp`. One PR, reviewed.
- **MVP → production** before installing it for daily use: the real-PC test of section 5 passed,
  releases in place, `phase=production`.

The steps are in the skill `aligera-promote`.

## 5. Checks

GitHub Actions minutes are shared by the whole org (2,000 a month on the Free plan), so the checks
run **locally on every push** and on GitHub only when it matters.

- **Locally, every push:** the pre-push hook (`.githooks/pre-push`, from the template) checks the
  commits being pushed for secrets (gitleaks; required from MVP on) and for files over 5 MB, even
  ones added and deleted again, then runs the project's tests (`pnpm test`, `uv run pytest`,
  `cargo test`). From MVP on it also refuses a direct push to `main`. The template's
  `.claude/settings.json` turns the hook on when a Claude Code session starts, so nobody has to
  remember `git config core.hooksPath .githooks`. Never skip it with `--no-verify`.
- **On GitHub:** the `Aligera checks` workflow (the same checks on a clean machine) runs only on a
  `vX.Y.Z` tag, on a PR labelled `ci`, or by hand. Label `ci` when local evidence cannot stand in:
  workflows, install scripts, anything only a clean machine catches. Each repo's
  `.github/workflows/checks.yml` only says when to run; the steps live in this repo, so a fix
  reaches every repo at once.

The Free plan cannot protect `main` on private repos; the hook stands in for that until the org
moves to GitHub Team.

### Testing Linux apps without the client's PC
- **Every day, in Docker** (local and in the checks): the app builds and starts on Linux x86_64, its screens are
  driven by WebDriver (`tauri-driver` for Tauri) against a **test Leaf** with fake data, under a headless Wayland
  compositor. This covers logic, screens and Leaf reads and writes.
- **Once per app and per client hardware, on the real PC, over SSH**: what Docker cannot reproduce, namely
  Hyprland with the client's real graphics card (e.g. NVIDIA), sound, printer and devices. Docker on a Mac runs an
  ARM Linux VM with no GPU, so a blank-window or rendering bug will not show there.
- No app is shown to a client before both have passed.

## 6. Starting a new repo

```sh
gh repo clone aligera-ai/.github ~/.cache/aligera-github 2>/dev/null || git -C ~/.cache/aligera-github pull -q
~/.cache/aligera-github/scripts/new-repo.sh <name> --kind <kind> --family <client:KEY|product|internal> --size <light|full>
```

The script checks the name against section 1, creates the private repo on `main` with its topics,
copies the template ([templates/](templates/): `light` for a PoC or small tool, `full` for an MVP)
and pushes the first commit. Then fill in `README.md` and `CLAUDE.md` and register the piece in its
place in Leaf (e.g. ALI-984) with the repo link. The skill `aligera-new-repo` walks through it.

## 7. Releases

Anything installed on a client PC ships as a release, small tools included: a `vX.Y.Z` tag
(semantic versioning), release notes in Spanish for the people who use it, and the GitHub release
with its build artifacts. The tag runs the checks on GitHub; a failed tag is not published, and a
tag is never moved or reused. Client PCs install releases, never a clone of `main`, so we can say
which version each PC runs and go back. The steps are in the skill `aligera-release`.

## 8. Client PCs

How we reach, support and maintain client PCs is being decided ([ALI-1003](https://leaf.aligera.ai/o/ALI-1003)).
Already settled for repos:
- Client PCs hold **no GitHub credentials** and never clone `aligera-ai` repos.
- What we deliver is versioned and comes from a release; what the client builds on their own is
  theirs and lives outside `aligera-ai`.

## 9. Skills

The procedures behind these rules (new repo, promote, review, release) are a Claude Code plugin in
`aligera-ai/aligera-skills`, for people at Aligera:
`/plugin marketplace add aligera-ai/aligera-skills`, then `/plugin install aligera@aligera`.
Skills link the rules here instead of copying them.
