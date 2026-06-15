#!/usr/bin/env bash
# Pull latest llm-rules-skills from GitHub and refresh Cursor symlinks.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REPO="${REPO:-}"
DOMAIN="${DOMAIN:-flutter}"
PROJECT="${PROJECT:-}"
PROJECT_NAME="${PROJECT_NAME:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--repo) REPO="$2"; shift 2 ;;
    -d|--domain) DOMAIN="$2"; shift 2 ;;
    -p|--project) PROJECT="$2"; shift 2 ;;
    -n|--project-name) PROJECT_NAME="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: pull-and-sync.sh [-r REPO] [-d DOMAIN] [-p PROJECT] [-n PROJECT_NAME]"
      echo "Pulls git updates in REPO, then runs install-links.sh."
      exit 0
      ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$REPO" ]]; then
  # Default: repo root (four levels up from scripts/)
  REPO="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
fi

REPO="$(cd "$REPO" && pwd)"

echo "Pulling updates in $REPO ..."
git -C "$REPO" pull --ff-only

echo "Refreshing symlinks ..."
export REPO DOMAIN PROJECT PROJECT_NAME
"$SCRIPT_DIR/install-links.sh"

echo "Sync complete."
