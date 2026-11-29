# Aligera repository standards

Status: **proposal from Javi, 29-nov-2026, pending Rodrigo** (Spanish summary in Leaf:
[ALI-1001](https://leaf.aligera.ai/o/ALI-1001)). The Leaf side of these rules is
[ALI-1000](https://leaf.aligera.ai/o/ALI-1000) (build criteria) with rules ALI-997, ALI-998 and ALI-999.
This file is about the repositories: naming, stack, and how work gets into `main`.

Every agent working in an `aligera-ai` repository reads this file first (each repo's `CLAUDE.md` links here).

## 1. Naming

Three families, told apart by the name:

| Family | Name | Examples |
|---|---|---|
| Client-specific | `<leaf-space-key>-<what>`, lowercase. The prefix is the client's space key in its Leaf | `mdb-app`, `mdb-presupuestos`, `mdb-panel` (La Metálica de Bustio, space MDB) · `etsify-agents` |
| Aligera product (sold to several clients) | No prefix, a plain name | `programa-ventanas`, `leaf` |
| Aligera internal | `aligera-<what>` | `aligera-web`, `.github` (this repo) |

Personal or experimental projects do not live in `aligera-ai`.

Every repo also carries GitHub topics, so the org can be filtered:
- `client-<key>` (e.g. `client-mdb`), or `product`, or `internal`;
- one type: `app`, `engine`, `cli`, `automation`, `site`, `data`.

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
| Client CLI (talks to Leaf or uses the engine) | **TypeScript**, one CLI per client (`mdb …`) covering Leaf and its add-ons, compiled to a single executable (Bun or Deno) | Shares the engine and the Leaf client with the apps, so a rule changes in one place. Every screen action is also a CLI command, so agents and voice can do it |
| Standalone CLI installed on client PCs (no Leaf, no engine) | **Rust** (`clap`), a single binary | Omarchy tools, NAS, micros, device setup. The rule: a CLI's language follows the code it shares |
| Automations and agents | **Python with `uv`**, dependencies in a PEP 723 header | Micros, WhatsApp, mail, scheduled jobs. Internal scripts that are not installed on client PCs |
| Hardware glue | Rust (C++ only when the device's SDK requires it) | Microphone, printer, mice and keyboards |
| Loose HTML pages | The `cosas` repo, as drafts only | Nothing definitive lives there (ALI-998) |

Anything outside this table needs a line in Leaf saying why, before the first commit.

## 3. Rules for every repo

1. Default branch `main`. History starts with the first commit, and nothing lives without a remote.
2. `README.md` of one page: what it does, what it reads and writes in Leaf, how to run it, how to test it.
3. `CLAUDE.md` for agents: start from [templates/CLAUDE.md](templates/CLAUDE.md) and link this file.
4. Commits: short, English, Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`…).
5. **No secrets in the repo**, ever: no `.env`, keys, tokens or passwords. Use `.env.example` with empty values.
   An exposed key is rotated and noted in ALI-309 (never its value).
6. **No heavy files in git**: nothing over 5 MB, no videos, audio, scans or exports. They go to Backblaze and
   the repo keeps the path. Generated data that can be rebuilt is not committed.
7. Client data (names, phones, ID numbers, addresses) never goes into fixtures, samples or test data.
   Real cases are kept anonymous ("cliente tarifa 3") and say where each value comes from.
8. `.gitignore` from the start (`node_modules/`, `.venv/`, `dist/`, `.env`, OS files).
9. Licences: no GPL code inside engines or client apps. GPL tools stay separate and are only called.

## 4. Extra rules by tier

| Tier | Which repos | How work gets into `main` |
|---|---|---|
| **Client or money** | Every `<client>-*` repo, every product, anything that prices, invoices or cuts | Through a **pull request** with the checks green. The author may merge their own PR once checks pass. No direct pushes to `main` |
| **Internal** | `aligera-*` | Pull request recommended, direct push allowed |

Code that touches money or fabrication also follows ALI-999: tests with real cases, and a failing real case is
never fixed by adjusting its data.

## 5. Checks on every push

Each repo adds the org workflow `Aligera checks` (Actions → New workflow → "By aligera-ai"). It runs:
- a secret scan (gitleaks);
- a size check (fails on any tracked file over 5 MB);
- the project's own tests (`pnpm test` or `uv run pytest`) when they exist.

Client or money repos protect `main`: pull request required, `Aligera checks` required.

### Testing Linux apps without the client's PC
- **Every day, in Docker** (local and in the checks): the app builds and starts on Linux x86_64, its screens are
  driven by WebDriver (`tauri-driver` for Tauri) against a **test Leaf** with fake data, under a headless Wayland
  compositor. This covers logic, screens and Leaf reads and writes.
- **Once per app and per client hardware, on the real PC, over SSH**: what Docker cannot reproduce, namely
  Hyprland with the client's real graphics card (e.g. NVIDIA), sound, printer and devices. Docker on a Mac runs an
  ARM Linux VM with no GPU, so a blank-window or rendering bug will not show there.
- No app is shown to a client before both have passed.

## 6. Starting a new repo

1. Pick the name (section 1) and the stack row (section 2).
2. Create it in `aligera-ai`, private, on `main`, with the topics.
3. Copy [templates/README.md](templates/README.md) and [templates/CLAUDE.md](templates/CLAUDE.md), fill them in.
4. Add the `Aligera checks` workflow.
5. For client or money repos, protect `main`.
6. Register the piece in its place in Leaf (ALI-984 for La Metálica) with the repo link.
