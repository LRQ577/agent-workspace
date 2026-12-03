#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGY_PLUGINS_DIR="${HOME}/.gemini/config/plugins"
MODE="link"
EXPORT_DIR=""

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Install personal Agent Workspace plugins into Antigravity (~/.gemini/config/plugins/)
or export consolidated rules for other harnesses (dsh / Codex / Claude Code).

Options:
  --link                 Symlink plugins into ~/.gemini/config/plugins/ (default)
  --copy                 Copy plugins instead of symlinking
  --status               Show current plugin installation status
  --export-agents <dir>  Export merged AGENTS.md into <dir>/AGENTS.md
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --link)
      MODE="link"
      shift
      ;;
    --copy)
      MODE="copy"
      shift
      ;;
    --status)
      MODE="status"
      shift
      ;;
    --export-agents)
      MODE="export"
      EXPORT_DIR="${2:-}"
      if [[ -z "${EXPORT_DIR}" ]]; then
        echo "Error: --export-agents requires a target directory" >&2
        exit 1
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ "${MODE}" == "status" ]]; then
  echo "Repo: ${REPO_DIR}"
  echo "Antigravity global plugins dir: ${AGY_PLUGINS_DIR}"
  for p in "${REPO_DIR}"/plugins/*; do
    [[ -d "$p" ]] || continue
    name="$(basename "$p")"
    dst="${AGY_PLUGINS_DIR}/${name}"
    if [[ -L "$dst" ]]; then
      echo "  [LINK] ${name} -> $(readlink -f "$dst")"
    elif [[ -d "$dst" ]]; then
      echo "  [COPY] ${name} (${dst})"
    else
      echo "  [NONE] ${name} (not installed)"
    fi
  done
  exit 0
fi

if [[ "${MODE}" == "export" ]]; then
  mkdir -p "${EXPORT_DIR}"
  out="${EXPORT_DIR}/AGENTS.md"
  : > "${out}"
  first=1
  for rule in "${REPO_DIR}"/plugins/*/rules/AGENTS.md; do
    [[ -f "$rule" ]] || continue
    if [[ $first -eq 0 ]]; then
      printf "\n---\n\n" >> "${out}"
    fi
    cat "$rule" >> "${out}"
    first=0
  done
  echo "Exported merged rules to: ${out}"
  exit 0
fi

mkdir -p "${AGY_PLUGINS_DIR}"

for p in "${REPO_DIR}"/plugins/*; do
  [[ -d "$p" ]] || continue
  name="$(basename "$p")"
  dst="${AGY_PLUGINS_DIR}/${name}"
  if [[ -L "$dst" ]]; then
    rm -f "$dst"
  elif [[ -d "$dst" ]]; then
    backup="${dst}.bak.$(date +%Y%m%d_%H%M%S)"
    echo "Backing up existing ${dst} -> ${backup}"
    mv "$dst" "$backup"
  fi

  if [[ "${MODE}" == "link" ]]; then
    ln -s "$p" "$dst"
    echo "[LINK] ${name} -> ${p}"
  else
    cp -a "$p" "$dst"
    echo "[COPY] ${name} -> ${dst}"
  fi
done

echo "Done. All plugins are ready in ${AGY_PLUGINS_DIR}."
