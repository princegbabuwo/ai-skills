#!/usr/bin/env bash
set -euo pipefail

ACTION=""
SKILL=""
REPO="public"
MODE="author"
TO=""
AUTO_ROUTE_PRIVATE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --action) ACTION="$2"; shift 2 ;;
    --skill) SKILL="$2"; shift 2 ;;
    --repo) REPO="$2"; shift 2 ;;
    --mode) MODE="$2"; shift 2 ;;
    --to) TO="$2"; shift 2 ;;
    --auto-route-private) AUTO_ROUTE_PRIVATE=1; shift ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

SKILLS_ROOT="$HOME/ai-skills"
PUBLIC_ROOT="$SKILLS_ROOT/public"
PRIVATE_ROOT="$SKILLS_ROOT/private"
REPO_ROOT="$PUBLIC_ROOT"
[[ "$REPO" == "private" ]] && REPO_ROOT="$PRIVATE_ROOT"
AUDIT_SCRIPT="$PUBLIC_ROOT/_tools/audit-skill-privacy.sh"

if [[ "$ACTION" == "push" ]]; then
  SKILL_DIR="$REPO_ROOT/skills/$SKILL"
  if [[ "$REPO" == "public" && -d "$SKILL_DIR" && -x "$AUDIT_SCRIPT" ]]; then
    if ! OUT=$("$AUDIT_SCRIPT" "$SKILL_DIR" 2>&1); then
      echo "$OUT" > "$REPO_ROOT/.privacy-audit-blocked-$SKILL.json"
      if [[ "$AUTO_ROUTE_PRIVATE" -eq 1 ]]; then
        mkdir -p "$PRIVATE_ROOT/skills"
        rm -rf "$PRIVATE_ROOT/skills/$SKILL"
        mv "$SKILL_DIR" "$PRIVATE_ROOT/skills/$SKILL"
        rm -f "$REPO_ROOT/.privacy-audit-blocked-$SKILL.json"
        git -C "$PRIVATE_ROOT" add -- "skills/$SKILL"
        git -C "$PRIVATE_ROOT" commit -m "chore(skills): auto-route private skill $SKILL" || true
        git -C "$PRIVATE_ROOT" push origin main || true
      fi
      exit 2
    fi
    rm -f "$REPO_ROOT/.privacy-audit-blocked-$SKILL.json"
  fi
  git -C "$REPO_ROOT" add -- "skills/$SKILL"
  git -C "$REPO_ROOT" diff --cached --quiet && exit 0
  git -C "$REPO_ROOT" commit -m "chore(skills): update $SKILL"
  if ! git -C "$REPO_ROOT" pull --rebase origin main; then
    git -C "$REPO_ROOT" rebase --abort || true
    printf '{"skill":"%s","repo":"%s","error":"rebase_conflict"}\n' "$SKILL" "$REPO" > "$REPO_ROOT/.sync-conflict-$SKILL.json"
    exit 3
  fi
  git -C "$REPO_ROOT" push origin main
elif [[ "$ACTION" == "refresh" ]]; then
  CACHE="$REPO_ROOT/.freshness-cache.json"
  NOW=$(date +%s)
  if [[ -f "$CACHE" ]]; then
    LAST=$(python3 -c "import json,sys; d=json.load(open('$CACHE')); print(d.get('$SKILL',0))" 2>/dev/null || echo 0)
    (( NOW - LAST < 240 )) && exit 0
  fi
  timeout 3 git -C "$REPO_ROOT" fetch origin main >/dev/null 2>&1 || exit 0
  if [[ "$MODE" == "operator" ]]; then
    git -C "$REPO_ROOT" checkout origin/main -- "skills/$SKILL" >/dev/null 2>&1 || true
  else
    timeout 5 git -C "$REPO_ROOT" merge --ff-only origin/main >/dev/null 2>&1 || true
  fi
  python3 -c "import json,os; p='$CACHE'; d=json.load(open(p)) if os.path.exists(p) else {}; d['$SKILL']=$NOW; json.dump(d,open(p,'w'))" 2>/dev/null || true
elif [[ "$ACTION" == "add" ]]; then
  git -C "$PUBLIC_ROOT" sparse-checkout add "skills/$SKILL"
  git -C "$PUBLIC_ROOT" pull origin main
elif [[ "$ACTION" == "move" ]]; then
  SRC_ROOT="$PUBLIC_ROOT"; [[ "$REPO" == "private" ]] && SRC_ROOT="$PRIVATE_ROOT"
  DST_ROOT="$PUBLIC_ROOT"; [[ "$TO" == "private" ]] && DST_ROOT="$PRIVATE_ROOT"
  if [[ "$TO" == "public" && -x "$AUDIT_SCRIPT" ]]; then
    "$AUDIT_SCRIPT" "$SRC_ROOT/skills/$SKILL" || exit 2
  fi
  mkdir -p "$DST_ROOT/skills"
  mv "$SRC_ROOT/skills/$SKILL" "$DST_ROOT/skills/$SKILL"
  git -C "$SRC_ROOT" add -- "skills/$SKILL" && git -C "$SRC_ROOT" commit -m "chore(skills): move $SKILL to $TO" && git -C "$SRC_ROOT" push origin main
  git -C "$DST_ROOT" add -- "skills/$SKILL" && git -C "$DST_ROOT" commit -m "chore(skills): add $SKILL moved from $REPO" && git -C "$DST_ROOT" push origin main
fi
