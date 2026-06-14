#!/usr/bin/env bash
# Install or refresh symlinks from llm-rules-skills repo into Cursor paths.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: install-links.sh [options]

Creates symlinks from the llm-rules-skills repo into ~/.cursor and optional project .cursor.

Environment variables (or flags):
  REPO           Path to llm-rules-skills clone (required)
  TECH           Technology folder, e.g. flutter (default: flutter)
  PROJECT        Local project repo path (optional)
  PROJECT_NAME   Project key under TECH/projects/ (required when PROJECT is set)

Options:
  -r, --repo REPO
  -t, --tech TECH
  -p, --project PROJECT
  -n, --project-name NAME
  -h, --help
EOF
}

REPO="${REPO:-}"
TECH="${TECH:-flutter}"
PROJECT="${PROJECT:-}"
PROJECT_NAME="${PROJECT_NAME:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--repo) REPO="$2"; shift 2 ;;
    -t|--tech) TECH="$2"; shift 2 ;;
    -p|--project) PROJECT="$2"; shift 2 ;;
    -n|--project-name) PROJECT_NAME="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$REPO" ]]; then
  echo "Error: REPO is required." >&2
  usage
  exit 1
fi

REPO="$(cd "$REPO" && pwd)"

if [[ -n "$PROJECT" && -z "$PROJECT_NAME" ]]; then
  echo "Error: PROJECT_NAME is required when PROJECT is set." >&2
  exit 1
fi

if [[ -n "$PROJECT" ]]; then
  PROJECT="$(cd "$PROJECT" && pwd)"
fi

link_file() {
  local source="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  ln -sf "$source" "$target"
  echo "  linked: $target -> $source"
}

link_dir() {
  local source="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  ln -sfn "$source" "$target"
  echo "  linked: $target -> $source"
}

echo "Installing links from REPO=$REPO"

mkdir -p "$HOME/.cursor/rules" "$HOME/.cursor/skills"

# Global rules: <tech>/global/rules/*.mdc -> ~/.cursor/rules/
global_rules_dir="$REPO/$TECH/global/rules"
if [[ -d "$global_rules_dir" ]]; then
  echo "Global rules ($TECH):"
  shopt -s nullglob
  for rule in "$global_rules_dir"/*.mdc; do
    link_file "$rule" "$HOME/.cursor/rules/$(basename "$rule")"
  done
  shopt -u nullglob
else
  echo "  skip: no $global_rules_dir"
fi

# Global skills: <tech>/global/skills/*/ -> ~/.cursor/skills/
global_skills_dir="$REPO/$TECH/global/skills"
if [[ -d "$global_skills_dir" ]]; then
  echo "Global skills ($TECH):"
  for skill in "$global_skills_dir"/*/; do
    [[ -d "$skill" ]] || continue
    link_dir "$skill" "$HOME/.cursor/skills/$(basename "$skill")"
  done
else
  echo "  skip: no $global_skills_dir"
fi

# Repo meta skills: .cursor/skills/*/ -> ~/.cursor/skills/
repo_skills_dir="$REPO/.cursor/skills"
if [[ -d "$repo_skills_dir" ]]; then
  echo "Repo meta skills:"
  for skill in "$repo_skills_dir"/*/; do
    [[ -d "$skill" ]] || continue
    link_dir "$skill" "$HOME/.cursor/skills/$(basename "$skill")"
  done
fi

# Project rules & skills (optional)
if [[ -n "$PROJECT" ]]; then
  project_base="$REPO/$TECH/projects/$PROJECT_NAME"
  if [[ ! -d "$project_base" ]]; then
    echo "Error: project path not found: $project_base" >&2
    exit 1
  fi

  mkdir -p "$PROJECT/.cursor/rules" "$PROJECT/.cursor/skills"

  project_rules_dir="$project_base/rules"
  if [[ -d "$project_rules_dir" ]]; then
    echo "Project rules ($PROJECT_NAME):"
    shopt -s nullglob
    for rule in "$project_rules_dir"/*.mdc; do
      link_file "$rule" "$PROJECT/.cursor/rules/$(basename "$rule")"
    done
    shopt -u nullglob
  fi

  project_skills_dir="$project_base/skills"
  if [[ -d "$project_skills_dir" ]]; then
    echo "Project skills ($PROJECT_NAME):"
    for skill in "$project_skills_dir"/*/; do
      [[ -d "$skill" ]] || continue
      link_dir "$skill" "$PROJECT/.cursor/skills/$(basename "$skill")"
    done
  fi
fi

echo "Done."
