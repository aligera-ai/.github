#!/usr/bin/env bash
# Start a new aligera-ai repository from the templates in this repo (STANDARDS.md section 6).
#
#   scripts/new-repo.sh <name> --kind <kind> --family <client:KEY|product|internal> [--size light|full] [--dir <parent>] [--local]
#
#   --kind    engine | app | cli | automation | desktop | site | data   (STANDARDS.md section 1)
#   --family  client:abc (a client whose Leaf space is ABC), product, or internal
#   --size    light (PoC or small tool, the default) or full (MVP or production)
#   --dir     folder to create the repo in (default: the current folder)
#   --local   only create the local repo; no GitHub repo, no push
#
# Example: scripts/new-repo.sh abc-panel --kind app --family client:abc
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
die() { echo "new-repo: $*" >&2; exit 1; }

name=${1:-}; [ -n "$name" ] && [ "${name#-}" = "$name" ] || die "the first argument is the repo name"
shift
kind=""; family=""; size=light; parent=$PWD; remote=yes
while [ $# -gt 0 ]; do
  case $1 in
    --kind) kind=${2:-}; shift 2 ;;
    --family) family=${2:-}; shift 2 ;;
    --size) size=${2:-}; shift 2 ;;
    --dir) parent=${2:-}; shift 2 ;;
    --local) remote=no; shift ;;
    *) die "unknown option $1" ;;
  esac
done

case $kind in engine|app|cli|automation|desktop|site|data) ;; *) die "--kind must be engine, app, cli, automation, desktop, site or data" ;; esac
case $size in light|full) ;; *) die "--size must be light or full" ;; esac
case $family in
  client:*) key=$(echo "${family#client:}" | tr '[:upper:]' '[:lower:]')
            [ -n "$key" ] || die "--family client:<key> needs the client's Leaf space key"
            [ "${name#"$key"-}" != "$name" ] || die "a client repo starts with its key: $key-<what>"
            family_topic="client-$key"; tier=client ;;
  product)  family_topic=product; tier=client ;;
  internal) [ "${name#aligera-}" != "$name" ] || die "an internal repo is named aligera-<what>"
            family_topic=internal; tier=internal ;;
  *) die "--family must be client:<key>, product or internal" ;;
esac
echo "$name" | grep -Eq '^[a-z0-9][a-z0-9-]*$' || die "names are lowercase letters, digits and dashes"

target="$parent/$name"
[ ! -e "$target" ] || die "$target already exists"

if [ "$size" = light ]; then phase=poc; else phase=mvp; fi

mkdir -p "$target"
cp -R "$here/templates/common/." "$target/"
cp -R "$here/templates/$size/." "$target/"
mkdir -p "$target/.github/workflows"
cp "$here/workflow-templates/aligera-checks.yml" "$target/.github/workflows/checks.yml"
chmod +x "$target/.githooks/pre-push"

sed -i.bak -e "s/^phase=.*/phase=$phase/" -e "s/^tier=.*/tier=$tier/" "$target/.aligera"
for f in README.md CLAUDE.md; do
  sed -i.bak "s/<repo name>/$name/" "$target/$f"
done
find "$target" -name '*.bak' -delete

cd "$target"
git init -q -b main
git config core.hooksPath .githooks
git add -A
git commit -q -m "chore: start from the Aligera $size template"
echo "Created $target ($size template, phase $phase, topics $family_topic and $kind)."

if [ "$remote" = yes ]; then
  gh repo create "aligera-ai/$name" --private --source . --push
  gh repo edit "aligera-ai/$name" --add-topic "$family_topic" --add-topic "$kind"
  echo "Pushed to https://github.com/aligera-ai/$name"
fi

echo "Next: fill in README.md and CLAUDE.md, then register the piece in Leaf with the repo link."
