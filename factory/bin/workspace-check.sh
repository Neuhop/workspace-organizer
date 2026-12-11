#!/usr/bin/env bash
# workspace-check - enforce the workspace-organizer rules.
# Exit 1 on FAIL. WARN never fails.
#
#   workspace-check            check the real workspace
#   WORKSPACE_ROOT=/tmp/x workspace-check
set -uo pipefail

WORKSPACE_ROOT="${WORKSPACE_ROOT:-$HOME/workspace}"
PROJECTS="$WORKSPACE_ROOT/project"
fails=0; warns=0
ok()   { printf 'PASS  %s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; warns=$((warns+1)); }
fail() { printf 'FAIL  %s\n' "$*"; fails=$((fails+1)); }

# 1. loose entries in $HOME (dotfiles, system dirs and workspace are fine)
# Files are always bad; extra dirs are only a WARN (CI/dev hosts have their own),
# unless WORKSPACE_STRICT_HOME=1 which treats them as FAIL.
loose_files=(); extra_dirs=()
for e in "$HOME"/*; do
  [[ -e "$e" ]] || continue
  case "$(basename "$e")" in
    workspace|snap) continue ;;   # workspace root; snap is a system dir
  esac
  if [[ -d "$e" ]]; then extra_dirs+=("$(basename "$e")"); else loose_files+=("$(basename "$e")"); fi
done
if [[ ${#extra_dirs[@]} -gt 0 ]]; then
  if [[ "${WORKSPACE_STRICT_HOME:-0}" == "1" ]]; then
    fail "extra dirs in \$HOME (strict): ${extra_dirs[*]}"
  else
    warn "extra dirs in \$HOME: ${extra_dirs[*]}"
  fi
fi
[[ ${#loose_files[@]} -eq 0 ]] && ok "no loose files in \$HOME" || fail "loose files in \$HOME: ${loose_files[*]}"

# 2. bundle names + numbering
if [[ -d "$PROJECTS" ]]; then
  for ydir in "$PROJECTS"/[0-9][0-9][0-9][0-9]; do
    [[ -d "$ydir" ]] || continue
    y="$(basename "$ydir")"
    seen=""
    bad=()
    dup=()
    for b in "$ydir"/*/; do
      [[ -d "$b" ]] || continue
      n="$(basename "$b")"
      if [[ ! "$n" =~ ^[0-9]{2,3}-.+\ -[[:space:]]+(PDF|VIDEO|IMAGE|HTML|XLSX|DOCX|PPTX|SLIDES|AUDIO|CODE|DATA|ARCHIVE)$ ]]; then
        bad+=("$y/$n")
        continue
      fi
      num="${n%%-*}"
      if [[ " $seen " == *" $num "* ]]; then dup+=("$y/$num"); fi
      seen="$seen $num"
    done
    [[ ${#bad[@]} -eq 0 ]] && ok "$y: bundle names valid" || fail "$y: bad bundle names: ${bad[*]}"
    [[ ${#dup[@]} -eq 0 ]] && ok "$y: numbers unique" || fail "$y: duplicate numbers: ${dup[*]}"
    # 2-digit/3-digit mixing
    two=$(find "$ydir" -mindepth 1 -maxdepth 1 -type d -name '[0-9][0-9]-*' | wc -l)
    three=$(find "$ydir" -mindepth 1 -maxdepth 1 -type d -name '[0-9][0-9][0-9]-*' | wc -l)
    if [[ $two -gt 0 && $three -gt 0 ]]; then warn "$y: mixed 2- and 3-digit numbers (sort with sort -V)"; fi
    if [[ $three -gt 0 && $two -eq 0 ]]; then ok "$y: 3-digit numbering (sort -V)"; fi
  done
else
  warn "no project dir yet: $PROJECTS"
fi

# 3. build junk inside workspace
junk=$(find "$WORKSPACE_ROOT" \( -name .venv -o -name node_modules -o -name site-packages \) -prune -o \
  \( -name __pycache__ -o -name partial_movie_files -o -name .pytest_cache \) -print 2>/dev/null | head -20)
[[ -z "$junk" ]] && ok "no build junk in workspace" || fail "build junk: $(echo "$junk" | tr '\n' ' ')"

# 4. running containers must resolve to an existing compose file
if command -v docker >/dev/null 2>&1; then
  orphans=()
  while IFS=$'\t' read -r name cfg; do
    [[ -z "$cfg" ]] && { orphans+=("$name (no compose label)"); continue; }
    first="${cfg%%,*}"
    [[ -f "$first" ]] || orphans+=("$name -> missing $first")
  done < <(docker ps --format '{{.Names}}\t{{.Label "com.docker.compose.project.config_files"}}' 2>/dev/null)
  [[ ${#orphans[@]} -eq 0 ]] && ok "all containers resolve to a compose file" || fail "orphan containers: ${orphans[*]}"
else
  warn "docker not available, container check skipped"
fi

echo
if [[ $fails -gt 0 ]]; then echo "HASIL: $fails FAIL, $warns WARN"; exit 1; fi
echo "HASIL: siap (0 FAIL, $warns WARN)"
