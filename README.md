# aligera-ai/.github

Defaults for every repository in the `aligera-ai` organization.

- [STANDARDS.md](STANDARDS.md): naming, stack by kind of piece, phases (PoC, MVP, production),
  checks, releases.
- [templates/](templates/): what a new repo starts with. `light` for a PoC or a small tool, `full`
  for an MVP; both add `common/` (the pre-push hook, the session hook that turns it on, `.aligera`
  with the phase, `.gitignore`).
- [scripts/new-repo.sh](scripts/new-repo.sh): creates a repo from the templates.
- [.github/workflows/checks.yml](.github/workflows/checks.yml): the `Aligera checks` steps, called by
  every repo; [workflow-templates/](workflow-templates/) holds the small caller each repo copies.
- `pull_request_template.md`: used by every repo that has no template of its own.

The procedures (new repo, promote, review, release) are skills in `aligera-ai/aligera-skills`.

Status: proposal from Javi (29-nov-2026), pending Rodrigo.
