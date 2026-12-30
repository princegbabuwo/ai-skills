#!/usr/bin/env bash
set -euo pipefail

SKILL_PATH="${1:-}"
BLOCKLIST="${2:-$HOME/.gemini/config/privacy-blocklist.txt}"

if [[ -z "$SKILL_PATH" || ! -d "$SKILL_PATH" ]]; then
  echo "[]"
  exit 0
fi

python3 - "$SKILL_PATH" "$BLOCKLIST" <<'PY'
import json, os, re, sys

skill_path = os.path.abspath(sys.argv[1])
blocklist_path = sys.argv[2]

block_terms = []
if os.path.exists(blocklist_path):
    with open(blocklist_path, "r", encoding="utf-8", errors="ignore") as f:
        block_terms = [l.strip() for l in f if l.strip() and not l.strip().startswith("#")]

regex_rules = [
    ("secret_github_token", re.compile(r"\b(ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("secret_openai_key", re.compile(r"\bsk-[A-Za-z0-9_-]{20,}\b")),
    ("secret_aws_key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("secret_private_key", re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----")),
    ("hardcoded_win_user", re.compile(r"(?i)C:\\Users\\(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+")),
    ("hardcoded_mac_user", re.compile(r"/Users/(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+")),
    ("hardcoded_lnx_user", re.compile(r"/home/(?!<|your[-_]|username|user\b)[A-Za-z0-9._-]+")),
    ("personal_email", re.compile(r"(?i)(?<!\w)(?!git@github\.com\b)[A-Za-z0-9._%+-]+@(?!example\.com\b|domain\.com\b|your-company\.com\b)[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")),
    ("private_ipv4", re.compile(r"\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b")),
]

skip_exts = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".ico", ".pdf", ".zip", ".mp4", ".mov", ".wav", ".mp3"}
findings = []

for root, dirs, files in os.walk(skill_path):
    dirs[:] = [d for d in dirs if d not in (".git", "__pycache__")]
    for fname in files:
        if fname == ".env" or (fname.endswith(".env") and fname != ".env.example"):
            continue
        if os.path.splitext(fname)[1].lower() in skip_exts:
            continue
        fpath = os.path.join(root, fname)
        rel = os.path.relpath(fpath, skill_path)
        try:
            with open(fpath, "r", encoding="utf-8", errors="ignore") as f:
                for idx, line in enumerate(f, 1):
                    for name, pat in regex_rules:
                        m = pat.search(line)
                        if m:
                            findings.append({"file": rel, "line": idx, "pattern": name, "match": m.group(0)})
                    for term in block_terms:
                        if re.search(re.escape(term), line, re.IGNORECASE):
                            findings.append({"file": rel, "line": idx, "pattern": "blocklist_term", "match": term})
        except OSError:
            pass

print(json.dumps(findings, indent=2))
sys.exit(1 if findings else 0)
PY
