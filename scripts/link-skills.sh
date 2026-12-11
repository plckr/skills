#!/usr/bin/env bash
# Dev-only: point local harnesses at the skills in this checkout.
#
#   scripts/link-skills.sh [skill...]           link all or named skills
#   scripts/link-skills.sh --unlink [skill...]  remove links into this checkout
#
# Run it from the main checkout or from a worktree; links follow whichever
# checkout ran it last. Existing symlinks are replaced. Real directories
# (for example copies installed by `npx skills`) are deleted only after an
# explicit answer at the prompt.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd -P)"
SKILLS="$REPO/skills"
DESTS=("$HOME/.agents/skills" "$HOME/.claude/skills")

usage() {
  echo "usage: $0 [--unlink] [skill...]" >&2
  exit 2
}

mode=link
if [ "${1-}" = --unlink ]; then
  mode=unlink
  shift
fi

# Selected skill names: arguments, or every skill in this checkout.
names=()
if [ $# -gt 0 ]; then
  for name in "$@"; do
    case "$name" in -*|*/*|"") usage ;; esac
    if [ ! -f "$SKILLS/$name/SKILL.md" ]; then
      echo "error: no skill '$name' in this checkout" >&2
      exit 1
    fi
    names+=("$name")
  done
else
  for skill_md in "$SKILLS"/*/SKILL.md; do
    [ -f "$skill_md" ] || continue
    names+=("$(basename "$(dirname "$skill_md")")")
  done
  [ ${#names[@]} -gt 0 ] || { echo "error: no skills in $SKILLS" >&2; exit 1; }
fi

short() { # abbreviate $HOME as ~ for narrow terminals
  case "$1" in
    "$HOME"/*) echo "~${1#"$HOME"}" ;;
    *) echo "$1" ;;
  esac
}

# Refuse a destination that resolves into this repo; links would land in skills/.
for dest in "${DESTS[@]}"; do
  if [ -e "$dest" ]; then
    resolved="$(cd "$dest" && pwd -P)"
    case "$resolved/" in
      "$REPO"/*)
        echo "error: $(short "$dest") resolves into this repo" >&2
        exit 1
        ;;
    esac
  fi
done

points_here() { # $1 = symlink; true when it targets this checkout's skills/
  case "$(readlink "$1")" in
    "$SKILLS"/*) return 0 ;;
    *) return 1 ;;
  esac
}

contains() { # $1 = needle, rest = haystack
  local needle="$1" item
  shift
  for item in "$@"; do [ "$item" = "$needle" ] && return 0; done
  return 1
}

# Status of the selected skills, plus any broken link in the destinations.
report() {
  echo "source: $(short "$SKILLS")"
  for dest in "${DESTS[@]}"; do
    [ -d "$dest" ] || continue
    for name in "${names[@]}"; do
      entry="$dest/$name"
      if [ -L "$entry" ] && [ -e "$entry" ] && points_here "$entry"; then
        echo "linked  $(short "$entry")"
      fi
    done
    for entry in "$dest"/*; do
      if [ -L "$entry" ] && [ ! -e "$entry" ]; then
        echo "broken  $(short "$entry")"
        echo "        -> $(short "$(readlink "$entry")")"
      fi
    done
  done
}

if [ "$mode" = unlink ]; then
  for dest in "${DESTS[@]}"; do
    for name in "${names[@]}"; do
      entry="$dest/$name"
      if [ -L "$entry" ] && points_here "$entry"; then
        rm "$entry"
        echo "removed $(short "$entry")"
      fi
    done
  done
  report
  exit 0
fi

# Decide every conflict before changing anything, so quitting leaves no partial state.
delete=()
skip=()
for dest in "${DESTS[@]}"; do
  for name in "${names[@]}"; do
    target="$dest/$name"
    [ -e "$target" ] && [ ! -L "$target" ] || continue
    if [ ! -t 0 ]; then
      echo "error: $(short "$target") is a real directory;" >&2
      echo "  re-run in a terminal to decide" >&2
      exit 1
    fi
    echo "$(short "$target")"
    echo "  is a real directory, not a link."
    echo "  Safer: npx skills remove $name -g"
    while :; do
      read -r -p "  [d]elete, [s]kip, [q]uit? " answer || answer=q
      case "$answer" in
        d) delete+=("$target"); break ;;
        s) skip+=("$target"); break ;;
        q) echo "no changes made"; exit 1 ;;
      esac
    done
  done
done

for dest in "${DESTS[@]}"; do
  mkdir -p "$dest"
  # Drop links into this checkout whose skill no longer exists.
  for entry in "$dest"/*; do
    if [ -L "$entry" ] && points_here "$entry" && [ ! -e "$entry" ]; then
      rm "$entry"
      echo "removed $(short "$entry")"
    fi
  done
  for name in "${names[@]}"; do
    target="$dest/$name"
    if [ ${#skip[@]} -gt 0 ] && contains "$target" "${skip[@]}"; then
      echo "skipped $(short "$target")"
      continue
    fi
    if [ ${#delete[@]} -gt 0 ] && contains "$target" "${delete[@]}"; then
      rm -rf "$target"
      echo "deleted $(short "$target")"
    fi
    ln -sfn "$SKILLS/$name" "$target"
  done
done
report
