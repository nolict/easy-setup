#!/usr/bin/env bash
# Repository validation: skill frontmatter, referenced files, and installer syntax.
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0
err() {
  printf 'FAIL: %s\n' "$*" >&2
  fail=1
}

# Installer syntax
if bash -n install.sh; then
  printf 'OK: install.sh syntax\n'
else
  err "install.sh has syntax errors"
fi

# Skill folder and frontmatter
[ -f SKILL.md ] || err "SKILL.md missing"
name=$(awk '
  NR == 1 && $0 == "---" { fm = 1; next }
  fm && $0 == "---" { exit }
  fm && /^name:/ { sub(/^name:[[:space:]]*/, ""); gsub(/^["'\'']|["'\'']$/, ""); print; exit }
' SKILL.md)
description=$(awk '
  NR == 1 && $0 == "---" { fm = 1; next }
  fm && $0 == "---" { exit }
  fm && /^description:/ { sub(/^description:[[:space:]]*/, ""); gsub(/^["'\'']|["'\'']$/, ""); print; exit }
' SKILL.md)

dir=$(basename "$PWD")
if [ "$name" = "$dir" ]; then
  printf 'OK: skill name %s matches directory\n' "$name"
else
  err "skill name '$name' does not match directory '$dir'"
fi

if printf '%s' "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' && [ "${#name}" -le 64 ]; then
  printf 'OK: skill name format\n'
else
  err "skill name must be lowercase-hyphen and <= 64 chars"
fi

desc_len=${#description}
if [ "$desc_len" -gt 0 ] && [ "$desc_len" -le 1024 ]; then
  printf 'OK: description length (%s chars)\n' "$desc_len"
else
  err "description must be 1-1024 chars (got $desc_len)"
fi

lines=$(wc -l < SKILL.md | tr -d ' ')
if [ "$lines" -lt 500 ]; then
  printf 'OK: SKILL.md length (%s lines)\n' "$lines"
else
  err "SKILL.md has $lines lines (must be < 500)"
fi

# Referenced files exist
refs=$(grep -Eo '`(references|assets)/[^`]+`|\((references|assets)/[^)]+\)' SKILL.md | tr -d '`()' | sort -u || true)
missing=0
for r in $refs; do
  if [ ! -f "$r" ]; then
    err "referenced file missing: $r"
    missing=1
  fi
done
[ "$missing" = 0 ] && printf 'OK: referenced files exist\n'

# Required installer assets exist
for f in assets/AGENTS.md.template assets/ADR.template.md assets/README.template.md assets/SKILL.template.md; do
  [ -f "$f" ] || err "required template missing: $f"
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
printf 'All checks passed.\n'
