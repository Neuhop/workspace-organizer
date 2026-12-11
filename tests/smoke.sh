#!/usr/bin/env bash
# Smoke test for new-project and workspace-check.sh in a throwaway workspace.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/factory/bin"
T="$(mktemp -d "${TMPDIR:-/tmp}/wo-test.XXXXXX")"
trap 'rm -rf "$T"' EXIT
export WORKSPACE_ROOT="$T"

fail() { printf 'FAIL  %s\n' "$*"; exit 1; }
pass() { printf 'PASS  %s\n' "$*"; }

# 1. create
one="$("$BIN/new-project" "100 Hari Berbuat Baik" PDF 2026-12-11)"
two="$("$BIN/new-project" "Evolusi Atom" video 2026-12-11)"
[[ "$one" == "$T/project/2026/01-100 Hari Berbuat Baik - PDF" ]] || fail "first bundle: $one"
[[ "$two" == "$T/project/2026/02-Evolusi Atom - VIDEO" ]] || fail "second bundle: $two"
[[ -d "$one/input" && -d "$one/output" && -d "$one/notes" ]] || fail "bundle layout"
pass "create + numbering"

# 2. cross-year
three="$("$BIN/new-project" "Lintas Tahun" DOCX 2027-01-05)"
[[ "$three" == "$T/project/2027/01-Lintas Tahun - DOCX" ]] || fail "cross-year: $three"
pass "cross-year stays in creation year"

# 3. past 99 -> 3 digits
for i in $(seq 3 99); do mkdir -p "$T/project/2026/$(printf %02d "$i")-Seed $i - DATA"; done
big="$("$BIN/new-project" "Setelah 99" PDF 2026-12-12)"
[[ "$(basename "$big")" == 100-Setelah\ 99\ -\ PDF ]] || fail "expected 100-..., got $big"
pass "3-digit numbering after 99"

# 4. invalid format rejected
if "$BIN/new-project" "Bad" EXE >/dev/null 2>&1; then fail "invalid format accepted"; fi
pass "invalid format rejected"

# 5. no duplicate numbers
dups="$(ls "$T/project/2026" | cut -d- -f1 | sort | uniq -d | wc -l)"
[[ "$dups" -eq 0 ]] || fail "duplicate numbers: $dups"
pass "numbers unique"

# 6. archive
arch="$("$BIN/new-project" --archive "$one")"
[[ "$arch" == "$T/project/.archive/2026/01-100 Hari Berbuat Baik - PDF" && -d "$arch" ]] || fail "archive: $arch"
pass "archive moves to .archive/<YYYY>/"

# 7. check passes on the sandbox
if ! out="$("$BIN/workspace-check.sh" 2>&1)"; then
  printf '%s\n' "$out"
  fail "workspace-check failed on a valid sandbox"
fi
pass "workspace-check: clean sandbox"

# 8. check catches a bad bundle name
mkdir -p "$T/project/2026/07-pdf Salah - pdf"
if "$BIN/workspace-check.sh" >/dev/null 2>&1; then fail "workspace-check missed a bad name"; fi
pass "workspace-check catches bad names"

printf '\nALL PASS\n'
